import 'package:flutter/material.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class ProfileSetupScreen extends StatefulWidget {
  final UserModel user;
  final AuthRepository authRepo;
  final Function(UserModel) onProfileComplete;

  const ProfileSetupScreen({
    super.key,
    required this.user,
    required this.authRepo,
    required this.onProfileComplete,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  int _selectedAvatarIndex = 0;
  bool _isLoading = false;

  final List<String> _avatars = [
    '🍔', '🍕', '🥗', '🍣', '🍛', '🌮'
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submitProfile() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your full name.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final updatedUser = UserModel(
      uid: widget.user.uid,
      role: widget.user.role,
      name: name,
      phone: widget.user.phone,
      email: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
      profilePhotoUrl: _avatars[_selectedAvatarIndex],
      createdAt: widget.user.createdAt,
    );

    await widget.authRepo.updateProfile(updatedUser);
    setState(() => _isLoading = false);

    widget.onProfileComplete(updatedUser);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tell us about yourself 🍽️',
                style: AppTypography.displayLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Personalize your food ordering experience.',
                style: AppTypography.bodyMedium,
              ),
              const SizedBox(height: 28),

              // Avatar Selector
              const Text(
                'CHOOSE YOUR FOODIE AVATAR',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_avatars.length, (index) {
                  final isSelected = _selectedAvatarIndex == index;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedAvatarIndex = index),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? AppColors.primary.withOpacity(0.15) : Colors.grey.shade100,
                        border: Border.all(
                          color: isSelected ? AppColors.primary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _avatars[index],
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 28),

              // Name Field
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  hintText: 'e.g. Rahul Sharma',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),

              // Email Field
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address (Optional)',
                  hintText: 'e.g. rahul@example.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 16),

              // Phone (Disabled)
              TextField(
                enabled: false,
                controller: TextEditingController(text: widget.user.phone),
                decoration: const InputDecoration(
                  labelText: 'Verified Phone Number',
                  prefixIcon: Icon(Icons.phone_iphone),
                  suffixIcon: Icon(Icons.check_circle, color: AppColors.vegGreen),
                ),
              ),
              const SizedBox(height: 36),

              AppButton(
                text: 'COMPLETE & START ORDERING',
                isLoading: _isLoading,
                onPressed: _submitProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
