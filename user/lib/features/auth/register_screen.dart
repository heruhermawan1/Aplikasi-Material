import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/mk_button.dart';
import '../../core/widgets/mk_text_field.dart';
import 'otp_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _agreeTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama lengkap tidak boleh kosong')),
      );
      return;
    }
    if (_addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat lengkap tidak boleh kosong')),
      );
      return;
    }
    if (_phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor HP tidak boleh kosong')),
      );
      return;
    }

    final email = _emailController.text.trim();
    if (!AuthService.isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Format email tidak valid')),
      );
      return;
    }

    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password tidak boleh kosong')),
      );
      return;
    }

    if (!AuthService.isStrongPassword(password)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password minimal 8 karakter, ada huruf besar, huruf kecil, angka, dan simbol'),
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konfirmasi password tidak cocok')),
      );
      return;
    }

    if (!_agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Setujui syarat & ketentuan terlebih dahulu'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final name = _nameController.text.trim();

    try {
      final userCredential = await AuthService.signUpWithEmail(
        email: email,
        password: password,
      );
      await userCredential.user?.updateDisplayName(name);
      await userCredential.user?.sendEmailVerification();

      if (!mounted) return;

      final messenger = ScaffoldMessenger.maybeOf(context);
      final navigator = Navigator.of(context);

      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      messenger?.showSnackBar(
        SnackBar(
          content: Text('Akun berhasil dibuat. Verifikasi email dikirim ke $email.'),
          backgroundColor: AppColors.success,
        ),
      );

      if (mounted) {
        navigator.pushReplacement(
          MaterialPageRoute(
            builder: (_) => OtpScreen(userEmail: email),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_mapFirebaseError(e.code))),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pendaftaran gagal: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _mapFirebaseError(String code) {
    return AuthService.friendlyMessageForFirebaseCode(code, isLogin: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Daftar Akun'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Buat Akun Baru', style: AppTextStyles.h2),
            const SizedBox(height: 4),
            Text(
              'Isi data berikut untuk mendaftar',
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 28),
            MKTextField(
              label: 'Nama Lengkap',
              hint: 'Masukkan nama lengkap',
              controller: _nameController,
              prefixIcon: const Icon(
                Icons.person_outline,
                size: 20,
                color: AppColors.textHint,
              ),
            ),
            const SizedBox(height: 16),
            MKTextField(
              label: 'Alamat Lengkap',
              hint: 'Jl. nama jalan, No., RT/RW, Kecamatan, Kota',
              controller: _addressController,
              maxLines: 2,
              prefixIcon: const Icon(
                Icons.location_on_outlined,
                size: 20,
                color: AppColors.textHint,
              ),
            ),
            const SizedBox(height: 16),
            MKTextField(
              label: 'Nomor HP',
              hint: '08xxxxxxxxxx',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              prefixIcon: const Icon(
                Icons.phone_outlined,
                size: 20,
                color: AppColors.textHint,
              ),
            ),
            const SizedBox(height: 16),
            MKTextField(
              label: 'Email',
              hint: 'contoh@email.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(
                Icons.email_outlined,
                size: 20,
                color: AppColors.textHint,
              ),
            ),
            const SizedBox(height: 16),
            MKTextField(
              label: 'Password',
              hint: 'Buat password yang kuat',
              controller: _passwordController,
              keyboardType: TextInputType.visiblePassword,
              obscureText: true,
              prefixIcon: const Icon(
                Icons.lock_outline,
                size: 20,
                color: AppColors.textHint,
              ),
            ),
            const SizedBox(height: 16),
            MKTextField(
              label: 'Konfirmasi Password',
              hint: 'Ulangi password Anda',
              controller: _confirmPasswordController,
              keyboardType: TextInputType.visiblePassword,
              obscureText: true,
              prefixIcon: const Icon(
                Icons.lock_reset_outlined,
                size: 20,
                color: AppColors.textHint,
              ),
            ),
            const SizedBox(height: 20),
            // Terms agreement
            GestureDetector(
              onTap: () => setState(() => _agreeTerms = !_agreeTerms),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 20,
                    height: 20,
                    margin: const EdgeInsets.only(top: 1),
                    decoration: BoxDecoration(
                      color: _agreeTerms
                          ? AppColors.primary
                          : Colors.transparent,
                      border: Border.all(
                        color: _agreeTerms
                            ? AppColors.primary
                            : AppColors.border,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: _agreeTerms
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: AppTextStyles.bodySmall,
                        children: [
                          const TextSpan(text: 'Saya setuju dengan '),
                          TextSpan(
                            text: 'Syarat & Ketentuan',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const TextSpan(text: ' dan '),
                          TextSpan(
                            text: 'Kebijakan Privasi',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const TextSpan(text: ' MaterialKu'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            MKButton(
              label: 'Daftar Sekarang',
              onPressed: _register,
              isLoading: _isLoading,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Sudah punya akun? ', style: AppTextStyles.bodySmall),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text(
                    'Masuk',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
