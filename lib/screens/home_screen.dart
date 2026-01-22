import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/photo_model.dart';
import '../services/supabase_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SupabaseService _service = SupabaseService();
  final ImagePicker _picker = ImagePicker();

  List<PhotoModel> photos = [];
  Set<String> selectedIds = {};
  bool isLoading = true;
  bool selectionMode = false;

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    final data = await _service.fetchPhotos();
    if (!mounted) return;
    setState(() {
      photos = data;
      isLoading = false;
    });
  }

  // ================= ADD PHOTO (CAMERA / GALLERY) =================
  Future<void> _addPhoto(ImageSource source) async {
    final picked = await _picker.pickImage(source: source);
    if (picked == null) return;

    try {
      await _service.uploadPhoto(File(picked.path));
      await _loadPhotos();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to add photo')),
      );
    }
  }

  // ================= FULLSCREEN VIEW =================
  void _openViewer(PhotoModel photo) {
    final url = _service.getPublicUrl(photo.storagePath);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(backgroundColor: Colors.black),
          body: Center(
            child: InteractiveViewer(
              child: Image.network(url),
            ),
          ),
        ),
      ),
    );
  }

  // ================= MULTI DELETE =================
  Future<void> _deleteSelected() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete photos'),
        content: Text('Delete ${selectedIds.length} selected photos?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final toDelete =
        photos.where((p) => selectedIds.contains(p.id)).toList();

    for (final photo in toDelete) {
      await _service.deletePhoto(photo);
    }

    setState(() {
      photos.removeWhere((p) => selectedIds.contains(p.id));
      selectedIds.clear();
      selectionMode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: selectionMode
            ? Text('${selectedIds.length} selected')
            : const Text('Photo Vault'),
        actions: selectionMode
            ? [
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: _deleteSelected,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    setState(() {
                      selectionMode = false;
                      selectedIds.clear();
                    });
                  },
                )
              ]
            : [],
      ),

      // ================= ADD PHOTO BUTTON =================
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            builder: (_) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo),
                  title: const Text('Gallery'),
                  onTap: () {
                    Navigator.pop(context);
                    _addPhoto(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Camera'),
                  onTap: () {
                    Navigator.pop(context);
                    _addPhoto(ImageSource.camera);
                  },
                ),
              ],
            ),
          );
        },
      ),

      // ================= BODY =================
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : photos.isEmpty
              ? const Center(child: Text('No photos yet. Add some!'))
              : Padding(
                  padding: const EdgeInsets.all(12),
                  child: GridView.builder(
                    itemCount: photos.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemBuilder: (context, index) {
                      final photo = photos[index];
                      final url =
                          _service.getPublicUrl(photo.storagePath);
                      final isSelected =
                          selectedIds.contains(photo.id);

                      return GestureDetector(
                        onLongPress: () {
                          setState(() {
                            selectionMode = true;
                            selectedIds.add(photo.id);
                          });
                        },
                        onTap: () {
                          if (selectionMode) {
                            setState(() {
                              isSelected
                                  ? selectedIds.remove(photo.id)
                                  : selectedIds.add(photo.id);
                              if (selectedIds.isEmpty) {
                                selectionMode = false;
                              }
                            });
                          } else {
                            _openViewer(photo);
                          }
                        },
                        child: Stack(
                          children: [
                            AnimatedScale(
                              duration: const Duration(milliseconds: 200),
                              scale: isSelected ? 0.9 : 1,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.network(
                                  url,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                ),
                              ),
                            ),

                            // CHECK MARK
                            if (isSelected)
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.green,
                                  ),
                                  padding: const EdgeInsets.all(6),
                                  child: const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
