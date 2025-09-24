import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smartsave/models/user_profile.dart';
import 'package:smartsave/models/update_user_request.dart';
import 'package:smartsave/services/api_service.dart';

class EditProfilePage extends StatefulWidget {
  final UserProfile userProfile;

  const EditProfilePage({Key? key, required this.userProfile}) : super(key: key);

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _countryController;
  late TextEditingController _pincodeController;
  File? _profileImage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.userProfile.firstName ?? '');
    _lastNameController = TextEditingController(text: widget.userProfile.lastName ?? '');
    _countryController = TextEditingController(text: widget.userProfile.country ?? '');
    _pincodeController = TextEditingController(text: widget.userProfile.pincode ?? '');
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _countryController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _profileImage = File(picked.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    final apiService = ApiService();

    String? profileImageUrl = widget.userProfile.profilePictureUrl;
    if (_profileImage != null) {
      await apiService.uploadProfilePicture(_profileImage!);
      final userJson = await apiService.getCurrentUser();
      profileImageUrl = userJson['profilePictureUrl'];
    }

    final updateRequest = UpdateUserRequest(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      country: _countryController.text,
      pincode: _pincodeController.text,
      profilePictureUrl: profileImageUrl,
    );

    final updatedProfile = await apiService.updateUser(updateRequest);

    setState(() => _isSaving = false);
    if (Navigator.canPop(context)) {
      Navigator.pop(context, updatedProfile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _profileImage != null ||
        (widget.userProfile.profilePictureUrl != null && widget.userProfile.profilePictureUrl!.isNotEmpty);

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 48,
                backgroundColor: Colors.grey[300],
                backgroundImage: _profileImage != null
                    ? FileImage(_profileImage!)
                    : (widget.userProfile.profilePictureUrl != null &&
                    widget.userProfile.profilePictureUrl!.isNotEmpty
                    ? NetworkImage(widget.userProfile.profilePictureUrl!)
                    : null) as ImageProvider<Object>?,
                child: !hasImage
                    ? const Icon(Icons.person, size: 48, color: Colors.white70)
                    : null,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _firstNameController,
              decoration: const InputDecoration(labelText: 'First Name'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _lastNameController,
              decoration: const InputDecoration(labelText: 'Last Name'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _countryController,
              decoration: const InputDecoration(labelText: 'Country'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _pincodeController,
              decoration: const InputDecoration(labelText: 'Pincode'),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isSaving ? null : _saveProfile,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
