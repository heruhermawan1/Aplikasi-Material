import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/mk_button.dart';
import '../../core/widgets/mk_text_field.dart';

class RequestMaterialScreen extends StatefulWidget {
  const RequestMaterialScreen({super.key});

  @override
  State<RequestMaterialScreen> createState() => _RequestMaterialScreenState();
}

class _RequestMaterialScreenState extends State<RequestMaterialScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _spekCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  final _deadlineCtrl = TextEditingController();
  final _lokasiCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();

  String _selectedUnit = 'pcs';
  String _selectedPriority = 'Normal';
  bool _isLoading = false;
  bool _submitted = false;

  final _units = ['pcs', 'sak', 'm³', 'kg', 'ton', 'batang', 'lembar', 'roll'];
  final _priorities = ['Normal', 'Mendesak', 'Sangat Mendesak'];

  @override
  void dispose() {
    _namaCtrl.dispose();
    _qtyCtrl.dispose();
    _spekCtrl.dispose();
    _budgetCtrl.dispose();
    _deadlineCtrl.dispose();
    _lokasiCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) setState(() { _isLoading = false; _submitted = true; });
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 3)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (d != null) {
      _deadlineCtrl.text =
          '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Request Material', style: AppTextStyles.h4),
        centerTitle: true,
      ),
      body: _submitted ? _buildSuccess() : _buildForm(),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D6B47), Color(0xFF1DB954)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.inventory_2_outlined,
                    color: Colors.white, size: 32),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Request Material Khusus',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tim kami akan menghubungi kamu dalam 1×24 jam',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          _card('Informasi Material', [
            MKTextField(
              label: 'Nama Material *',
              hint: 'contoh: Semen Portland SNI',
              controller: _namaCtrl,
              prefixIcon: const Icon(Icons.construction_outlined,
                  size: 20, color: AppColors.textHint),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Nama material wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: MKTextField(
                    label: 'Jumlah *',
                    hint: '0',
                    controller: _qtyCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Satuan', style: AppTextStyles.labelMedium),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white,
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedUnit,
                            isExpanded: true,
                            style: AppTextStyles.bodyMedium,
                            items: _units
                                .map((u) => DropdownMenuItem(
                                      value: u,
                                      child: Text(u),
                                    ))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedUnit = v!),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            MKTextField(
              label: 'Spesifikasi Teknis',
              hint: 'Tipe, ukuran, standar SNI, dll',
              controller: _spekCtrl,
              maxLines: 3,
            ),
          ]),

          const SizedBox(height: 16),
          _card('Detail Pengiriman', [
            MKTextField(
              label: 'Lokasi Pengiriman *',
              hint: 'Alamat lengkap proyek',
              controller: _lokasiCtrl,
              prefixIcon: const Icon(Icons.location_on_outlined,
                  size: 20, color: AppColors.textHint),
              maxLines: 2,
              validator: (v) =>
                  v == null || v.isEmpty ? 'Lokasi wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: _pickDate,
              child: AbsorbPointer(
                child: MKTextField(
                  label: 'Deadline Kebutuhan',
                  hint: 'Pilih tanggal',
                  controller: _deadlineCtrl,
                  prefixIcon: const Icon(Icons.calendar_today_outlined,
                      size: 20, color: AppColors.textHint),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Prioritas', style: AppTextStyles.labelMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _priorities.map((p) {
                    final selected = _selectedPriority == p;
                    final color = p == 'Sangat Mendesak'
                        ? AppColors.error
                        : p == 'Mendesak'
                            ? AppColors.warning
                            : AppColors.primary;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedPriority = p),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? color.withValues(alpha: 0.1)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? color : Colors.transparent,
                          ),
                        ),
                        child: Text(
                          p,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected ? color : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ]),

          const SizedBox(height: 16),
          _card('Anggaran & Catatan', [
            MKTextField(
              label: 'Budget Maksimal (Rp)',
              hint: 'contoh: 5000000',
              controller: _budgetCtrl,
              keyboardType: TextInputType.number,
              prefixIcon: const Icon(Icons.payments_outlined,
                  size: 20, color: AppColors.textHint),
            ),
            const SizedBox(height: 14),
            MKTextField(
              label: 'Catatan Tambahan',
              hint: 'Informasi lain yang perlu diketahui tim kami',
              controller: _catatanCtrl,
              maxLines: 3,
            ),
          ]),

          const SizedBox(height: 28),
          MKButton(
            label: 'Kirim Permintaan',
            onPressed: _submit,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildSuccess() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.successSurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_outline_rounded,
                  size: 52, color: AppColors.success),
            ),
            const SizedBox(height: 24),
            Text('Permintaan Terkirim!',
                style: AppTextStyles.h2, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              'Tim kami akan menghubungi kamu dalam 1×24 jam untuk konfirmasi ketersediaan dan harga.',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary, height: 1.6),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.construction_outlined,
                      size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    _namaCtrl.text,
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 36),
            MKButton(
              label: 'Kembali ke Beranda',
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, '/home'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => setState(() {
                _submitted = false;
                _namaCtrl.clear();
                _qtyCtrl.clear();
                _spekCtrl.clear();
                _budgetCtrl.clear();
                _deadlineCtrl.clear();
                _lokasiCtrl.clear();
                _catatanCtrl.clear();
              }),
              child: Text('Buat Request Baru',
                  style: AppTextStyles.labelMedium
                      .copyWith(color: AppColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: AppTextStyles.labelLarge
                  .copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}
