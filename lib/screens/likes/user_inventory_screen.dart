import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/item.dart';
import '../../models/match.dart';
import '../../repositories/item_repository.dart';
import '../../repositories/user_repository.dart';
import '../../services/swipe_like_use_case.dart';
import '../../theme/karma_colors.dart';
import '../../widgets/item_card.dart';

class UserInventoryScreen extends StatefulWidget {
  final String userId;
  final String userName;

  const UserInventoryScreen({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  State<UserInventoryScreen> createState() => _UserInventoryScreenState();
}

class _UserInventoryScreenState extends State<UserInventoryScreen> {
  List<Item> _items = [];
  bool _loading = true;
  Match? _matchResult;
  final Set<String> _likedItemIds = {};

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() => _loading = true);
    try {
      final itemRepo = context.read<ItemRepository>();
      final items = await itemRepo.getActiveItemsByUser(widget.userId);
      setState(() => _items = items);
    } catch (_) {
      setState(() => _items = []);
    }
    setState(() => _loading = false);
  }

  Future<void> _likeItem(Item item) async {
    try {
      final userRepo = context.read<UserRepository>();
      final swipeLikeUseCase = context.read<SwipeLikeUseCase>();
      final currentUserId = await userRepo.getCurrentUserId();
      final result = await swipeLikeUseCase.execute(currentUserId, item);
      setState(() {
        _likedItemIds.add(item.id);
        if (result is Matched) {
          _matchResult = result.match;
        }
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KarmaColors.cream,
      appBar: AppBar(
        title: Text(widget.userName),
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

    if (_items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('No items available',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                  "${widget.userName} hasn't listed any active items yet.",
                  style: TextStyle(
                      fontSize: 16, color: KarmaColors.charcoalLight),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.75,
          ),
          itemCount: _items.length,
          itemBuilder: (context, index) {
            final item = _items[index];
            final alreadyLiked = _likedItemIds.contains(item.id);
            return Stack(
              children: [
                ItemCard(item: item),
                Positioned(
                  top: 4,
                  right: 4,
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: IconButton(
                      onPressed:
                          alreadyLiked ? null : () => _likeItem(item),
                      icon: Icon(
                        alreadyLiked
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 20,
                        color: alreadyLiked
                            ? KarmaColors.coral
                            : KarmaColors.charcoalLight,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor:
                            KarmaColors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        if (_matchResult != null)
          GestureDetector(
            onTap: () => setState(() => _matchResult = null),
            child: Container(
              color: Colors.black54,
              child: Center(
                child: AlertDialog(
                  backgroundColor: KarmaColors.cream,
                  title: Text("It's a Karma Match!",
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          color: KarmaColors.matchGold)),
                  content: const Text(
                      "You both liked each other's items! Start trading now."),
                  actions: [
                    TextButton(
                      onPressed: () =>
                          setState(() => _matchResult = null),
                      child: Text('Awesome!',
                          style: TextStyle(color: KarmaColors.teal)),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
