import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'pick_image_web.dart'
    if (dart.library.io) 'pick_image_mobile.dart'
    as impl;

// ── Entri publik ────────────────────────────────────────────────────────────

/// Pilih gambar dan kembalikan bytes.
/// Di web  → file input browser (package:web, tanpa plugin).
/// Di mobile → image_picker (galeri atau kamera).
Future<Uint8List?> pickImageBytes(
  BuildContext context, {
  bool gallery = true,
}) async {
  return impl.pickImageBytes(context, gallery: gallery);
}

/// Sheet sumber foto (web: langsung file dialog, mobile: galeri/kamera).
Future<Uint8List?> showPickImageSheet(BuildContext context) async {
  if (kIsWeb) {
    // Di web tidak perlu sheet — langsung buka file picker native browser
    return impl.pickImageBytes(context, gallery: true);
  }

  Uint8List? result;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Pilih Sumber Foto',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFF3F4F6),
              child: Icon(
                Icons.photo_library_rounded,
                color: Color(0xFF2563EB),
              ),
            ),
            title: const Text('Galeri Foto'),
            subtitle: const Text('Pilih dari galeri perangkat'),
            onTap: () async {
              Navigator.pop(ctx);
              result = await impl.pickImageBytes(context, gallery: true);
            },
          ),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFF3F4F6),
              child: Icon(Icons.camera_alt_rounded, color: Color(0xFFE85D04)),
            ),
            title: const Text('Kamera'),
            subtitle: const Text('Ambil foto langsung'),
            onTap: () async {
              Navigator.pop(ctx);
              result = await impl.pickImageBytes(context, gallery: false);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  return result;
}
