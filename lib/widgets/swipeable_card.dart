import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/item.dart';
import '../theme/karma_colors.dart';

class SwipeableCard extends StatefulWidget {
  final Item item;
  final VoidCallback onLike;
  final VoidCallback onPass;

  const SwipeableCard({
    super.key,
    required this.item,
    required this.onLike,
    required this.onPass,
  });

  @override
  State<SwipeableCard> createState() => _SwipeableCardState();
}

class _SwipeableCardState extends State<SwipeableCard>
    with SingleTickerProviderStateMixin {
  double _offsetX = 0;
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    final rotation = _offsetX / 40 * pi / 180;
    final alpha = 1.0 - (_offsetX.abs() / 800).clamp(0.0, 0.4);

    return GestureDetector(
      onPanStart: (_) => setState(() => _isDragging = true),
      onPanUpdate: (details) {
        setState(() => _offsetX += details.delta.dx);
      },
      onPanEnd: (_) {
        if (_offsetX > 150) {
          widget.onLike();
        } else if (_offsetX < -150) {
          widget.onPass();
        }
        setState(() {
          _isDragging = false;
          _offsetX = 0;
        });
      },
      child: AnimatedContainer(
        duration:
            _isDragging ? Duration.zero : const Duration(milliseconds: 300),
        curve: Curves.elasticOut,
        transform: Matrix4.identity()
          ..setTranslationRaw(_isDragging ? _offsetX : 0.0, 0.0, 0.0)
          ..rotateZ(rotation),
        child: Opacity(
          opacity: alpha,
          child: Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 8,
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: double.infinity,
              height: 500,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (widget.item.imageUrls.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: widget.item.imageUrls.first,
                      fit: BoxFit.cover,
                    ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      color: Colors.white.withValues(alpha: 0.9),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.item.title,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Chip(
                                  label: Text(
                                      widget.item.tier.name.toUpperCase())),
                              const SizedBox(width: 8),
                              Chip(label: Text(widget.item.category)),
                            ],
                          ),
                          if (widget.item.description != null) ...[
                            const SizedBox(height: 4),
                            Text(widget.item.description!,
                                style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (_offsetX > 50)
                    Positioned(
                      top: 24,
                      left: 24,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: KarmaColors.teal,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('LIKE',
                            style: TextStyle(
                                color: KarmaColors.white,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  if (_offsetX < -50)
                    Positioned(
                      top: 24,
                      right: 24,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: KarmaColors.coral,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('PASS',
                            style: TextStyle(
                                color: KarmaColors.white,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
