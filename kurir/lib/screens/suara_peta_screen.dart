import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/kurir_theme.dart';
import '../providers/kurir_provider.dart';
import '../widgets/kurir_widgets.dart';

class SuaraPetaScreen extends StatefulWidget {
  const SuaraPetaScreen({super.key});

  @override
  State<SuaraPetaScreen> createState() => _SuaraPetaScreenState();
}

class _SuaraPetaScreenState extends State<SuaraPetaScreen> {
  late double _volume;
  late bool _priorityDnd;
  late String _ringtone;
  late bool _haptic;
  late bool _headsUp;
  late String _mapApp;
  late bool _truckFilter;
  late bool _autoNav;
  late bool _autoDark;

  static const _ringtones = [
    'Sirine Logistik Nyaring (High Pitch - 98 dB)',
    'Klakson Armada Ganda (92 dB)',
    'Nada Peringatan Dispatch Standar (85 dB)',
  ];

  @override
  void initState() {
    super.initState();
    final p = context.read<KurirProvider>();
    _volume = p.volumePercent;
    _priorityDnd = p.priorityRingtoneDnd;
    _ringtone = p.selectedRingtone;
    _haptic = p.strongHapticVibration;
    _headsUp = p.lockscreenHeadsUp;
    _mapApp = p.selectedMapApp;
    _truckFilter = p.heavyTruckRouteFilter;
    _autoNav = p.autoOpenNavigationAfterVerify;
    _autoDark = p.autoDarkMapTheme;
  }

