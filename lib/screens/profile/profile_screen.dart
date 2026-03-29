import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/user.dart';
import '../../repositories/item_repository.dart';
import '../../repositories/match_repository.dart';
import '../../repositories/user_repository.dart';
import '../../theme/karma_colors.dart';

const _allCategories = [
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

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AppUser? _user;
  int _itemCount = 0;
  int _matchCount = 0;
  int _searchRadiusKm = 50;
  final List<String> _wishlistCategories = ['Electronics', 'Books', 'Collectibles'];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final userRepo = context.read<UserRepository>();
      final itemRepo = context.read<ItemRepository>();
      final matchRepo = context.read<MatchRepository>();

      final currentUser = await userRepo.getCurrentUser();
      if (currentUser != null) {
        final items = await itemRepo.getItemsByUser(currentUser.id);
        final matches = await matchRepo.getMatchesForUser(currentUser.id);
        setState(() {
          _user = currentUser;
          _searchRadiusKm = currentUser.searchRadiusKm;
          _itemCount = items.length;
          _matchCount = matches.length;
        });
      }
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _updateSearchRadius(int km) async {
    setState(() => _searchRadiusKm = km);
    final currentUser = _user;
    if (currentUser == null) return;
    try {
      final userRepo = context.read<UserRepository>();
      final updatedUser = await userRepo.updateUser(
          currentUser.id, {'search_radius_km': km});
      setState(() => _user = updatedUser);
    } catch (_) {}
  }

  Future<void> _signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KarmaColors.cream,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: KarmaColors.cream,
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: KarmaColors.amber))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Avatar
                  if (_user?.avatarUrl != null)
                    ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: _user!.avatarUrl!,
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: KarmaColors.amberLight.withValues(alpha: 0.3),
                      ),
                      child: Center(
                        child: Text(
                          (_user?.displayName.isNotEmpty == true
                                  ? _user!.displayName[0]
                                  : '?')
                              .toUpperCase(),
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              color: KarmaColors.amber),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Text(_user?.displayName ?? 'User',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: KarmaColors.charcoal)),
                  if (_user?.bio?.isNotEmpty == true) ...[
                    const SizedBox(height: 4),
                    Text(_user!.bio!,
                        style: TextStyle(
                            fontSize: 14, color: KarmaColors.charcoalLight),
                        textAlign: TextAlign.center),
                  ],
                  const SizedBox(height: 20),
                  // Karma Credits
                  Card(
                    color: KarmaColors.amber,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: SizedBox(
                      width: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Text('Karma Credits',
                                style: TextStyle(
                                    fontSize: 14, color: KarmaColors.white)),
                            const SizedBox(height: 4),
                            Text('${_user?.karmaCredits ?? 0}',
                                style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: KarmaColors.white)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Stats
                  Card(
                    color: KarmaColors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _StatItem(count: _itemCount, label: 'items'),
                          Container(
                              width: 1,
                              height: 40,
                              color: KarmaColors.charcoalLight
                                  .withValues(alpha: 0.2)),
                          _StatItem(count: _matchCount, label: 'matches'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Wishlist categories
                  Card(
                    color: KarmaColors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Wishlist Categories',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: KarmaColors.charcoal)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: _allCategories.map((category) {
                              final isSelected =
                                  _wishlistCategories.contains(category);
                              return FilterChip(
                                selected: isSelected,
                                label: Text(category),
                                onSelected: (_) {},
                                selectedColor:
                                    KarmaColors.amber.withValues(alpha: 0.2),
                                checkmarkColor: KarmaColors.amberDark,
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Search radius
                  Card(
                    color: KarmaColors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Search Radius',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: KarmaColors.charcoal)),
                              Text('$_searchRadiusKm km',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: KarmaColors.amber)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Slider(
                            value: _searchRadiusKm.toDouble(),
                            onChanged: (v) =>
                                _updateSearchRadius(v.round()),
                            min: 5,
                            max: 200,
                            divisions: 39,
                            activeColor: KarmaColors.amber,
                            inactiveColor:
                                KarmaColors.amberLight.withValues(alpha: 0.3),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('5 km',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: KarmaColors.charcoalLight)),
                              Text('200 km',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: KarmaColors.charcoalLight)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Sign out
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _signOut,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: KarmaColors.coral,
                        side: BorderSide(color: KarmaColors.coral),
                      ),
                      child: Text('Sign Out',
                          style: TextStyle(
                              fontSize: 14, color: KarmaColors.coral)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final int count;
  final String label;
  const _StatItem({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('$count',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: KarmaColors.charcoal)),
        Text(label,
            style: TextStyle(fontSize: 12, color: KarmaColors.charcoalLight)),
      ],
    );
  }
}
