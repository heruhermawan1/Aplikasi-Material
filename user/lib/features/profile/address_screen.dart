import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/mk_button.dart';
import '../../core/widgets/mk_text_field.dart';
import '../../providers/app_provider.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final List<_AddressItem> _addresses = [];

  @override
  void initState() {
    super.initState();
    final provider = context.read<AppProvider>();
    _addresses.add(
      _AddressItem(
        name: provider.userName.isNotEmpty ? provider.userName : 'Heru Santoso',
        phone: provider.userPhone.isNotEmpty ? provider.userPhone : '0812-3456-789',
        address: provider.userAddress.isNotEmpty ? provider.userAddress : 'Jl. Merdeka No. 45',
        city: 'Malang, Jawa Timur 65141',
        isDefault: true,
      ),
    );
  }

  void _showAddForm({_AddressItem? existing}) {
    final nameCtrl =
        TextEditingController(text: existing?.name ?? '');
    final phoneCtrl =
        TextEditingController(text: existing?.phone ?? '');
    final addressCtrl =
        TextEditingController(text: existing?.address ?? '');
    final cityCtrl =
        TextEditingController(text: existing?.city ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                      existing == null ? 'Tambah Alamat' : 'Edit Alamat',
                      style: AppTextStyles.h4),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              MKTextField(
                  label: 'Nama Penerima',
                  hint: 'Nama lengkap',
                  controller: nameCtrl),
              const SizedBox(height: 12),
              MKTextField(
                  label: 'Nomor HP',
                  hint: '08xx-xxxx-xxxx',
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              MKTextField(
                  label: 'Alamat Lengkap',
                  hint: 'Jl. nama, No., RT/RW',
                  controller: addressCtrl,
                  maxLines: 2),
              const SizedBox(height: 12),
              MKTextField(
                  label: 'Kota & Kode Pos',
                  hint: 'Kota, Provinsi 12345',
                  controller: cityCtrl),
              const SizedBox(height: 20),
              MKButton(
                label: existing == null ? 'Simpan Alamat' : 'Perbarui',
                onPressed: () {
                  if (nameCtrl.text.isEmpty || addressCtrl.text.isEmpty) {
                    return;
                  }
                  final fullAddress = cityCtrl.text.isNotEmpty
                      ? '${addressCtrl.text.trim()}, ${cityCtrl.text.trim()}'
                      : addressCtrl.text.trim();

                  setState(() {
                    if (existing == null) {
                      _addresses.add(_AddressItem(
                        name: nameCtrl.text,
                        phone: phoneCtrl.text,
                        address: addressCtrl.text,
                        city: cityCtrl.text,
                        isDefault: _addresses.isEmpty,
                      ));
                    } else {
                      final i = _addresses.indexOf(existing);
                      _addresses[i] = _AddressItem(
                        name: nameCtrl.text,
                        phone: phoneCtrl.text,
                        address: addressCtrl.text,
                        city: cityCtrl.text,
                        isDefault: existing.isDefault,
                      );
                    }
                  });

                  context.read<AppProvider>().updateProfile(
                        name: nameCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        address: fullAddress,
                      );

                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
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
        title: Text('Alamat Saya', style: AppTextStyles.h4),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddForm(),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_location_alt_rounded,
            color: Colors.white),
        label: const Text('Tambah Alamat',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        elevation: 2,
      ),
      body: _addresses.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_off_outlined,
                      size: 56, color: AppColors.border),
                  const SizedBox(height: 16),
                  Text('Belum ada alamat tersimpan',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              itemCount: _addresses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final addr = _addresses[i];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: addr.isDefault
                        ? Border.all(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            width: 1.5)
                        : null,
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
                      Row(
                        children: [
                          Text(addr.name, style: AppTextStyles.labelLarge),
                          const SizedBox(width: 8),
                          if (addr.isDefault)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primarySurface,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Utama',
                                style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => _showAddForm(existing: addr),
                            child: const Icon(Icons.edit_outlined,
                                size: 18, color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () =>
                                setState(() => _addresses.removeAt(i)),
                            child: const Icon(Icons.delete_outline_rounded,
                                size: 18, color: AppColors.error),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(addr.phone, style: AppTextStyles.bodySmall),
                      const SizedBox(height: 4),
                      Text('${addr.address}, ${addr.city}',
                          style: AppTextStyles.bodySmall),
                      if (!addr.isDefault) ...[
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () => setState(() {
                            for (var a in _addresses) {
                              a.isDefault = false;
                            }
                            addr.isDefault = true;
                          }),
                          child: Text(
                            'Jadikan alamat utama',
                            style: AppTextStyles.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _AddressItem {
  String name, phone, address, city;
  bool isDefault;
  _AddressItem({
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    required this.isDefault,
  });
}
