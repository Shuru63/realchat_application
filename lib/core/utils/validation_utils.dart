/// Validation Utilities
/// Contains all form validation logic used throughout the application
class ValidationUtils {
  // Email validation regex
  static final RegExp _emailRegex = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$",
  );

  // Phone number validation regex (international format)
  static final RegExp _phoneRegex = RegExp(
    r'^\+?[1-9]\d{1,14}$',
  );

  // Password validation regex (at least 8 chars, 1 uppercase, 1 lowercase, 1 digit)
  static final RegExp _passwordRegex = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[a-zA-Z\d@$!%*?&]{8,}$',
  );

  // Name validation regex (only letters and spaces)
  static final RegExp _nameRegex = RegExp(
    r'^[a-zA-Z\s]+$',
  );

  // OTP validation regex (4-6 digits)
  static final RegExp _otpRegex = RegExp(
    r'^\d{4,6}$',
  );

  /// Validate email address
  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(email.trim())) {
      return 'Please enter a valid email address';
    }
    if (email.length > 254) {
      return 'Email address is too long';
    }
    return null;
  }

  /// Validate password
  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters long';
    }
    if (password.length > 128) {
      return 'Password is too long (max 128 characters)';
    }
    if (!_passwordRegex.hasMatch(password)) {
      return 'Password must contain at least:\n• 1 uppercase letter\n• 1 lowercase letter\n• 1 number';
    }
    return null;
  }

  /// Validate confirm password
  static String? validateConfirmPassword(String? password, String? confirmPassword) {
    final passwordError = validatePassword(confirmPassword);
    if (passwordError != null) {
      return passwordError;
    }
    if (password != confirmPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Validate phone number
  static String? validatePhoneNumber(String? phoneNumber) {
    if (phoneNumber == null || phoneNumber.isEmpty) {
      return 'Phone number is required';
    }
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    if (!_phoneRegex.hasMatch(cleaned)) {
      return 'Please enter a valid phone number';
    }
    if (cleaned.length < 10 || cleaned.length > 15) {
      return 'Phone number must be between 10-15 digits';
    }
    return null;
  }

  /// Validate name
  static String? validateName(String? name, {String fieldName = 'Name'}) {
    if (name == null || name.isEmpty) {
      return '$fieldName is required';
    }
    final trimmedName = name.trim();
    if (trimmedName.length < 2) {
      return '$fieldName must be at least 2 characters long';
    }
    if (trimmedName.length > 50) {
      return '$fieldName is too long (max 50 characters)';
    }
    if (!_nameRegex.hasMatch(trimmedName)) {
      return '$fieldName can only contain letters and spaces';
    }
    return null;
  }

  /// Validate OTP
  static String? validateOtp(String? otp) {
    if (otp == null || otp.isEmpty) {
      return 'OTP is required';
    }
    if (!_otpRegex.hasMatch(otp)) {
      return 'Please enter a valid OTP';
    }
    return null;
  }

  /// Validate required field
  static String? validateRequired(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validate minimum length
  static String? validateMinLength(String? value, int minLength, {String fieldName = 'Field'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    if (value.length < minLength) {
      return '$fieldName must be at least $minLength characters long';
    }
    return null;
  }

  /// Validate maximum length
  static String? validateMaxLength(String? value, int maxLength, {String fieldName = 'Field'}) {
    if (value != null && value.length > maxLength) {
      return '$fieldName cannot exceed $maxLength characters';
    }
    return null;
  }

  /// Validate URL
  static String? validateUrl(String? url) {
    if (url == null || url.isEmpty) {
      return 'URL is required';
    }
    try {
      final uri = Uri.parse(url);
      if (!uri.hasScheme || (!uri.isScheme('http') && !uri.isScheme('https'))) {
        return 'Please enter a valid URL (http/https)';
      }
      return null;
    } catch (e) {
      return 'Please enter a valid URL';
    }
  }

  /// Validate numeric input
  static String? validateNumeric(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    if (double.tryParse(value) == null) {
      return '$fieldName must be a number';
    }
    return null;
  }

  /// Validate age
  static String? validateAge(String? age) {
    final numericError = validateNumeric(age, fieldName: 'Age');
    if (numericError != null) {
      return numericError;
    }
    final ageValue = int.tryParse(age!);
    if (ageValue == null) {
      return 'Please enter a valid age';
    }
    if (ageValue < 13) {
      return 'You must be at least 13 years old';
    }
    if (ageValue > 120) {
      return 'Please enter a valid age';
    }
    return null;
  }

  /// Validate username
  static String? validateUsername(String? username) {
    if (username == null || username.isEmpty) {
      return 'Username is required';
    }
    if (username.length < 3) {
      return 'Username must be at least 3 characters long';
    }
    if (username.length > 30) {
      return 'Username is too long (max 30 characters)';
    }
    final usernameRegex = RegExp(r'^[a-zA-Z0-9._]+$');
    if (!usernameRegex.hasMatch(username)) {
      return 'Username can only contain letters, numbers, dots, and underscores';
    }
    if (username.startsWith('.') ||
        username.startsWith('_') ||
        username.endsWith('.') ||
        username.endsWith('_')) {
      return 'Username cannot start or end with dots or underscores';
    }
    if (username.contains('..') ||
        username.contains('__') ||
        username.contains('._') ||
        username.contains('_.')) {
      return 'Username cannot have consecutive special characters';
    }
    return null;
  }

  /// Validate bio/about text
  static String? validateBio(String? bio) {
    if (bio != null && bio.length > 150) {
      return 'Bio cannot exceed 150 characters';
    }
    return null;
  }

  /// Validate group name
  static String? validateGroupName(String? groupName) {
    if (groupName == null || groupName.isEmpty) {
      return 'Group name is required';
    }
    final trimmed = groupName.trim();
    if (trimmed.length < 2) {
      return 'Group name must be at least 2 characters long';
    }
    if (trimmed.length > 100) {
      return 'Group name is too long (max 100 characters)';
    }
    return null;
  }

  /// Validate file size
  static String? validateFileSize(int fileSizeInBytes, int maxSizeInBytes, String fileType) {
    if (fileSizeInBytes > maxSizeInBytes) {
      final maxSizeInMB = (maxSizeInBytes / (1024 * 1024)).ceil();
      return '$fileType size cannot exceed ${maxSizeInMB}MB';
    }
    return null;
  }

  /// Validate file extension
  static String? validateFileExtension(String fileName, List<String> allowedExtensions) {
    final extension = fileName.split('.').last.toLowerCase();
    if (!allowedExtensions.contains(extension)) {
      return 'Invalid file format. Allowed formats: ${allowedExtensions.join(', ')}';
    }
    return null;
  }

  /// Check if email is valid
  static bool isValidEmail(String email) => validateEmail(email) == null;

  /// Check if password is strong
  static bool isStrongPassword(String password) => validatePassword(password) == null;

  /// Check if phone number is valid
  static bool isValidPhoneNumber(String phoneNumber) => validatePhoneNumber(phoneNumber) == null;

  /// Get password strength level (0-4)
  static int getPasswordStrength(String password) {
    if (password.isEmpty) return 0;
    int strength = 0;
    if (password.length >= 8) strength++;
    if (password.length >= 12) strength++;
    if (RegExp(r'[a-z]').hasMatch(password)) strength++;
    if (RegExp(r'[A-Z]').hasMatch(password)) strength++;
    if (RegExp(r'\d').hasMatch(password)) strength++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) strength++;
    return strength > 4 ? 4 : strength;
  }

  /// Get password strength description
  static String getPasswordStrengthDescription(String password) {
    final strength = getPasswordStrength(password);
    switch (strength) {
      case 0:
        return 'Very Weak';
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Strong';
      default:
        return 'Very Weak';
    }
  }

  /// Clean phone number
  static String cleanPhoneNumber(String phoneNumber) =>
      phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

  /// Format phone number for display
  static String formatPhoneNumber(String phoneNumber) {
    final cleaned = cleanPhoneNumber(phoneNumber);
    if (cleaned.startsWith('+')) {
      return cleaned;
    } else if (cleaned.length == 10) {
      return '(${cleaned.substring(0, 3)}) ${cleaned.substring(3, 6)}-${cleaned.substring(6)}';
    } else {
      return cleaned;
    }
  }

  // Prevent instantiation
  const ValidationUtils._();
}
