import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'repositories/user_repository.dart';
import 'repositories/item_repository.dart';
import 'repositories/swipe_repository.dart';
import 'repositories/match_repository.dart';
import 'repositories/message_repository.dart';
import 'repositories/notification_repository.dart';
import 'services/storage_service.dart';
import 'services/swipe_like_use_case.dart';

List<SingleChildWidget> appProviders = [
  Provider(create: (_) => UserRepository()),
  Provider(create: (_) => ItemRepository()),
  Provider(create: (_) => SwipeRepository()),
  Provider(create: (_) => MatchRepository()),
  Provider(create: (_) => MessageRepository()),
  Provider(create: (_) => NotificationRepository()),
  Provider(create: (_) => StorageService()),
  ProxyProvider4<SwipeRepository, MatchRepository, ItemRepository,
      NotificationRepository, SwipeLikeUseCase>(
    update: (_, swipe, match, item, notif, __) => SwipeLikeUseCase(
      swipeRepository: swipe,
      matchRepository: match,
      itemRepository: item,
      notificationRepository: notif,
    ),
  ),
];
