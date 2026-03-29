import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/item.dart';
import '../../models/match.dart' as app;
import '../../models/message.dart';
import '../../models/user.dart';
import '../../repositories/item_repository.dart';
import '../../repositories/match_repository.dart';
import '../../repositories/message_repository.dart';
import '../../repositories/user_repository.dart';
import '../../theme/karma_colors.dart';

class ChatScreen extends StatefulWidget {
  final String matchId;
  const ChatScreen({super.key, required this.matchId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  List<Message> _messages = [];
  app.Match? _match;
  AppUser? _otherUser;
  Item? _myItem;
  Item? _theirItem;
  String _currentUserId = '';
  bool _loading = true;
  bool _sending = false;
  RealtimeChannel? _channel;

  @override
  void initState() {
    super.initState();
    _loadChat();
    _subscribeToMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _channel?.unsubscribe();
    super.dispose();
  }

  Future<void> _loadChat() async {
    setState(() => _loading = true);
    try {
      final userRepo = context.read<UserRepository>();
      final messageRepo = context.read<MessageRepository>();
      final itemRepo = context.read<ItemRepository>();

      final userId = await userRepo.getCurrentUserId();
      _currentUserId = userId;

      final matches = await Supabase.instance.client
          .from('matches')
          .select()
          .eq('id', widget.matchId);
      final matchData = (matches as List).isNotEmpty
          ? app.Match.fromJson(matches.first)
          : null;
      _match = matchData;

      if (matchData != null) {
        final otherUserId = matchData.userAId == userId
            ? matchData.userBId
            : matchData.userAId;
        _otherUser = await userRepo.getUserById(otherUserId);

        final myItemId = matchData.userAId == userId
            ? matchData.itemAId
            : matchData.itemBId;
        final theirItemId = matchData.userAId == userId
            ? matchData.itemBId
            : matchData.itemAId;

        _myItem = await itemRepo.getItemById(myItemId);
        _theirItem = await itemRepo.getItemById(theirItemId);
      }

      _messages = await messageRepo.getMessages(widget.matchId);
    } catch (e) {
      debugPrint('Chat load failed: $e');
    }
    setState(() => _loading = false);
    _scrollToBottom();
  }

  void _subscribeToMessages() {
    _channel = Supabase.instance.client
        .channel('chat-${widget.matchId}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'match_id',
            value: widget.matchId,
          ),
          callback: (payload) {
            final newMessage = Message.fromJson(payload.newRecord);
            if (!_messages.any((m) => m.id == newMessage.id)) {
              setState(() => _messages.add(newMessage));
              _scrollToBottom();
            }
          },
        )
        .subscribe();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty || _sending) return;

    _messageController.clear();
    setState(() => _sending = true);

    try {
      final messageRepo = context.read<MessageRepository>();
      final sent = await messageRepo.sendMessage(Message(
        matchId: widget.matchId,
        senderId: _currentUserId,
        content: content,
      ));
      if (!_messages.any((m) => m.id == sent.id)) {
        setState(() => _messages.add(sent));
        _scrollToBottom();
      }
    } catch (e) {
      debugPrint('Send failed: $e');
    }
    setState(() => _sending = false);
  }

