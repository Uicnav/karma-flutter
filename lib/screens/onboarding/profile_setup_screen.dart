import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/user.dart';
import '../../models/wishlist.dart';
import '../../repositories/user_repository.dart';
import '../../theme/karma_colors.dart';

const _wishlistCategories = [
  'Electronics',
  'Books',
  'Clothing',
  'Home & Garden',
  'Sports',
  'Toys & Games',
  'Music',
  'Art',
  'Collectibles',
  'Other',
];

class ProfileSetupScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const ProfileSetupScreen({super.key, required this.onComplete});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _displayNameController = TextEditingController();
  final _bioController = TextEditingController();
  final Set<String> _selectedCategories = {};
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _displayNameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_displayNameController.text.trim().isEmpty) {
      setState(() => _error = 'Please enter a display name');
      return;
    }
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final authUser = Supabase.instance.client.auth.currentUser;
      if (authUser == null) {
        setState(() => _error = 'Authentication error. Please try again.');
        return;
      }

      final userRepo = context.read<UserRepository>();
      final createdUser = await userRepo.createUser(AppUser(
        authId: authUser.id,
        displayName: _displayNameController.text.trim(),
        bio: _bioController.text.trim().isEmpty
            ? null
            : _bioController.text.trim(),
      ));

      if (_selectedCategories.isNotEmpty) {
        final wishlists = _selectedCategories.map((category) => Wishlist(
              userId: createdUser.id,
              category: category,
            ));
        await Supabase.instance.client
            .from('wishlists')
            .insert(wishlists.map((w) => w.toJson()).toList());
      }

      widget.onComplete();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KarmaColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('Set Up Your Profile',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: KarmaColors.charcoal)),
              const SizedBox(height: 8),
              Text('Tell the community a little about yourself',
                  style: TextStyle(
                      fontSize: 16, color: KarmaColors.charcoalLight),
                  textAlign: TextAlign.center),
              const SizedBox(height: 32),
              // Avatar placeholder
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: KarmaColors.amberLight.withValues(alpha: 0.3),
                ),
                child: Icon(Icons.camera_alt,
                    color: KarmaColors.amber, size: 36),
              ),
              const SizedBox(height: 8),
              Text('Add a photo',
                  style: TextStyle(
                      fontSize: 12, color: KarmaColors.charcoalLight)),
              const SizedBox(height: 24),
              TextField(
                controller: _displayNameController,
                decoration: InputDecoration(
                  labelText: 'Display Name',
                  hintText: 'How should others know you?',
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: KarmaColors.amber)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _bioController,
                decoration: InputDecoration(
                  labelText: 'Bio (optional)',
                  hintText: 'A few words about you...',
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: KarmaColors.amber)),
                ),
                minLines: 2,
                maxLines: 4,
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('What are you looking for?',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: KarmaColors.charcoal)),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Select categories you\'re interested in',
                    style: TextStyle(
                        fontSize: 14, color: KarmaColors.charcoalLight)),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _wishlistCategories.map((category) {
                  final isSelected = _selectedCategories.contains(category);
                  return FilterChip(
                    selected: isSelected,
                    label: Text(category),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedCategories.add(category);
                        } else {
                          _selectedCategories.remove(category);
                        }
                      });
                    },
                    selectedColor: KarmaColors.amber.withValues(alpha: 0.2),
                    checkmarkColor: KarmaColors.amberDark,
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              // Location card
              Card(
                color: KarmaColors.tealLight.withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Location Access',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: KarmaColors.teal)),
                      const SizedBox(height: 4),
                      Text(
                          'Enable location to discover items near you. You can change this later in settings.',
                          style: TextStyle(
                              fontSize: 12,
                              color: KarmaColors.charcoalLight)),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KarmaColors.teal,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Enable Location'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              if (_error != null) ...[
                Text(_error!,
                    style: TextStyle(
                        color: KarmaColors.coral, fontSize: 12)),
                const SizedBox(height: 8),
              ],
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KarmaColors.amber,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isSaving
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                              color: KarmaColors.white, strokeWidth: 2))
                      : const Text('Complete Setup',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
