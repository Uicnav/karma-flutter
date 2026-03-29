import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/notification.dart';
import '../../models/user.dart';
import '../../repositories/notification_repository.dart';
import '../../repositories/user_repository.dart';
import '../../theme/karma_colors.dart';
import 'user_inventory_screen.dart';

class LikeNotification {
  final AppNotification notification;
  final AppUser? likerUser;
  LikeNotification({required this.notification, this.likerUser});
}

class LikesScreen extends StatefulWidget {
  const LikesScreen({super.key});

  @override
  State<LikesScreen> createState() => _LikesScreenState();
}

class _LikesScreenState extends State<LikesScreen> {
  List<LikeNotification> _notifications = [];
  bool _loading = true;
  final Map<String, AppUser?> _userCache = {};

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      final userRepo = context.read<UserRepository>();
      final notifRepo = context.read<NotificationRepository>();

      final appUser = await userRepo.getCurrentUser();
      if (appUser == null) {
        setState(() => _loading = false);
        return;
      }

      final rawNotifications =
          (await notifRepo.getUnreadNotifications(appUser.id))
              .where((n) => n.type == 'item_liked')
              .toList();

      final uniqueUserIds = rawNotifications
          .map((n) => n.relatedUserId)
          .where((id) => id != null && !_userCache.containsKey(id))
          .cast<String>()
          .toSet()
          .toList();

      if (uniqueUserIds.isNotEmpty) {
        final users = await userRepo.getUsersByIds(uniqueUserIds);
        for (final user in users) {
          _userCache[user.id] = user;
        }
        for (final id in uniqueUserIds) {
          _userCache.putIfAbsent(id, () => null);
        }
      }

      setState(() {
        _notifications = rawNotifications
            .map((n) => LikeNotification(
                  notification: n,
                  likerUser:
                      n.relatedUserId != null ? _userCache[n.relatedUserId] : null,
                ))
            .toList();
      });
    } catch (_) {
      setState(() => _notifications = []);
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KarmaColors.cream,
      appBar: AppBar(
        title: const Text('Likes'),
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

    if (_notifications.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('No likes yet',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text('Keep listing items!',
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
      itemCount: _notifications.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final likeNotif = _notifications[index];
        return _LikeNotificationCard(
          likeNotification: likeNotif,
          onTap: () {
            final userId = likeNotif.notification.relatedUserId;
            final userName =
                likeNotif.likerUser?.displayName ?? 'User';
            if (userId != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UserInventoryScreen(
                      userId: userId, userName: userName),
                ),
              );
            }
          },
        );
      },
    );
  }
}

class _LikeNotificationCard extends StatelessWidget {
  final LikeNotification likeNotification;
  final VoidCallback onTap;

  const _LikeNotificationCard({
    required this.likeNotification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final notification = likeNotification.notification;
    final likerUser = likeNotification.likerUser;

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
              if (likerUser?.avatarUrl != null)
                ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: likerUser!.avatarUrl!,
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
                      (likerUser?.displayName.isNotEmpty == true
                              ? likerUser!.displayName[0]
                              : '?')
                          .toUpperCase(),
                      style: TextStyle(
                          fontSize: 18, color: KarmaColors.amber),
                    ),
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(notification.title,
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: KarmaColors.charcoal),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(
                      '${likerUser?.displayName ?? "Someone"} liked your item',
                      style: TextStyle(
                          fontSize: 14, color: KarmaColors.charcoalLight),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
