import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/item.dart';
import '../../models/match.dart';
import '../../models/user.dart';
import '../../repositories/item_repository.dart';
import '../../repositories/match_repository.dart';
import '../../repositories/user_repository.dart';
import '../../theme/karma_colors.dart';
import 'chat_screen.dart';

class MatchWithDetails {
  final Match match;
  final AppUser? otherUser;
  final Item? myItem;
  final Item? theirItem;

  MatchWithDetails({
    required this.match,
    this.otherUser,
    this.myItem,
    this.theirItem,
  });
}

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  List<MatchWithDetails> _matches = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      final userRepo = context.read<UserRepository>();
      final matchRepo = context.read<MatchRepository>();
      final itemRepo = context.read<ItemRepository>();

      final appUser = await userRepo.getCurrentUser();
      if (appUser == null) {
        setState(() => _loading = false);
        return;
      }

      final rawMatches = await matchRepo.getMatchesForUser(appUser.id);

      final otherUserIds = rawMatches
          .map((m) => m.userAId == appUser.id ? m.userBId : m.userAId)
          .toSet()
          .toList();

      final allItemIds = rawMatches
          .expand((m) => [m.itemAId, m.itemBId])
          .toSet()
          .toList();

      final users = otherUserIds.isNotEmpty
          ? {for (final u in await userRepo.getUsersByIds(otherUserIds)) u.id: u}
          : <String, AppUser>{};

      final items = <String, Item?>{};
      for (final itemId in allItemIds) {
        items[itemId] = await itemRepo.getItemById(itemId);
      }

      setState(() {
        _matches = rawMatches.map((match) {
          final isUserA = match.userAId == appUser.id;
          final otherUserId = isUserA ? match.userBId : match.userAId;
          final myItemId = isUserA ? match.itemAId : match.itemBId;
          final theirItemId = isUserA ? match.itemBId : match.itemAId;

          return MatchWithDetails(
            match: match,
            otherUser: users[otherUserId],
            myItem: items[myItemId],
            theirItem: items[theirItemId],
          );
        }).toList();
      });
    } catch (_) {
      setState(() => _matches = []);
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KarmaColors.cream,
      appBar: AppBar(
        title: const Text('Matches'),
        backgroundColor: KarmaColors.cream,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: KarmaColors.amber));
    }

    if (_matches.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('No matches yet',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text('Start swiping!',
                  style: TextStyle(
                      fontSize: 16, color: KarmaColors.charcoalLight),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _matches.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final matchWithDetails = _matches[index];
        return _MatchCard(
          matchWithDetails: matchWithDetails,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ChatScreen(matchId: matchWithDetails.match.id),
            ),
          ),
        );
      },
    );
  }
}

class _MatchCard extends StatelessWidget {
  final MatchWithDetails matchWithDetails;
  final VoidCallback onTap;

  const _MatchCard({required this.matchWithDetails, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final otherUser = matchWithDetails.otherUser;
    final myItem = matchWithDetails.myItem;
    final theirItem = matchWithDetails.theirItem;
    final match = matchWithDetails.match;

    return Card(
      color: KarmaColors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              if (otherUser?.avatarUrl != null)
                ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: otherUser!.avatarUrl!,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: KarmaColors.amberLight.withValues(alpha: 0.3),
                  ),
                  child: Center(
                    child: Text(
                      (otherUser?.displayName.isNotEmpty == true
                              ? otherUser!.displayName[0]
                              : '?')
                          .toUpperCase(),
                      style:
                          TextStyle(fontSize: 18, color: KarmaColors.amber),
                    ),
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(otherUser?.displayName ?? 'Unknown user',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: KarmaColors.charcoal),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _ItemThumbnail(
                            imageUrl: myItem?.imageUrls.isNotEmpty == true
                                ? myItem!.imageUrls.first
                                : null),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4),
                          child: Text('\u21C6',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: KarmaColors.charcoalLight)),
                        ),
                        _ItemThumbnail(
                            imageUrl:
                                theirItem?.imageUrls.isNotEmpty == true
                                    ? theirItem!.imageUrls.first
                                    : null),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${match.karmaDelta > 0 ? "+" : ""}${match.karmaDelta} Karma',
                      style: TextStyle(
                        fontSize: 11,
                        color: match.karmaDelta > 0
                            ? KarmaColors.teal
                            : match.karmaDelta < 0
                                ? KarmaColors.coral
                                : KarmaColors.charcoalLight,
                      ),
                    ),
                  ],
                ),
              ),
              // Status badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: match.status == 'accepted'
                      ? KarmaColors.teal.withValues(alpha: 0.1)
                      : match.status == 'completed'
                          ? KarmaColors.amber.withValues(alpha: 0.1)
                          : KarmaColors.charcoalLight
                              .withValues(alpha: 0.1),
                ),
                child: Text(
                  match.status[0].toUpperCase() +
                      match.status.substring(1),
                  style: TextStyle(
                    fontSize: 11,
                    color: match.status == 'accepted'
                        ? KarmaColors.teal
                        : match.status == 'completed'
                            ? KarmaColors.amber
                            : KarmaColors.charcoalLight,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemThumbnail extends StatelessWidget {
  final String? imageUrl;
  const _ItemThumbnail({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: CachedNetworkImage(
            imageUrl: imageUrl!, width: 28, height: 28, fit: BoxFit.cover),
      );
    }
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: KarmaColors.amberLight.withValues(alpha: 0.3),
      ),
      child: Center(
        child: Text('?',
            style: TextStyle(fontSize: 11, color: KarmaColors.amber)),
      ),
    );
  }
}
