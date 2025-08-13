// lib/features/contacts/presentation/widgets/contact_list_tile.dart

import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/contact_entity.dart';

class ContactListTile extends StatelessWidget {
  final ContactEntity contact;
  final VoidCallback? onTap;
  final VoidCallback? onCall;
  final VoidCallback? onMessage;

  const ContactListTile({
    super.key,
    required this.contact,
    this.onTap,
    this.onCall,
    this.onMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.small),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppDimensions.medium),
        leading: Stack(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.primary,
              backgroundImage: contact.profilePicture != null
                  ? NetworkImage(contact.profilePicture!)
                  : null,
              child: contact.profilePicture == null
                  ? Text(
                      contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: AppColors.onPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            if (contact.isOnline)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 2),
                  ),
                ),
              ),
          ],
        ),
        title: Text(
          contact.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              contact.phoneNumber,
              style: TextStyle(
                color: AppColors.onSurface.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
            if (contact.status != null) ...[
              const SizedBox(height: 2),
              Text(
                contact.status!,
                style: TextStyle(
                  color: AppColors.onSurface.withOpacity(0.5),
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (!contact.isOnline && contact.lastSeen != null) ...[
              const SizedBox(height: 2),
              Text(
                'Last seen ${DateUtils.formatLastSeen(contact.lastSeen!)}',
                style: TextStyle(
                  color: AppColors.onSurface.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onCall,
              icon: const Icon(Icons.call),
              color: AppColors.primary,
              tooltip: 'Call',
            ),
            IconButton(
              onPressed: onMessage,
              icon: const Icon(Icons.message),
              color: AppColors.primary,
              tooltip: 'Message',
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

// lib/features/contacts/presentation/widgets/contact_search_bar.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../providers/contact_providers.dart';

class ContactSearchBar extends ConsumerStatefulWidget {
  const ContactSearchBar({super.key});

  @override
  ConsumerState<ContactSearchBar> createState() => _ContactSearchBarState();
}

class _ContactSearchBarState extends ConsumerState<ContactSearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.medium),
      color: AppColors.surface,
      child: TextField(
        controller: _controller,
        decoration: InputDecoration(
          hintText: 'Search contacts...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _controller.clear();
                    ref.read(contactSearchQueryProvider.notifier).state = '';
                  },
                  icon: const Icon(Icons.clear),
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: AppColors.background,
        ),
        onChanged: (value) {
          ref.read(contactSearchQueryProvider.notifier).state = value;
        },
      ),
    );
  }
}

// lib/features/contacts/presentation/widgets/add_contact_dialog.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/validation_utils.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../domain/entities/contact_entity.dart';
import '../providers/contact_providers.dart';

class AddContactDialog extends ConsumerStatefulWidget {
  const AddContactDialog({super.key});

  @override
  ConsumerState<AddContactDialog> createState() => _AddContactDialogState();
}

class _AddContactDialogState extends ConsumerState<AddContactDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Contact'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: ValidationUtils.validateName,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: AppDimensions.medium),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              validator: ValidationUtils.validatePhoneNumber,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: AppDimensions.medium),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email (Optional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  return ValidationUtils.validateEmail(value);
                }
                return null;
              },
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        CustomButton(
          text: 'Add',
          onPressed: _isLoading ? null : _addContact,
          isLoading: _isLoading,
        ),
      ],
    );
  }

  void _addContact() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final contact = ContactEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      email: _emailController.text.trim().isEmpty 
          ? null 
          : _emailController.text.trim(),
      isOnline: false,
    );

    final success = await ref
        .read(contactNotifierProvider.notifier)
        .addNewContact(contact);

    if (mounted) {
      setState(() => _isLoading = false);
      
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contact added successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        final errorMessage = ref.read(contactNotifierProvider).errorMessage;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage ?? 'Failed to add contact'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}