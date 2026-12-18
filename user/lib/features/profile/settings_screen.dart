import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDarkMode;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pengaturan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _sectionLabel('TAMPILAN', isDark),
          _card(isDark, [
            _switchTile(
              context: context,
              isDark: isDark,
              icon: Icons.dark_mode_outlined,
              iconColor: const Color(0xFF6366F1),
              iconBg: const Color(0xFFEEF2FF),
              title: 'Mode Gelap',
              subtitle: provider.isDarkMode
                  ? 'Tampilan gelap aktif'
                  : 'Aktifkan tampilan gelap',
              value: provider.isDarkMode,
              onChanged: (_) => provider.toggleDarkMode(),
            ),
          ]),

          const SizedBox(height: 16),
          _sectionLabel('NOTIFIKASI', isDark),
          _card(isDark, [
            _switchTile(
              context: context,
              isDark: isDark,
              icon: Icons.notifications_outlined,
              iconColor: const Color(0xFFFF6B35),
              iconBg: const Color(0xFFFFF0EB),
              title: 'Notifikasi Push',
              subtitle: 'Terima update pesanan & promo',
              value: true,
              onChanged: (_) {},
            ),
            Divider(
              height: 1,
              indent: 56,
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
            _switchTile(
              context: context,
              isDark: isDark,
              icon: Icons.local_offer_outlined,
              iconColor: const Color(0xFF0D6B47),
              iconBg: const Color(0xFFE6F4EC),
              title: 'Notifikasi Promo',
              subtitle: 'Flash sale & penawaran spesial',
              value: true,
              onChanged: (_) {},
            ),
          ]),

          const SizedBox(height: 16),
          _sectionLabel('KEAMANAN', isDark),
          _card(isDark, [
            _arrowTile(
              context: context,
              isDark: isDark,
              icon: Icons.lock_outline_rounded,
              iconColor: const Color(0xFF2563EB),
              iconBg: const Color(0xFFEFF6FF),
              title: 'Ganti Password',
              subtitle: 'Perbarui password akun kamu',
              onTap: () => Navigator.pushNamed(context, '/forgot-password'),
            ),
            Divider(
              height: 1,
              indent: 56,
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
            _arrowTile(
              context: context,
              isDark: isDark,
              icon: Icons.fingerprint_rounded,
              iconColor: const Color(0xFF10B981),
              iconBg: const Color(0xFFECFDF5),
              title: 'Biometrik',
              subtitle: 'Login dengan sidik jari',
              onTap: () {},
            ),
          ]),

          const SizedBox(height: 16),
          _sectionLabel('TENTANG', isDark),
          _card(isDark, [
            _arrowTile(
              context: context,
              isDark: isDark,
              icon: Icons.info_outline_rounded,
              iconColor: const Color(0xFF64748B),
              iconBg: const Color(0xFFF1F5F9),
              title: 'Versi Aplikasi',
              subtitle: 'v1.0.0',
              onTap: () {},
            ),
            Divider(
              height: 1,
              indent: 56,
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
            _arrowTile(
              context: context,
              isDark: isDark,
              icon: Icons.description_outlined,
              iconColor: const Color(0xFF64748B),
              iconBg: const Color(0xFFF1F5F9),
              title: 'Syarat & Ketentuan',
              onTap: () {},
            ),
            Divider(
              height: 1,
              indent: 56,
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
            _arrowTile(
              context: context,
              isDark: isDark,
              icon: Icons.privacy_tip_outlined,
              iconColor: const Color(0xFF64748B),
              iconBg: const Color(0xFFF1F5F9),
              title: 'Kebijakan Privasi',
              onTap: () {},
            ),
          ]),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Widget _sectionLabel(String label, bool isDark) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 4),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: isDark ? AppColors.darkTextSecondary : const Color(0xFF94A3B8),
        letterSpacing: 0.8,
      ),
    ),
  );

  Widget _card(bool isDark, List<Widget> children) => Container(
    decoration: BoxDecoration(
      color: isDark ? AppColors.darkCard : Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: isDark ? AppColors.darkBorder : AppColors.border,
      ),
      boxShadow: isDark
          ? []
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
    ),
    child: Column(children: children),
  );

  Widget _switchTile({
    required BuildContext context,
    required bool isDark,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1E293B),
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : const Color(0xFF94A3B8),
              ),
            )
          : null,
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppColors.primary,
        activeTrackColor: AppColors.primarySurface,
      ),
    );
  }

  Widget _arrowTile({
    required BuildContext context,
    required bool isDark,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1E293B),
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : const Color(0xFF94A3B8),
              ),
            )
          : null,
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: isDark ? AppColors.darkTextSecondary : const Color(0xFFCBD5E1),
      ),
    );
  }
}
