import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/item.dart';
import '../../models/match.dart';
import '../../models/swipe.dart';
import '../../repositories/swipe_repository.dart';
import '../../repositories/user_repository.dart';
import '../../services/swipe_like_use_case.dart';
import '../../theme/karma_colors.dart';
import '../../widgets/swipeable_card.dart';

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  List<Item> _feedItems = [];
  Item? _currentItem;
  bool _loading = true;
  bool _refreshing = false;
  Match? _matchResult;

  @override
  void initState() {
    super.initState();
    _loadFeed();
  }

  Future<void> _loadFeed({bool isRefresh = false}) async {
    setState(() {
      if (isRefresh) {
        _refreshing = true;
      } else {
        _loading = true;
      }
    });

    try {
      final userRepo = context.read<UserRepository>();
      final swipeRepo = context.read<SwipeRepository>();
      final userId = await userRepo.getCurrentUserId();

      final swipedItemIds =
          (await swipeRepo.getSwipedItemIds(userId)).toSet();

      final allActiveItems = await Supabase.instance.client
          .from('items')
          .select()
          .eq('status', 'active')
          .neq('user_id', userId);

      final items = (allActiveItems as List)
          .map((e) => Item.fromJson(e))
          .where((item) => !swipedItemIds.contains(item.id))
          .toList();

      setState(() {
        _feedItems = items;
        _currentItem = items.isNotEmpty ? items.first : null;
      });
    } catch (_) {
      setState(() {
        _feedItems = [];
        _currentItem = null;
      });
    }

    setState(() {
      _loading = false;
      _refreshing = false;
    });
  }

  void _advanceToNext() {
    if (_feedItems.isNotEmpty) {
      _feedItems.removeAt(0);
      setState(() {
        _currentItem = _feedItems.isNotEmpty ? _feedItems.first : null;
      });
    }
  }

  Future<void> _onLike() async {
    final item = _currentItem;
    if (item == null) return;
    _advanceToNext();

    try {
      final userRepo = context.read<UserRepository>();
      final swipeLikeUseCase = context.read<SwipeLikeUseCase>();
      final userId = await userRepo.getCurrentUserId();
      final result = await swipeLikeUseCase.execute(userId, item);
      if (result is Matched) {
        setState(() => _matchResult = result.match);
      }
    } catch (_) {}
  }

  Future<void> _onPass() async {
    final item = _currentItem;
    if (item == null) return;
    _advanceToNext();

    try {
      final userRepo = context.read<UserRepository>();
      final swipeRepo = context.read<SwipeRepository>();
      final userId = await userRepo.getCurrentUserId();
      await swipeRepo.createSwipe(Swipe(
        swiperId: userId,
        itemId: item.id,
        itemOwnerId: item.userId,
        direction: 'pass',
      ));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KarmaColors.cream,
      appBar: AppBar(
        title: const Text('Karma Flow'),
        backgroundColor: KarmaColors.cream,
      ),
      body: RefreshIndicator(
        onRefresh: () => _loadFeed(isRefresh: true),
        color: KarmaColors.amber,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: KarmaColors.amber));
    }

    if (_currentItem == null) {
      return ListView(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('No items to discover',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text('Pull down to refresh or check back later!',
                    style: TextStyle(
                        fontSize: 16, color: KarmaColors.charcoalLight),
                    textAlign: TextAlign.center),
              ],
            ),
          ),
        ],
      );
    }

    return Stack(
      children: [
        Column(
          children: [
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Center(
                  child: SwipeableCard(
                    key: ValueKey(_currentItem!.id),
                    item: _currentItem!,
                    onLike: _onLike,
                    onPass: _onPass,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ActionButton(
                    icon: Icons.close,
                    color: KarmaColors.coral,
                    onPressed: _onPass,
                    label: 'Pass',
                  ),
                  _ActionButton(
                    icon: Icons.favorite,
                    color: KarmaColors.teal,
                    onPressed: _onLike,
                    label: 'Like',
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_matchResult != null)
          _MatchDialog(
            onDismiss: () => setState(() => _matchResult = null),
          ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;
  final String label;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onPressed,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 32, color: color),
      style: IconButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        minimumSize: const Size(64, 64),
      ),
      tooltip: label,
    );
  }
}

class _MatchDialog extends StatelessWidget {
  final VoidCallback onDismiss;
  const _MatchDialog({required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onDismiss,
      child: Container(
        color: Colors.black54,
        child: Center(
          child: AlertDialog(
            backgroundColor: KarmaColors.cream,
            title: Text("It's a Match!",
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: KarmaColors.matchGold)),
            content: const Text(
                "You both liked each other's items! Start trading now."),
            actions: [
              TextButton(
                onPressed: onDismiss,
                child: Text('Awesome!',
                    style: TextStyle(color: KarmaColors.teal)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
