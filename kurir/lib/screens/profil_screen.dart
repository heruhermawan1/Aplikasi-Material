import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/kurir_theme.dart';
import '../providers/kurir_provider.dart';
import '../widgets/kurir_widgets.dart';
import 'lapor_masalah_screen.dart';
import 'pengaturan_akun_screen.dart';
import 'sop_keselamatan_screen.dart';
import 'suara_peta_screen.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KurirProvider>();
    final driver = provider.driver;

    return Scaffold(
      backgroundColor: KurirColors.bg,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => provider.setShellIndex(0),
          icon: const Icon(Icons.menu_rounded),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Profil Pengemudi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              'Pangkalan Armada Tunas Harapan • ID: ${driver.kurirId}',
              style: const TextStyle(
                fontSize: 11,
                color: KurirColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PengaturanAkunScreen()),
              );
            },
            icon: const Icon(Icons.settings_outlined, size: 22),
          ),
          Stack(
            children: [
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tidak ada notifikasi sistem baru'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.notifications_none_rounded, size: 23),
              ),
              Positioned(
                right: 11,
                top: 11,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: KurirColors.danger,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          // Driver Profile & Performance Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: KurirColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const DriverAvatar(size: 62, showCheckBadge: true),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              StatusPill(
                                label: 'Aktif Bertugas',
                                bgColor: KurirColors.successSoft,
                                textColor: KurirColors.success,
                                showDot: true,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                fontSize: 10.5,
                              ),
                              StatusPill(
                                label: 'NIK: ${driver.nik}',
                                bgColor: KurirColors.surfaceAlt,
                                textColor: KurirColors.textSecondary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                fontSize: 10.5,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            driver.name,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: KurirColors.textPrimary,
                            ),
                          ),
                          Text(
                            driver.role,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: KurirColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 13.5,
                                color: KurirColors.success,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                driver.phone,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: KurirColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'PERFORMA BULAN BERJALAN',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textSecondary,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Oktober 2024',
                      style: TextStyle(
                        fontSize: 11,
                        color: KurirColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),

                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: KurirColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: KurirColors.border),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              const Text(
                                'Pengantaran',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: KurirColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${driver.totalDoMonth} DO',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: KurirColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 5),
                              StatusPill(
                                label: '100% Selesai',
                                bgColor: KurirColors.successSoft,
                                textColor: KurirColors.success,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                fontSize: 10,
                              ),
                            ],
                          ),
                        ),
                        const VerticalDivider(color: KurirColors.border),
                        Expanded(
                          child: Column(
                            children: [
                              const Text(
                                'SLA Tepat Waktu',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: KurirColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${driver.slaPercent}%',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: KurirColors.primary,
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Target ≥ 95%',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: KurirColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const VerticalDivider(color: KurirColors.border),
                        Expanded(
                          child: Column(
                            children: [
                              const Text(
                                'Rating Layanan',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: KurirColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${driver.rating}',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: KurirColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 17,
                                    color: Color(0xFFF59E0B),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${driver.reviewCount} Ulasan',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: KurirColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // ALOKASI ARMADA & PANGKALAN
          const _SectionHeader(title: 'ALOKASI ARMADA & PANGKALAN'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KurirColors.border),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: KurirColors.primarySoft,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.local_shipping_outlined,
                          color: KurirColors.primary,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Armada Aktif',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: KurirColors.textSecondary,
                                    ),
                                  ),
                                ),
                                PlatNumberBadge(plate: driver.plateNumber),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              driver.vehicle,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: KurirColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                const Icon(
                                  Icons.hourglass_bottom_rounded,
                                  size: 13,
                                  color: KurirColors.textMuted,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Kapasitas Muat Maksimal: ${driver.maxCapacity}',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: KurirColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 7),
                            StatusPill(
                              label: driver.kirStatus,
                              icon: Icons.verified_rounded,
                              bgColor: KurirColors.successSoft,
                              textColor: KurirColors.success,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              fontSize: 10.5,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: KurirColors.border),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: KurirColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: KurirColors.border),
                        ),
                        child: const Icon(
                          Icons.storefront_outlined,
                          color: KurirColors.textSecondary,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pangkalan Operasional',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              driver.storeName,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: KurirColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              driver.branchAddress,
                              style: const TextStyle(
                                fontSize: 12,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 13,
                                  color: KurirColors.textMuted,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    'Jadwal Kerja: ${driver.workSchedule}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: KurirColors.textPrimary,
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
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // PENGATURAN OPERASIONAL LAPANGAN
          const _SectionHeader(title: 'PENGATURAN OPERASIONAL LAPANGAN'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KurirColors.border),
            ),
            child: Column(
              children: [
                _ProfileMenuTile(
                  icon: Icons.explore_outlined,
                  iconBg: KurirColors.primarySoft,
                  iconColor: KurirColors.primary,
                  title: 'Navigasi Peta',
                  subtitle: 'Buka otomatis saat berangkat',
                  trailing: StatusPill(
                    label: provider.selectedMapApp,
                    bgColor: KurirColors.primarySoft,
                    textColor: KurirColors.primary,
                    fontSize: 11,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SuaraPetaScreen()),
                    );
                  },
                ),
                const Divider(height: 1, indent: 64, color: KurirColors.border),
                _ProfileMenuTile(
                  icon: Icons.notifications_active_outlined,
                  iconBg: KurirColors.surfaceAlt,
                  iconColor: KurirColors.textSecondary,
                  title: 'Notifikasi Tugas Baru',
                  subtitle: 'Dering Keras + Getar Kuat',
                  trailing: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: KurirColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SuaraPetaScreen()),
                    );
                  },
                ),
                const Divider(height: 1, indent: 64, color: KurirColors.border),
                _ProfileMenuTile(
                  icon: Icons.add_a_photo_outlined,
                  iconBg: KurirColors.surfaceAlt,
                  iconColor: KurirColors.textSecondary,
                  title: 'Watermark Foto Bukti Antar (POD)',
                  subtitle: 'Waktu, Tanggal & Koordinat GPS',
                  trailing: StatusPill(
                    label: 'GPS Geotag Aktif',
                    bgColor: KurirColors.successSoft,
                    textColor: KurirColors.success,
                    fontSize: 10.5,
                  ),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Watermark GPS Geotag aktif secara otomatis pada setiap foto POD'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 64, color: KurirColors.border),
                _ProfileMenuTile(
                  icon: Icons.fingerprint_rounded,
                  iconBg: KurirColors.surfaceAlt,
                  iconColor: KurirColors.textSecondary,
                  title: 'Keamanan Akun',
                  subtitle: 'Ganti PIN & Verifikasi',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PengaturanAkunScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // BANTUAN & STANDAR OPERASIONAL
          const _SectionHeader(title: 'BANTUAN & STANDAR OPERASIONAL'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KurirColors.border),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: KurirColors.primarySoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.headset_mic_outlined,
                          color: KurirColors.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Koordinator Logistik / Dispatch',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: KurirColors.primary,
                              ),
                            ),
                            Text(
                              driver.dispatcherName,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: KurirColors.textPrimary,
                              ),
                            ),
                            const Text(
                              'Siaga koordinasi muatan & rute',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.outlined(
                        onPressed: () => showContactActionSheet(
                          context,
                          name: driver.dispatcherName,
                          role: 'Koordinator Logistik',
                          phone: driver.dispatcherPhone,
                        ),
                        icon: const Icon(
                          Icons.call_outlined,
                          size: 18,
                          color: KurirColors.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton.filled(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Membuka chat WhatsApp ${driver.dispatcherName}...',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: KurirColors.success,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, indent: 64, color: KurirColors.border),
                _ProfileMenuTile(
                  icon: Icons.menu_book_outlined,
                  iconBg: KurirColors.surfaceAlt,
                  iconColor: KurirColors.textSecondary,
                  title: 'SOP Pengikatan & Muatan Berat',
                  subtitle: 'Besi beton, semen sak, pasir curah & hebel',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SopKeselamatanScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 64, color: KurirColors.border),
                _ProfileMenuTile(
                  icon: Icons.warning_amber_rounded,
                  iconBg: KurirColors.surfaceAlt,
                  iconColor: KurirColors.textSecondary,
                  title: 'Laporkan Kendala Teknis Lapangan',
                  subtitle: 'Kendaraan mogok, ban kempes, jalan tertutup',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LaporMasalahScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Logout Outlined Pill Button
          OutlinedButton.icon(
            onPressed: () => provider.logout(),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: KurirColors.danger,
              side: const BorderSide(color: KurirColors.dangerBorder),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.logout_rounded, size: 19),
            label: const Text(
              'Keluar Akun Driver',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
          ),
          const SizedBox(height: 16),

          Center(
            child: Column(
              children: [
                const Text(
                  'MyDriver Logistics System v3.8.4',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: KurirColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${driver.storeName} • Divisi Operasional Transportasi',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: KurirColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w800,
        color: KurirColors.textSecondary,
        letterSpacing: 0.4,
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _ProfileMenuTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 20, color: iconColor),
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
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: KurirColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: KurirColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
