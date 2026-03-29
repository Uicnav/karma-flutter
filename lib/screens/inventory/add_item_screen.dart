import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/item.dart';
import '../../models/value_tier.dart';
import '../../repositories/item_repository.dart';
import '../../repositories/user_repository.dart';
import '../../services/storage_service.dart';
import '../../theme/karma_colors.dart';

const _maxPhotos = 10;
const _categories = [
  'Electronics',
  'Books',
  'Clothing',
  'Sports',
  'Music',
  'Home & Garden',
  'Toys & Games',
  'Art',
  'Collectibles',
  'Other',
];

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _category = '';
  ValueTier _tier = ValueTier.trinket;
  final List<String> _imageUrls = [];
  bool _saving = false;
  bool _uploading = false;
  String? _error;
  final _picker = ImagePicker();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_imageUrls.length >= _maxPhotos) {
      setState(() => _error = 'Maximum $_maxPhotos photos allowed');
      return;
    }
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (pickedFile == null) return;

      setState(() {
        _uploading = true;
        _error = null;
      });

      final bytes = await pickedFile.readAsBytes();
      final userRepo = context.read<UserRepository>();
      final storageService = context.read<StorageService>();
      final userId = await userRepo.getCurrentUserId();
      final fileName = 'img_${Random().nextInt(999999999)}.jpg';
      final url =
          await storageService.uploadItemImage(userId, bytes, fileName);
      setState(() => _imageUrls.add(url));
    } catch (e) {
      setState(() => _error = 'Failed to upload image');
    } finally {
      setState(() => _uploading = false);
    }
  }

  void _showPhotoSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: KarmaColors.cream,
        title: const Text('Add Photo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
                icon: const Icon(Icons.camera_alt, size: 20),
                label: const Text('Take Photo'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: KarmaColors.amber,
                    foregroundColor: Colors.white),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
                icon: const Icon(Icons.photo_library, size: 20),
                label: const Text('Choose from Gallery'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: KarmaColors.teal,
                    foregroundColor: Colors.white),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(color: KarmaColors.charcoalLight)),
          ),
        ],
      ),
    );
  }

  Future<void> _saveItem() async {
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final userRepo = context.read<UserRepository>();
      final itemRepo = context.read<ItemRepository>();
      final userId = await userRepo.getCurrentUserId();
      final item = Item(
        userId: userId,
        title: _titleController.text,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        tier: _tier,
        category: _category,
        imageUrls: _imageUrls,
        karmaValue: _tier.karmaCredits,
      );
      await itemRepo.createItem(item);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KarmaColors.cream,
      appBar: AppBar(
        title: const Text('Add Item'),
        backgroundColor: KarmaColors.cream,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Photos',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: KarmaColors.charcoal)),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ..._imageUrls.asMap().entries.map((entry) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CachedNetworkImage(
                                imageUrl: entry.value,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () => setState(
                                    () => _imageUrls.removeAt(entry.key)),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: KarmaColors.charcoal
                                        .withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(Icons.close,
                                      color: KarmaColors.white, size: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                  if (_imageUrls.length < _maxPhotos)
                    GestureDetector(
                      onTap: _uploading ? null : _showPhotoSourceDialog,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color:
                              KarmaColors.amberLight.withValues(alpha: 0.2),
                        ),
                        child: _uploading
                            ? Center(
                                child: SizedBox(
                                    width: 28,
                                    height: 28,
                                    child: CircularProgressIndicator(
                                        color: KarmaColors.amber,
                                        strokeWidth: 2)))
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add,
                                      color: KarmaColors.amber, size: 28),
                                  Text(
                                      '${_imageUrls.length}/$_maxPhotos',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: KarmaColors.amber)),
                                ],
                              ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              minLines: 3,
              maxLines: 5,
            ),
            const SizedBox(height: 16),
            Text('Category',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: KarmaColors.charcoal)),
            const SizedBox(height: 4),
            DropdownButtonFormField<String>(
              initialValue: _category.isEmpty ? null : _category,
              hint: const Text('Select a category'),
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v ?? ''),
            ),
            const SizedBox(height: 24),
            Text('Value Tier',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: KarmaColors.charcoal)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ValueTier.values.map((valueTier) {
                return FilterChip(
                  selected: _tier == valueTier,
                  label: Text(
                      '${valueTier.name.toUpperCase()} (${valueTier.karmaCredits})'),
                  onSelected: (_) => setState(() => _tier = valueTier),
                  selectedColor: KarmaColors.amber,
                  labelStyle: TextStyle(
                      color: _tier == valueTier
                          ? KarmaColors.white
                          : null),
                  checkmarkColor: KarmaColors.white,
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[
              Text(_error!,
                  style: TextStyle(color: KarmaColors.coral, fontSize: 12)),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _titleController.text.isNotEmpty &&
                        _category.isNotEmpty &&
                        !_saving &&
                        !_uploading
                    ? _saveItem
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: KarmaColors.amber,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('List Item'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
