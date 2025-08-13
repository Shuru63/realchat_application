// services/firebase_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    // Initialize Firestore settings
    _firestore.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );

    // Listen to auth state changes
    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        _updateUserOnlineStatus(true);
        _setupUserPresence();
      } else {
        _updateUserOnlineStatus(false);
      }
    });

    // Request notification permissions
    await _requestNotificationPermissions();
    
    // Get FCM token
    await _getFCMToken();
  }

  static Future<void> _requestNotificationPermissions() async {
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
      print('User granted provisional permission');
    } else {
      print('User declined or has not accepted permission');
    }
  }

  static Future<void> _getFCMToken() async {
    final token = await _messaging.getToken();
    final currentUser = _auth.currentUser;
    
    if (token != null && currentUser != null) {
      await _firestore.collection('users').doc(currentUser.uid).update({
        'fcmToken': token,
      });
    }
  }

  static Future<void> _updateUserOnlineStatus(bool isOnline) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      await _firestore.collection('users').doc(currentUser.uid).update({
        'isOnline': isOnline,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating online status: $e');
    }
  }

  static void _setupUserPresence() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    final userRef = _firestore.collection('users').doc(currentUser.uid);
    
    // Set user as online when app becomes active
    userRef.update({
      'isOnline': true,
      'lastSeen': FieldValue.serverTimestamp(),
    });

    // Set user as offline when disconnected
    userRef.update({
      '.sv': {'onDisconnect': {'isOnline': false, 'lastSeen': FieldValue.serverTimestamp()}},
    });
  }

  // User Methods
  static Future<void> createUserProfile({
    required String uid,
    required String? email,
    required String? phoneNumber,
    String? displayName,
    String? photoURL,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': email,
        'phoneNumber': phoneNumber,
        'displayName': displayName ?? 'User',
        'photoURL': photoURL,
        'isOnline': true,
        'lastSeen': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
        'fcmToken': await _messaging.getToken(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to create user profile: $e');
    }
  }

  static Future<void> updateUserProfile(Map<String, dynamic> data) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('User not authenticated');

    try {
      await _firestore.collection('users').doc(currentUser.uid).update(data);
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }

  static Stream<DocumentSnapshot> getUserProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots();
  }

  // Chat Methods
  static Future<String> createOrGetChat(String otherUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('User not authenticated');

    try {
      final chatId = _generateChatId(currentUser.uid, otherUserId);
      final chatRef = _firestore.collection('chats').doc(chatId);
      
      // Check if chat already exists
      final chatDoc = await chatRef.get();
      
      if (!chatDoc.exists) {
        // Create new chat
        await chatRef.set({
          'participants': [currentUser.uid, otherUserId],
          'createdAt': FieldValue.serverTimestamp(),
          'lastMessage': null,
          'lastMessageTime': null,
          'lastMessageSenderId': null,
        });

        // Create conversation document
        await _firestore.collection('conversations').doc(chatId).set({
          'participants': [currentUser.uid, otherUserId],
          'type': 'oneOnOne',
          'lastMessage': null,
          'lastMessageTime': null,
          'lastMessageSenderId': null,
          'unreadCount': {
            currentUser.uid: 0,
            otherUserId: 0,
          },
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      
      return chatId;
    } catch (e) {
      throw Exception('Failed to create or get chat: $e');
    }
  }

  static Future<void> sendMessage({
    required String chatId,
    required String receiverId,
    required String content,
    String type = 'text',
    String? replyTo,
    String? attachmentUrl,
    String? attachmentName,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('User not authenticated');

    try {
      final messageRef = _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc();

      final messageData = {
        'id': messageRef.id,
        'senderId': currentUser.uid,
        'receiverId': receiverId,
        'content': content,
        'type': type,
        'timestamp': FieldValue.serverTimestamp(),
        'isRead': false,
        'replyTo': replyTo,
        'attachmentUrl': attachmentUrl,
        'attachmentName': attachmentName,
      };

      await messageRef.set(messageData);

      // Update conversation
      await _firestore.collection('conversations').doc(chatId).update({
        'lastMessage': content,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'lastMessageSenderId': currentUser.uid,
        'unreadCount.$receiverId': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Send push notification
      await _sendMessageNotification(receiverId, currentUser.displayName ?? 'Someone', content);
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  static Stream<QuerySnapshot> getMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  static Stream<QuerySnapshot> getConversations() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('User not authenticated');

    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: currentUser.uid)
        .orderBy('lastMessageTime', descending: true)
        .snapshots();
  }

  // Call Methods
  static Future<String> createCall({
    required String receiverId,
    required String type, // 'audio' or 'video'
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('User not authenticated');

    try {
      final callRef = _firestore.collection('calls').doc();
      
      await callRef.set({
        'id': callRef.id,
        'callerId': currentUser.uid,
        'receiverId': receiverId,
        'participants': [currentUser.uid, receiverId],
        'type': type,
        'status': 'ringing',
        'createdAt': FieldValue.serverTimestamp(),
        'startTime': null,
        'endTime': null,
        'duration': null,
        'zegoCallId': null,
      });

      // Send call notification
      await _sendCallNotification(receiverId, currentUser.displayName ?? 'Someone', type);

      return callRef.id;
    } catch (e) {
      throw Exception('Failed to create call: $e');
    }
  }

  static Future<void> updateCallStatus(String callId, String status) async {
    try {
      final updateData = <String, dynamic>{'status': status};
      
      if (status == 'ongoing') {
        updateData['startTime'] = FieldValue.serverTimestamp();
      } else if (status == 'ended' || status == 'rejected') {
        updateData['endTime'] = FieldValue.serverTimestamp();
      }

      await _firestore.collection('calls').doc(callId).update(updateData);
    } catch (e) {
      throw Exception('Failed to update call status: $e');
    }
  }

  static Stream<QuerySnapshot> getActiveCalls() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('User not authenticated');

    return _firestore
        .collection('calls')
        .where('participants', arrayContains: currentUser.uid)
        .where('status', whereIn: ['ringing', 'ongoing'])
        .snapshots();
  }

  // Utility Methods
  static String _generateChatId(String userId1, String userId2) {
    final sortedIds = [userId1, userId2]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }

  static Future<void> _sendMessageNotification(String receiverId, String senderName, String message) async {
    try {
      final receiverDoc = await _firestore.collection('users').doc(receiverId).get();
      if (!receiverDoc.exists) return;
      
      final receiverData = receiverDoc.data()!;
      final fcmToken = receiverData['fcmToken'] as String?;
      final isOnline = receiverData['isOnline'] as bool? ?? false;
      
      if (fcmToken != null && !isOnline) {
        // Send notification via Cloud Functions or FCM API
        // This would typically be handled by a Cloud Function
      }
    } catch (e) {
      print('Error sending message notification: $e');
    }
  }

  static Future<void> _sendCallNotification(String receiverId, String callerName, String callType) async {
    try {
      final receiverDoc = await _firestore.collection('users').doc(receiverId).get();
      if (!receiverDoc.exists) return;
      
      final receiverData = receiverDoc.data()!;
      final fcmToken = receiverData['fcmToken'] as String?;
      
      if (fcmToken != null) {
        // Send call notification via Cloud Functions or FCM API
        // This would typically be handled by a Cloud Function
      }
    } catch (e) {
      print('Error sending call notification: $e');
    }
  }

  // Search Methods
  static Future<QuerySnapshot> searchUsers(String query) async {
    if (query.isEmpty) return _firestore.collection('users').limit(0).get();
    
    return _firestore
        .collection('users')
        .where('displayName', isGreaterThanOrEqualTo: query)
        .where('displayName', isLessThanOrEqualTo: '$query\uf8ff')
        .limit(20)
        .get();
  }

  static Future<QuerySnapshot> searchUsersByPhone(String phoneNumber) async {
    return _firestore
        .collection('users')
        .where('phoneNumber', isEqualTo: phoneNumber)
        .limit(1)
        .get();
  }

  static Future<QuerySnapshot> searchUsersByEmail(String email) async {
    return _firestore
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
  }
}