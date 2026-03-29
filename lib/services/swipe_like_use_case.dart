import '../models/item.dart';
import '../models/match.dart';
import '../models/notification.dart';
import '../models/swipe.dart';
import '../repositories/item_repository.dart';
import '../repositories/match_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/swipe_repository.dart';

sealed class SwipeLikeResult {}

class Matched extends SwipeLikeResult {
  final Match match;
  Matched(this.match);
}

class NotificationSent extends SwipeLikeResult {}

class SwipeLikeUseCase {
  final SwipeRepository swipeRepository;
  final MatchRepository matchRepository;
  final ItemRepository itemRepository;
  final NotificationRepository notificationRepository;

  SwipeLikeUseCase({
    required this.swipeRepository,
    required this.matchRepository,
    required this.itemRepository,
    required this.notificationRepository,
  });

  Future<SwipeLikeResult> execute(String swiperId, Item item) async {
    await swipeRepository.createSwipe(Swipe(
      swiperId: swiperId,
      itemId: item.id,
      itemOwnerId: item.userId,
      direction: 'like',
    ));

    final reciprocal = await swipeRepository.findReciprocalLike(
      item.userId,
      swiperId,
    );

    if (reciprocal != null) {
      final reciprocalItems =
          await itemRepository.getActiveItemsByUser(swiperId);
      final reciprocalItem =
          reciprocalItems.where((i) => i.id == reciprocal.itemId).firstOrNull;
      final karmaDelta =
          (reciprocalItem?.karmaValue ?? 0) - item.karmaValue;

      final match = await matchRepository.createMatch(Match(
        userAId: item.userId,
        userBId: swiperId,
        itemAId: reciprocal.itemId,
        itemBId: item.id,
        karmaDelta: karmaDelta,
      ));

      await itemRepository.updateItemStatus(item.id, 'matched');
      await itemRepository.updateItemStatus(reciprocal.itemId, 'matched');

      return Matched(match);
    } else {
      await notificationRepository.createNotification(AppNotification(
        userId: item.userId,
        type: 'item_liked',
        title: 'Your ${item.title} was liked!',
        body: 'Someone liked your item. Check out their inventory!',
        relatedUserId: swiperId,
        relatedItemId: item.id,
      ));
      return NotificationSent();
    }
  }
}
