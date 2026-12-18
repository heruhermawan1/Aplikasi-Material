// ignore_for_file: avoid_web_libraries_in_flutter
// ignore_for_file: deprecated_member_use
//
// dart:html masih cara paling reliable untuk file picker di Flutter Web.
import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

import 'package:flutter/material.dart';

Future<Uint8List?> pickImageBytes(
  BuildContext context, {
  bool gallery = true,
}) async {
  final completer = Completer<Uint8List?>();

  final upload = html.FileUploadInputElement()
    ..accept = 'image/*'
    ..style.display = 'none';

  html.document.body!.children.add(upload);

  // ── Listener utama: user memilih file ──────────────────────────────────
  upload.onChange.listen((event) {
    if (completer.isCompleted) return;

    final files = upload.files;
    if (files == null || files.isEmpty) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }

    final file = files.first;
    final reader = html.FileReader();

    reader.onLoadEnd.listen((_) {
      if (completer.isCompleted) return;
      final result = reader.result;
      if (result is Uint8List) {
        completer.complete(result);
      } else {
        // Fallback: coba konversi dari dynamic
        try {
          final list = result as List<int>;
          completer.complete(Uint8List.fromList(list));
        } catch (_) {
          completer.complete(null);
        }
      }
    });

    reader.onError.listen((_) {
      if (!completer.isCompleted) completer.complete(null);
    });

    reader.readAsArrayBuffer(file);
  });

  // Klik untuk membuka dialog file browser
  upload.click();

  // ── Listener cancel: pasang SETELAH delay 1 detik ──────────────────────
  // (Hindari focus event spurious yang terpicu saat dialog baru dibuka)
  Future<void>.delayed(const Duration(seconds: 1), () {
    html.window.addEventListener('focus', (html.Event _) {
      // Delay tambahan agar onChange punya waktu fire lebih dulu
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (!completer.isCompleted) completer.complete(null);
      });
    });
  });

  // Tunggu hasil dengan timeout 5 menit
  final bytes = await completer.future.timeout(
    const Duration(minutes: 5),
    onTimeout: () => null,
  );

  // Bersihkan elemen dari DOM
  try {
    upload.remove();
  } catch (_) {}

  return bytes;
}