  Future<void> _confirmTrade() async {
    try {
      final matchRepo = context.read<MatchRepository>();
      await matchRepo.updateMatchStatus(widget.matchId, 'accepted');
      final matches = await Supabase.instance.client
          .from('matches')
          .select()
          .eq('id', widget.matchId);
      if ((matches as List).isNotEmpty) {
        setState(() => _match = app.Match.fromJson(matches.first));
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KarmaColors.cream,
      appBar: AppBar(
        title: Text(_otherUser?.displayName ?? 'Chat',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        backgroundColor: KarmaColors.white,
        actions: [
          if (_match?.status == 'pending')
            IconButton(
              onPressed: () => _showConfirmDialog(),
              icon: Icon(Icons.check, color: KarmaColors.teal),
              tooltip: 'Confirm Trade',
            )
          else if (_match != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: KarmaColors.teal.withValues(alpha: 0.1),
                ),
                child: Center(
                  child: Text(
                    _match!.status[0].toUpperCase() +
                        _match!.status.substring(1),
                    style: TextStyle(
                        fontSize: 11, color: KarmaColors.teal),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: KarmaColors.amber))
          : Column(
              children: [
                _ItemsHeader(
                  myItem: _myItem,
                  theirItem: _theirItem,
                  karmaDelta: _match?.karmaDelta ?? 0,
                ),
                Expanded(
                  child: ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    itemCount: _messages.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      return _MessageBubble(
                        message: message,
                        isFromMe: message.senderId == _currentUserId,
                      );
                    },
                  ),
                ),
                // Message input
                Container(
                  color: KarmaColors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            decoration: InputDecoration(
                              hintText: 'Type a message...',
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24)),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide:
                                    BorderSide(color: KarmaColors.amber),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                            ),
                            maxLines: 3,
                            minLines: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: _sendMessage,
                          icon: Icon(Icons.send,
                              color: _messageController.text
                                          .trim()
                                          .isNotEmpty &&
                                      !_sending
                                  ? KarmaColors.amber
                                  : KarmaColors.charcoalLight),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  void _showConfirmDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: KarmaColors.cream,
        title: Text('Confirm Trade',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: KarmaColors.charcoal)),
        content: const Text(
            'Are you sure you want to confirm this trade? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(color: KarmaColors.charcoalLight)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _confirmTrade();
            },
            child: Text('Confirm',
                style: TextStyle(color: KarmaColors.teal)),
          ),
        ],
      ),
    );
  }
}

class _ItemsHeader extends StatelessWidget {
  final Item? myItem;
  final Item? theirItem;
  final int karmaDelta;

  const _ItemsHeader({this.myItem, this.theirItem, this.karmaDelta = 0});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: KarmaColors.white,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(child: _ItemColumn(item: myItem, label: 'Your item')),
            Column(
              children: [
                Text('\u21C6',
                    style: TextStyle(
                        fontSize: 20, color: KarmaColors.charcoalLight)),
                const SizedBox(height: 2),
                Text(
                  '${karmaDelta > 0 ? "+" : ""}$karmaDelta K',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: karmaDelta > 0
                        ? KarmaColors.teal
                        : karmaDelta < 0
                            ? KarmaColors.coral
                            : KarmaColors.charcoalLight,
                  ),
                ),
              ],
            ),
            Expanded(
                child: _ItemColumn(item: theirItem, label: 'Their item')),
          ],
        ),
      ),
    );
  }
}

class _ItemColumn extends StatelessWidget {
  final Item? item;
  final String label;

  const _ItemColumn({this.item, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (item?.imageUrls.isNotEmpty == true)
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: item!.imageUrls.first,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
            ),
          )
        else
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: KarmaColors.amberLight.withValues(alpha: 0.3),
            ),
            child: Center(
              child: Text('?',
                  style: TextStyle(fontSize: 18, color: KarmaColors.amber)),
            ),
          ),
        const SizedBox(height: 4),
        Text(
          item?.title ?? label,
          style: TextStyle(fontSize: 11, color: KarmaColors.charcoal),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final Message message;
  final bool isFromMe;

  const _MessageBubble({required this.message, required this.isFromMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isFromMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: isFromMe
              ? KarmaColors.amberLight.withValues(alpha: 0.4)
              : KarmaColors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isFromMe ? 16 : 4),
            bottomRight: Radius.circular(isFromMe ? 4 : 16),
          ),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 2,
                offset: const Offset(0, 1)),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(message.content,
            style: TextStyle(fontSize: 14, color: KarmaColors.charcoal)),
      ),
    );
  }
}
