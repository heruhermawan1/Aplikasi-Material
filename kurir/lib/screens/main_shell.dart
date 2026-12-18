import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/kurir_theme.dart';
import '../providers/kurir_provider.dart';
import 'beranda_screen.dart';
import 'navigasi_pengantaran_screen.dart';
import 'pesanan_screen.dart';
import 'profil_screen.dart';
import 'riwayat_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KurirProvider>();
    final activeIndex = provider.shellIndex;
    final navTask = provider.activeNavigationTask;

    return Scaffold(
      body: IndexedStack(
        index: activeIndex,
        children: [
          const BerandaScreen(),
          const PesananScreen(),
          NavigasiPengantaranScreen(task: navTask, isEmbeddedTab: true),
          const RiwayatScreen(),
          const ProfilScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: KurirColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavTabItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Beranda',
                  selected: activeIndex == 0,
                  onTap: () => provider.setShellIndex(0),
                ),
                _NavTabItem(
                  icon: Icons.inventory_2_outlined,
                  activeIcon: Icons.inventory_2_rounded,
                  label: 'Pesanan',
                  selected: activeIndex == 1,
                  onTap: () => provider.setShellIndex(1),
                ),
                _NavTabItem(
                  icon: Icons.local_shipping_outlined,
                  activeIcon: Icons.local_shipping_rounded,
                  label: 'Pengiriman',
                  selected: activeIndex == 2,
                  onTap: () => provider.setShellIndex(2),
                ),
                _NavTabItem(
                  icon: Icons.history_rounded,
                  activeIcon: Icons.history_rounded,
                  label: 'Riwayat',
                  selected: activeIndex == 3,
                  onTap: () => provider.setShellIndex(3),
                ),
                _NavTabItem(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Profil',
                  selected: activeIndex == 4,
                  onTap: () => provider.setShellIndex(4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: selected ? KurirColors.primarySoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  selected ? activeIcon : icon,
                  size: 22,
                  color: selected ? KurirColors.primary : KurirColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  color: selected ? KurirColors.primary : KurirColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
