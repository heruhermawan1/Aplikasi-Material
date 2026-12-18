import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/kurir_theme.dart';
import '../providers/kurir_provider.dart';
import '../widgets/kurir_widgets.dart';

class PengaturanAkunScreen extends StatefulWidget {
  const PengaturanAkunScreen({super.key});

  @override
  State<PengaturanAkunScreen> createState() => _PengaturanAkunScreenState();
}

class _PengaturanAkunScreenState extends State<PengaturanAkunScreen> {
  final _currentPwdCtrl = TextEditingController();
  final _newPwdCtrl = TextEditingController();
  final _confirmPwdCtrl = TextEditingController();

  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;

  @override
  void dispose() {
    _currentPwdCtrl.dispose();
    _newPwdCtrl.dispose();
    _confirmPwdCtrl.dispose();
    super.dispose();
  }

  int _passwordStrength(String pwd) {
    if (pwd.isEmpty) return 4; // Visual default like screenshot when blank/demo
    int score = 0;
    if (pwd.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(pwd)) score++;
    if (RegExp(r'[a-z]').hasMatch(pwd)) score++;
    if (RegExp(r'[0-9]').hasMatch(pwd)) score++;
    return score.clamp(1, 4);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KurirProvider>();
    final driver = provider.driver;
    final newPwd = _newPwdCtrl.text;
    final strength = _passwordStrength(newPwd);
    final hasMin8 = newPwd.isEmpty || newPwd.length >= 8;
    final hasMix = newPwd.isEmpty ||
        (RegExp(r'[A-Z]').hasMatch(newPwd) &&
            RegExp(r'[a-z]').hasMatch(newPwd) &&
            RegExp(r'[0-9]').hasMatch(newPwd));

    return Scaffold(
      backgroundColor: KurirColors.bg,
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pengaturan Akun & Keamanan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 11.5,
                  color: KurirColors.textSecondary,
                ),
                children: [
                  const TextSpan(text: 'Armada Tunas Harapan • '),
                  TextSpan(
                    text: 'NIK: ${driver.nik}',
                    style: const TextStyle(
                      color: KurirColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Keamanan akun kurir dipantau oleh Admin Dispatch'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.help_outline_rounded, size: 22),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // Profile Summary Card
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KurirColors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const DriverAvatar(size: 52, showOnlineDot: true),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                driver.name,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  color: KurirColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 5),
                              const Icon(
                                Icons.verified_rounded,
                                size: 17,
                                color: KurirColors.primary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(
                                Icons.local_shipping_outlined,
                                size: 14,
                                color: KurirColors.textSecondary,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  'Driver Armada Tetap (Isuzu Elf ${driver.plateNumber})',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: KurirColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Row(
                            children: [
                              Icon(
                                Icons.storefront_outlined,
                                size: 14,
                                color: KurirColors.textMuted,
                              ),
                              SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  'Tunas Harapan - Pangkalan Bekasi Timur',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: KurirColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 22, color: KurirColors.border),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: StatusPill(
                        label: 'Status: Akun Terverifikasi & Aktif',
                        icon: Icons.check_circle_outline_rounded,
                        bgColor: KurirColors.successSoft,
                        textColor: KurirColors.success,
                        borderColor: KurirColors.successBorder,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'NIK: ${driver.nik}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: KurirColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // UBAH KATA SANDI OPERASIONAL
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KurirColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.lock_reset_rounded,
                      size: 18,
                      color: KurirColors.primary,
                    ),
                    SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        'UBAH KATA SANDI OPERASIONAL',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Gunakan kombinasi kata sandi baru untuk menjaga akses order & inventaris material.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: KurirColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),

                TextField(
                  controller: _currentPwdCtrl,
                  obscureText: _hideCurrent,
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    labelText: 'Kata Sandi Saat Ini',
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _hideCurrent = !_hideCurrent),
                      icon: Icon(
                        _hideCurrent
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: () => showContactActionSheet(
                      context,
                      name: driver.dispatcherName,
                      role: 'Admin Dispatch & Reset Sandi',
                      phone: driver.dispatcherPhone,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.help_outline_rounded,
                          size: 14,
                          color: KurirColors.primary,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Lupa Sandi? Hubungi Dispatch',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: KurirColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: _newPwdCtrl,
                  obscureText: _hideNew,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    labelText: 'Kata Sandi Baru',
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _hideNew = !_hideNew),
                      icon: Icon(
                        _hideNew
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Password strength card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: KurirColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: KurirColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Flexible(
                            child: Text(
                              'Kekuatan Sandi:',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_user_rounded,
                                size: 15,
                                color: strength >= 3
                                    ? KurirColors.success
                                    : KurirColors.warning,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                strength >= 4
                                    ? 'Sangat Kuat'
                                    : strength == 3
                                        ? 'Kuat'
                                        : 'Cukup',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: strength >= 3
                                      ? KurirColors.success
                                      : KurirColors.warning,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: List.generate(4, (i) {
                          final active = i < strength;
                          return Expanded(
                            child: Container(
                              height: 4,
                              margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                              decoration: BoxDecoration(
                                color: active
                                    ? (strength >= 3
                                        ? KurirColors.success
                                        : KurirColors.warning)
                                    : KurirColors.border,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 10),
                      _RequirementRow(
                        met: hasMin8,
                        text: 'Minimal 8 karakter',
                      ),
                      const SizedBox(height: 4),
                      _RequirementRow(
                        met: hasMix,
                        text: 'Kombinasi huruf besar, kecil & angka',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                TextField(
                  controller: _confirmPwdCtrl,
                  obscureText: _hideConfirm,
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    labelText: 'Konfirmasi Kata Sandi Baru',
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _hideConfirm = !_hideConfirm),
                      icon: Icon(
                        _hideConfirm
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // AUTENTIKASI & KEAMANAN LAPANGAN
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KurirColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 18,
                      color: KurirColors.primary,
                    ),
                    SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        'AUTENTIKASI & KEAMANAN LAPANGAN',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Konfigurasi proteksi gawai saat membawa muatan semen, baja, dan material berat.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: KurirColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),

                _SecuritySwitchRow(
                  icon: Icons.fingerprint_rounded,
                  title: 'Kunci Aplikasi dengan Biometrik',
                  subtitle: 'Buka cepat aplikasi pengiriman via Sidik Jari / Face Unlock',
                  value: provider.biometricLock,
                  onChanged: (v) =>
                      provider.updateSecurityPreferences(biometric: v),
                ),
                const Divider(height: 18, color: KurirColors.border),
                _SecuritySwitchRow(
                  icon: Icons.sms_outlined,
                  title: 'Verifikasi 2 Langkah (SMS/WA Dispatch)',
                  subtitle:
                      'Proteksi login di perangkat lain saat pergantian gawai operasional',
                  value: provider.twoFactorDispatch,
                  onChanged: (v) =>
                      provider.updateSecurityPreferences(twoFactor: v),
                ),
                const Divider(height: 18, color: KurirColors.border),
                _SecuritySwitchRow(
                  icon: Icons.speed_rounded,
                  title: 'Auto-Lock Saat Kendaraan Bergerak',
                  subtitle:
                      'Mengunci layar sensitif saat mode navigasi pengiriman aktif',
                  value: provider.autoLockWhileMoving,
                  onChanged: (v) =>
                      provider.updateSecurityPreferences(autoLock: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // SESI PERANGKAT & AKSES AKUN
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KurirColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.devices_rounded,
                      size: 18,
                      color: KurirColors.textSecondary,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'SESI PERANGKAT & AKSES AKUN',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: KurirColors.textPrimary,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: KurirColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: KurirColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: KurirColors.primarySoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.smartphone_rounded,
                          color: KurirColors.primary,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Samsung Galaxy A54',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: KurirColors.textPrimary,
                                    ),
                                  ),
                                ),
                                StatusPill(
                                  label: 'Perangkat Aktif Ini',
                                  bgColor: KurirColors.successSoft,
                                  textColor: KurirColors.success,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  fontSize: 10,
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'Pangkalan Bekasi Timur • Login sejak Hari Ini, 07:30 WIB',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      provider.signOutOtherDevices();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Semua sesi perangkat lain berhasil dikeluarkan'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.logout_rounded,
                      size: 16,
                      color: KurirColors.danger,
                    ),
                    label: Text(
                      provider.otherDevicesSignedOut
                          ? 'Perangkat Lain Sudah Keluar'
                          : 'Keluar dari Semua Perangkat Lain',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: KurirColors.danger,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: KurirColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (_newPwdCtrl.text.isNotEmpty &&
                        _newPwdCtrl.text != _confirmPwdCtrl.text) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Konfirmasi kata sandi baru tidak cocok'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Pengaturan akun & kata sandi berhasil disimpan'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0064CC),
                  ),
                  icon: const Icon(Icons.save_outlined, size: 19),
                  label: const Text('Simpan Perubahan Kata Sandi'),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Dilindungi Enkripsi Keamanan Sistem Logistik',
                style: TextStyle(fontSize: 11, color: KurirColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  final bool met;
  final String text;

  const _RequirementRow({required this.met, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          met ? Icons.check_circle_outline_rounded : Icons.radio_button_unchecked,
          size: 15,
          color: met ? KurirColors.success : KurirColors.textMuted,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: met ? KurirColors.success : KurirColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _SecuritySwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SecuritySwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: KurirColors.surfaceAlt,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: KurirColors.border),
          ),
          child: Icon(icon, size: 20, color: KurirColors.textSecondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: KurirColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: KurirColors.textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Switch(
          value: value,
          activeThumbColor: Colors.white,
          activeTrackColor: KurirColors.primaryDark,
          thumbIcon: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const Icon(Icons.check_rounded, color: KurirColors.primaryDark);
            }
            return null;
          }),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
