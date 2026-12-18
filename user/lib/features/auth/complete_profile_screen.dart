import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/mk_button.dart';
import '../../core/widgets/mk_text_field.dart';
import '../../providers/app_provider.dart';

class CompleteProfileScreen extends StatefulWidget {
  final String? initialEmail;
  final String? initialName;

  const CompleteProfileScreen({
    super.key,
    this.initialEmail,
    this.initialName,
  });

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isLoading = false;
  String? _nameError;
  String? _addressError;
  String? _phoneError;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AppProvider>();
    final user = FirebaseAuth.instance.currentUser;

    final name = widget.initialName ??
        user?.displayName ??
        (provider.userName != 'Heru' ? provider.userName : '');
    if (name.isNotEmpty) {
      _nameController.text = name;
    }

    if (provider.userPhone != '0812-3456-789' && provider.userPhone.isNotEmpty) {
      _phoneController.text = provider.userPhone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  bool _validate() {
    bool valid = true;
    setState(() {
      _nameError = null;
      _addressError = null;
      _phoneError = null;

      if (_nameController.text.trim().isEmpty) {
        _nameError = 'Nama lengkap wajib diisi';
        valid = false;
      }

      if (_addressController.text.trim().isEmpty) {
        _addressError = 'Alamat lengkap wajib diisi';
        valid = false;
      }

      if (_phoneController.text.trim().isEmpty) {
        _phoneError = 'Nomor HP wajib diisi';
        valid = false;
      } else if (_phoneController.text.trim().length < 9) {
        _phoneError = 'Nomor HP minimal 9 digit';
        valid = false;
      }
    });
    return valid;
  }

  Future<void> _submitData() async {
    if (!_validate()) return;

    setState(() => _isLoading = true);
    final name = _nameController.text.trim();
    final address = _addressController.text.trim();
    final phone = _phoneController.text.trim();

    final user = FirebaseAuth.instance.currentUser;
    final email = widget.initialEmail ??
        user?.email ??
        context.read<AppProvider>().userEmail;

    try {
      if (user != null) {
        await user.updateDisplayName(name);
      }

      if (mounted) {
        // Simpan data lengkap ke AppProvider
        context.read<AppProvider>().login(
              name: name,
              email: email.isNotEmpty ? email : '$phone@materialku.id',
              phone: phone,
              address: address,
            );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Data berhasil disimpan! Selamat datang, $name.'),
                ),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );

        // Masuk ke dalam aplikasi
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      if (mounted) {
        context.read<AppProvider>().login(
              name: name,
              email: email.isNotEmpty ? email : '$phone@materialku.id',
              phone: phone,
              address: address,
            );
        Navigator.pushReplacementNamed(context, '/home');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = widget.initialEmail ??
        user?.email ??
        context.watch<AppProvider>().userEmail;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: Text('📝', style: TextStyle(fontSize: 26)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Lengkapi Data Diri 📋',
                      style: AppTextStyles.h1.copyWith(
                        color: Colors.white,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Silakan lengkapi data di bawah ini untuk menghubungkan akun dan masuk ke aplikasi',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    if (email.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.verified_user_rounded, color: Colors.white, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              'Login sebagai: $email',
                              style: const TextStyle(color: Colors.white, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Form
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nama Lengkap
                    MKTextField(
                      label: 'Nama Lengkap',
                      hint: 'Masukkan nama lengkap Anda',
                      controller: _nameController,
                      prefixIcon: const Icon(
                        Icons.person_outline_rounded,
                        size: 20,
                        color: AppColors.textHint,
                      ),
                      errorText: _nameError,
                    ),
                    const SizedBox(height: 16),

                    // Alamat Lengkap
                    MKTextField(
                      label: 'Alamat Lengkap',
                      hint: 'Jl. Nama Jalan No. XX, RT/RW, Kecamatan, Kota',
                      controller: _addressController,
                      maxLines: 2,
                      prefixIcon: const Icon(
                        Icons.location_on_outlined,
                        size: 20,
                        color: AppColors.textHint,
                      ),
                      errorText: _addressError,
                    ),
                    const SizedBox(height: 16),

                    // Nomor HP
                    MKTextField(
                      label: 'Nomor HP (WhatsApp)',
                      hint: '08xxxxxxxxxx',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      prefixIcon: const Icon(
                        Icons.phone_outlined,
                        size: 20,
                        color: AppColors.textHint,
                      ),
                      errorText: _phoneError,
                    ),
                    const SizedBox(height: 16),

                    const SizedBox(height: 28),

                    // Submit Button
                    MKButton(
                      label: 'Simpan & Masuk ke Aplikasi',
                      prefixIcon: const Icon(
                        Icons.check_circle_outline_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: _submitData,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 16),

                    // Skip / Kembali
                    Center(
                      child: TextButton.icon(
                        onPressed: () {
                          // Jika ingin langsung masuk
                          context.read<AppProvider>().login(
                                name: _nameController.text.trim().isNotEmpty
                                    ? _nameController.text.trim()
                                    : 'User',
                                email: email,
                                phone: _phoneController.text.trim(),
                                address: _addressController.text.trim(),
                              );
                          Navigator.pushReplacementNamed(context, '/home');
                        },
                        icon: const Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.textSecondary),
                        label: Text(
                          'Lewati sementara & Masuk',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
