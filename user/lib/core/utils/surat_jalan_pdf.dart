import 'package:flutter/material.dart';
import '../../features/order/surat_jalan_preview_screen.dart';

/// Helper untuk membuka preview Surat Jalan & BAST
class SuratJalanPdf {
  static Future<void> previewAndPrint({
    required BuildContext context,
    required String nomorSJ,
    required String nomorBAST,
    required String tanggal,
    required String namaPenerima,
    required String alamatPenerima,
    required String teleponPenerima,
    required String namaSopir,
    required String kendaraan,
    required List<Map<String, String>> materials,
    required double totalHarga,
  }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SuratJalanPreviewScreen(
          nomorSJ: nomorSJ,
          nomorBAST: nomorBAST,
          tanggal: tanggal,
          namaPenerima: namaPenerima,
          alamatPenerima: alamatPenerima,
          teleponPenerima: teleponPenerima,
          namaSopir: namaSopir,
          kendaraan: kendaraan,
          materials: materials,
          totalHarga: totalHarga,
        ),
      ),
    );
  }
}
