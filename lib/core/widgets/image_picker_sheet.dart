import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/app_colors.dart';

enum ImagePickAction { gallery, camera, remove }

/// Shows a product-grade bottom sheet allowing the user to pick an image from
/// Gallery, take one with Camera, or remove their custom photo.
Future<Uint8List?> showAppImagePickerSheet(
  BuildContext context, {
  String title = 'Profile Photo',
  bool canRemove = false,
  VoidCallback? onRemove,
  int maxSize = 256,
  int imageQuality = 55,
}) async {
  final action = await showModalBottomSheet<ImagePickAction>(
    context: context,
    backgroundColor: const Color(0xFF18181A),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Merriweather Sans',
                ),
              ),
              const SizedBox(height: 14),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF232326),
                  child: Icon(Icons.photo_library_outlined,
                      color: AppColors.primaryBlue, size: 20),
                ),
                title: const Text(
                  'Choose from Gallery',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
                onTap: () => Navigator.pop(sheetContext, ImagePickAction.gallery),
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF232326),
                  child: Icon(Icons.camera_alt_outlined,
                      color: AppColors.primaryBlue, size: 20),
                ),
                title: const Text(
                  'Take a Photo',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
                onTap: () => Navigator.pop(sheetContext, ImagePickAction.camera),
              ),
              if (canRemove && onRemove != null)
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF2A1919),
                    child: Icon(Icons.delete_outline,
                        color: Color(0xFFFF4D4D), size: 20),
                  ),
                  title: const Text(
                    'Remove Current Photo',
                    style: TextStyle(color: Color(0xFFFF4D4D), fontSize: 13),
                  ),
                  onTap: () => Navigator.pop(sheetContext, ImagePickAction.remove),
                ),
            ],
          ),
        ),
      );
    },
  );

  if (action == null) return null;
  if (action == ImagePickAction.remove) {
    onRemove?.call();
    return null;
  }

  final picker = ImagePicker();
  final picked = await picker.pickImage(
    source: action == ImagePickAction.camera
        ? ImageSource.camera
        : ImageSource.gallery,
    maxWidth: maxSize.toDouble(),
    maxHeight: maxSize.toDouble(),
    imageQuality: imageQuality,
  );
  if (picked == null) return null;
  return picked.readAsBytes();
}