  void _resetDefaults() {
    context.read<KurirProvider>().resetSoundAndMapDefaults();
    setState(() {
      _volume = 100;
      _priorityDnd = true;
      _ringtone = _ringtones.first;
      _haptic = true;
      _headsUp = true;
      _mapApp = 'Google Maps';
      _truckFilter = true;
      _autoNav = true;
      _autoDark = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Preferensi suara & peta dikembalikan ke standar armada'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final driver = context.watch<KurirProvider>().driver;

    return Scaffold(
      backgroundColor: KurirColors.bg,
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Suara & Preferensi Peta',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: KurirColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    'Armada Tunas Harapan • NIK: ${driver.nik}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: KurirColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Reset Standar',
            onPressed: _resetDefaults,
            icon: const Icon(Icons.refresh_rounded, size: 22),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // Mode Operasional Pengemudi Card
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KurirColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: KurirColors.primaryDark,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_shipping_outlined,
                    color: Colors.white,
                    size: 22,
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
                              'Mode Operasional Pengemudi',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: KurirColors.textPrimary,
                              ),
                            ),
                          ),
                          StatusPill(
                            label: 'PROFIL\nAKTIF',
                            bgColor: KurirColors.successSoft,
                            textColor: KurirColors.success,
                            borderColor: KurirColors.successBorder,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            fontSize: 9.5,
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 12,
                            color: KurirColors.textSecondary,
                            height: 1.4,
                          ),
                          children: [
                            const TextSpan(text: 'Konfigurasi disesuaikan untuk '),
                            TextSpan(
                              text: 'Isuzu Elf Flatbed (${driver.plateNumber})',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: KurirColors.textPrimary,
                              ),
                            ),
                            const TextSpan(
                              text:
                                  ' membawa muatan material semen, bata, & baja tulangan.',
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

          // Section 1: Pengaturan Notifikasi & Audio Operasional
          const Row(
            children: [
              Icon(Icons.volume_up_outlined, size: 17, color: KurirColors.primary),
              SizedBox(width: 7),
              Expanded(
                child: Text(
                  'PENGATURAN NOTIFIKASI & AUDIO OPERASIONAL',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.textPrimary,
                  ),
                ),
              ),
              Text(
                'Prioritas Lapangan',
                style: TextStyle(
                  fontSize: 11,
                  color: KurirColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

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
                // Volume Slider
                Row(
                  children: [
                    const Icon(
                      Icons.volume_up_rounded,
                      size: 18,
                      color: KurirColors.primary,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Intensitas Volume Speaker',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                    ),
                    StatusPill(
                      label: '${_volume.round()}%${_volume >= 95 ? ' (Maksimal)' : ''}',
                      bgColor: KurirColors.primarySoft,
                      textColor: KurirColors.primary,
                      fontSize: 11,
                    ),
                  ],
                ),
                Slider(
                  value: _volume,
                  min: 30,
                  max: 100,
                  divisions: 14,
                  activeColor: KurirColors.primary,
                  inactiveColor: KurirColors.border,
                  onChanged: (v) => setState(() => _volume = v),
                ),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Level 30% (Kabin Hening)',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: KurirColors.textSecondary),
                      ),
                    ),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Tembus Kebisingan Mesin & Jalan',
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: KurirColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24, color: KurirColors.border),

                _PrefSwitchRow(
                  icon: Icons.notifications_active_outlined,
                  title: 'Prioritas Nada Dering Tugas Baru',
                  subtitle:
                      'Tetap berbunyi keras meski HP dalam mode "Jangan Ganggu" (DND) saat ada surat jalan darurat dari Dispatcher TB Makmur Sentosa.',
                  value: _priorityDnd,
                  onChanged: (v) => setState(() => _priorityDnd = v),
                ),
                const Divider(height: 24, color: KurirColors.border),

                Row(
                  children: [
                    const Icon(
                      Icons.music_note_outlined,
                      size: 17,
                      color: KurirColors.primary,
                    ),
                    const SizedBox(width: 7),
                    const Expanded(
                      child: Text(
                        'Pilihan Nada Dering Tugas',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                    ),
                    StatusPill(
                      label: 'Rekomendasi Armada',
                      bgColor: KurirColors.successSoft,
                      textColor: KurirColors.success,
                      fontSize: 10,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _ringtone,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    fillColor: Colors.white,
                    prefixIcon: Icon(
                      Icons.notifications_none_rounded,
                      color: KurirColors.danger,
                      size: 19,
                    ),
                  ),
                  items: _ringtones
                      .map(
                        (r) => DropdownMenuItem(
                          value: r,
                          child: Text(
                            r,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _ringtone = v);
                  },
                ),
                const Divider(height: 24, color: KurirColors.border),

                _PrefSwitchRow(
                  icon: Icons.vibration_rounded,
                  title: 'Getar Haptik Kuat Berulang',
                  badgeLabel: '3x Pulsa Panjang',
                  badgeBg: KurirColors.primarySoft,
                  badgeColor: KurirColors.primary,
                  subtitle:
                      'Pola 3 getaran kuat berturut-turut agar tetap terasa jelas di saku celana kerja tebal saat getaran mesin truk aktif.',
                  value: _haptic,
                  onChanged: (v) => setState(() => _haptic = v),
                ),
                const Divider(height: 24, color: KurirColors.border),

                _PrefSwitchRow(
                  icon: Icons.phonelink_lock_rounded,
                  title: 'Notifikasi Heads-Up Layar Terkunci',
                  subtitle:
                      'Layar otomatis menyala seketika memperlihatkan nomor DO, tonase muatan, dan titik bongkar tanpa repot membuka PIN/fingerprint HP.',
                  value: _headsUp,
                  onChanged: (v) => setState(() => _headsUp = v),
                ),
                const Divider(height: 22, color: KurirColors.border),

                Row(
                  children: [
                    const Icon(
                      Icons.graphic_eq_rounded,
                      size: 16,
                      color: KurirColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Cek respon:',
                      style: TextStyle(
                        fontSize: 12,
                        color: KurirColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Memutar uji suara: $_ringtone pada ${_volume.round()}%',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: KurirColors.primary,
                            side: const BorderSide(color: KurirColors.primaryBorder),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow_outlined, size: 17),
                          label: const Text(
                            'Uji Bunyi & Kenyaringan Suara',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Section 2: Preferensi Aplikasi Peta & Rute Armada
          const Row(
            children: [
              Icon(Icons.alt_route_rounded, size: 17, color: KurirColors.primary),
              SizedBox(width: 7),
              Expanded(
                child: Text(
                  'PREFERENSI APLIKASI PETA & RUTE ARMADA',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.textPrimary,
                  ),
                ),
              ),
              Text(
                'Navigasi GPS',
                style: TextStyle(fontSize: 11, color: KurirColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 10),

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
                const Text(
                  'Aplikasi Peta Standar (Rute Langsung)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Peta yang akan terbuka otomatis ketika tombol "Mulai Pengiriman" atau "Buka Rute" ditekan pada lembar kerja supir.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: KurirColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),

                _MapRadioCard(
                  title: 'Google Maps',
                  badge: 'Utama',
                  subtitle:
                      'Direkomendasikan • Rute tercepat, perkiraan kemacetan akurat, & titik koordinat gang proyek presisi.',
                  selected: _mapApp == 'Google Maps',
                  onTap: () => setState(() => _mapApp = 'Google Maps'),
                ),
                const SizedBox(height: 10),
                _MapRadioCard(
                  title: 'Waze Driver',
                  subtitle:
                      'Laporan real-time penutupan jalan kampung, razia tonase, portal jalan, dan pohon tumbang.',
                  selected: _mapApp == 'Waze Driver',
                  onTap: () => setState(() => _mapApp = 'Waze Driver'),
                ),
                const Divider(height: 24, color: KurirColors.border),

                _PrefSwitchRow(
                  icon: Icons.local_shipping_outlined,
                  title: 'Filter Rute Khusus Truk & Muatan Berat',
                  badgeLabel: 'Wajib Muatan > 2 Ton',
                  badgeBg: KurirColors.warningSoft,
                  badgeColor: KurirColors.warning,
                  subtitle:
                      'Secara otomatis memblokir usulan gang sempit (<2.5m), portal batas tinggi perumahan, jembatan kayu lapuk, dan jalur pembatasan jam operasional truk logistik.',
                  value: _truckFilter,
                  onChanged: (v) => setState(() => _truckFilter = v),
                ),
                const Divider(height: 24, color: KurirColors.border),

                _PrefSwitchRow(
                  icon: Icons.near_me_outlined,
                  title: 'Buka Navigasi Otomatis Setelah Verifikasi Muatan',
                  subtitle:
                      'Aplikasi langsung beralih ke peta tanpa sentuh manual begitu mandor toko TB Makmur Sentosa memindai QR surat jalan selesai muat.',
                  value: _autoNav,
                  onChanged: (v) => setState(() => _autoNav = v),
                ),
                const Divider(height: 24, color: KurirColors.border),

                _PrefSwitchRow(
                  icon: Icons.nightlight_outlined,
                  title: 'Mode Tampilan Peta Otomatis (Siang / Malam)',
                  subtitle:
                      'Beralih ke mode gelap (dark theme) otomatis setelah jam 18:00 WIB agar tidak menyilaukan mata pengemudi di kabin gelap.',
                  value: _autoDark,
                  onChanged: (v) => setState(() => _autoDark = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Section 3: Informasi Integrasi Dispatch & GPS
          const Row(
            children: [
              Icon(Icons.sensors_rounded, size: 17, color: KurirColors.primary),
              SizedBox(width: 7),
              Expanded(
                child: Text(
                  'INFORMASI INTEGRASI DISPATCH & GPS',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.textPrimary,
                  ),
                ),
              ),
              Row(
                children: [
                  Icon(Icons.circle, size: 7, color: KurirColors.success),
                  SizedBox(width: 4),
                  Text(
                    'Terhubung',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: KurirColors.success,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KurirColors.border),
            ),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.55,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: const [
                _TelemetryGridCard(
                  label: 'Pangkalan Induk',
                  value: 'TB Makmur Sentosa',
                  sub: 'Depo Utama Bekasi Timur',
                ),
                _TelemetryGridCard(
                  label: 'Refresh Telemetri GPS',
                  value: '1 Detik (Realtime)',
                  sub: 'Satelit GNSS Aktif (14/16)',
                  valueBlue: true,
                  subGreen: true,
                ),
                _TelemetryGridCard(
                  label: 'Akurasi Radius Geofencing',
                  value: 'Maks. 5 Meter',
                  sub: 'Auto-detect tiba di proyek',
                ),
                _TelemetryGridCard(
                  label: 'Protokol Komunikasi',
                  value: 'MQTT Driver v2.4',
                  sub: 'Enkripsi AES-256 Aktif',
                  subGreen: true,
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
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: KurirColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: KurirColors.border),
                    ),
                    child: IconButton(
                      onPressed: _resetDefaults,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          context.read<KurirProvider>().updateSoundAndMapPreferences(
                                volume: _volume,
                                priorityDnd: _priorityDnd,
                                ringtone: _ringtone,
                                haptic: _haptic,
                                headsUp: _headsUp,
                                mapApp: _mapApp,
                                truckFilter: _truckFilter,
                                autoNav: _autoNav,
                                autoDark: _autoDark,
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Preferensi pengemudi disimpan & disinkronkan'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KurirColors.primaryDark,
                        ),
                        icon: const Icon(Icons.check_circle_outline_rounded, size: 19),
                        label: const Text('Simpan Preferensi Pengemudi'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 13,
                    color: KurirColors.success,
                  ),
                  SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'Tersinkronisasi otomatis dengan server dispatch armada Toko Bangunan Tunas Harapan',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10.5, color: KurirColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrefSwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badgeLabel;
  final Color? badgeBg;
  final Color? badgeColor;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PrefSwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.badgeLabel,
    this.badgeBg,
    this.badgeColor,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: KurirColors.primarySoft,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 19, color: KurirColors.primary),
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
                  fontWeight: FontWeight.w800,
                  color: KurirColors.textPrimary,
                ),
              ),
              if (badgeLabel != null) ...[
                const SizedBox(height: 4),
                StatusPill(
                  label: badgeLabel!,
                  bgColor: badgeBg ?? KurirColors.primarySoft,
                  textColor: badgeColor ?? KurirColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  fontSize: 10,
                ),
              ],
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.8,
                  color: KurirColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Switch.adaptive(
          value: value,
          activeTrackColor: KurirColors.primaryDark,
          activeThumbColor: Colors.white,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _MapRadioCard extends StatelessWidget {
  final String title;
  final String? badge;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _MapRadioCard({
    required this.title,
    this.badge,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected ? Colors.white : KurirColors.surfaceAlt,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? KurirColors.primary : KurirColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? KurirColors.primary : Colors.white,
                border: Border.all(
                  color: selected ? KurirColors.primary : KurirColors.textMuted,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Center(
                      child: CircleAvatar(radius: 3.5, backgroundColor: Colors.white),
                    )
                  : null,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 7),
                        StatusPill(
                          label: badge!,
                          bgColor: KurirColors.primary,
                          textColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          fontSize: 10,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.8,
                      color: KurirColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TelemetryGridCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final bool valueBlue;
  final bool subGreen;

  const _TelemetryGridCard({
    required this.label,
    required this.value,
    required this.sub,
    this.valueBlue = false,
    this.subGreen = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: KurirColors.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: KurirColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10.5, color: KurirColors.textSecondary),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: valueBlue ? KurirColors.primary : KurirColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: subGreen ? FontWeight.w700 : FontWeight.w500,
              color: subGreen ? KurirColors.success : KurirColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
