import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/auth_service_admin.dart';
import '../../core/theme/admin_theme.dart';
import '../../providers/admin_provider.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});
  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _remember = true;
  bool _loading = false;
  String? _emailErr;
  String? _passErr;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  bool _validate() {
    setState(() {
      _emailErr = _emailCtrl.text.trim().isEmpty ? 'Wajib diisi' : null;
      _passErr = _passCtrl.text.length < 6 ? 'Min. 6 karakter' : null;
    });
    return _emailErr == null && _passErr == null;
  }

  Future<void> _login() async {
    if (!_validate()) return;
    setState(() => _loading = true);
    try {
      final cred = await AdminAuthService.signInWithEmail(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );
      _onSuccess(cred.user);
    } on FirebaseAuthException catch (e) {
      _showErr(AdminAuthService.friendlyError(e.code));
    } catch (_) {
      _showErr('Login gagal. Periksa koneksi internet Anda.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loginGoogle() async {
    setState(() => _loading = true);
    try {
      final cred = await AdminAuthService.signInWithGoogle();
      _onSuccess(cred.user);
    } on FirebaseAuthException catch (e) {
      _showErr(AdminAuthService.friendlyError(e.code));
    } catch (_) {
      _showErr('Login Google dibatalkan atau gagal. Coba lagi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgotPassword() async {
    final emailCtrl = TextEditingController(text: _emailCtrl.text.trim());

    final kirim = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Kata Sandi', style: TextStyle(fontSize: 16)),
        content: TextField(
          controller: emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'Email akun admin',
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.primary,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Kirim Link'),
          ),
        ],
      ),
    );

    final email = emailCtrl.text.trim();
    emailCtrl.dispose();
    if (kirim != true || email.isEmpty || !mounted) return;

    try {
      await AdminAuthService.sendPasswordReset(email);
      _showErr('Link reset kata sandi dikirim ke $email');
    } on FirebaseAuthException catch (e) {
      _showErr(AdminAuthService.friendlyError(e.code));
    } catch (_) {
      _showErr('Gagal mengirim link reset. Periksa koneksi Anda.');
    }
  }

  void _onSuccess(User? user) {
    if (user == null || !mounted) return;
    context.read<AdminProvider>().login(
      name: user.displayName ?? user.email ?? 'Admin',
      email: user.email ?? '',
      role: 'owner',
    );
    Navigator.pushReplacementNamed(context, '/home');
  }

  void _showErr(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AdminTheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              children: [
                // ── Card ─────────────────────────────────────
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 420),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Logo
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AdminTheme.dark,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.store_mall_directory_rounded,
                          color: AdminTheme.primary,
                          size: 36,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'TOKO MATERIAL TUNAS HARAPAN',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AdminTheme.textSecondary,
                          letterSpacing: 0.8,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Sistem Operasional & POS Depo',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AdminTheme.textPrimary,
                          height: 1.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Akses otentikasi manajemen material & logistik toko',
                        style: TextStyle(
                          fontSize: 12,
                          color: AdminTheme.textSecondary,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 28),

                      // Email
                      _label('ID Pengguna / Email Petugas', 'Toko Gandaria'),
                      const SizedBox(height: 8),
                      _field(
                        ctrl: _emailCtrl,
                        icon: Icons.badge_outlined,
                        type: TextInputType.emailAddress,
                        err: _emailErr,
                      ),
                      const SizedBox(height: 16),

                      // Password
                      _label('Kata Sandi / PIN Keamanan', 'Tingkat Pemilik'),
                      const SizedBox(height: 8),
                      _field(
                        ctrl: _passCtrl,
                        icon: Icons.lock_outline_rounded,
                        obscure: _obscure,
                        err: _passErr,
                        suffix: GestureDetector(
                          onTap: () => setState(() => _obscure = !_obscure),
                          child: Icon(
                            _obscure
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: AdminTheme.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Remember + Forgot
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => setState(() => _remember = !_remember),
                            child: Row(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: _remember
                                        ? AdminTheme.primary
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: _remember
                                          ? AdminTheme.primary
                                          : AdminTheme.border,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: _remember
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 13,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Ingat Sesi di Perangkat Ini',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AdminTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: _forgotPassword,
                            child: const Text(
                              'Lupa PIN / Kata Sandi?',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AdminTheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Tombol masuk
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _login,
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Masuk ke Sistem Toko',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Divider
                      Row(
                        children: [
                          const Expanded(
                            child: Divider(color: AdminTheme.border),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'atau masuk dengan',
                              style: TextStyle(
                                fontSize: 11,
                                color: AdminTheme.textSecondary,
                              ),
                            ),
                          ),
                          const Expanded(
                            child: Divider(color: AdminTheme.border),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Google
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          onPressed: _loading ? null : _loginGoogle,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AdminTheme.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _googleIcon(),
                              const SizedBox(width: 10),
                              const Text(
                                'Masuk dengan Google',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AdminTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Info keamanan
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4F0),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AdminTheme.primary.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AdminTheme.primary.withValues(
                                  alpha: 0.15,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.security_rounded,
                                size: 17,
                                color: AdminTheme.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Multi-Factor Session & Audit Log Aktif',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AdminTheme.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Seluruh mutasi stok, transaksi kasir, & otorisasi surat jalan armada tercatat otomatis ke audit trail.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AdminTheme.textSecondary,
                                      height: 1.5,
                                    ),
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

                // Footer
                const SizedBox(height: 28),
                const Text(
                  'Toko Material Tunas Harapan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AdminTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Belanja Material Jadi Lebih Mudah',
                  style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text, String badge) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AdminTheme.textPrimary,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            badge,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _field({
    required TextEditingController ctrl,
    required IconData icon,
    TextInputType type = TextInputType.text,
    bool obscure = false,
    Widget? suffix,
    String? err,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: err != null ? AdminTheme.primary : AdminTheme.border,
            ),
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Icon(icon, size: 20, color: AdminTheme.textSecondary),
              ),
              Expanded(
                child: TextField(
                  controller: ctrl,
                  keyboardType: type,
                  obscureText: obscure,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AdminTheme.textPrimary,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    suffixIcon: suffix != null
                        ? Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: suffix,
                          )
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (err != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              err,
              style: const TextStyle(fontSize: 11, color: AdminTheme.primary),
            ),
          ),
      ],
    );
  }

  Widget _googleIcon() {
    return SizedBox(
      width: 20,
      height: 20,
      child: CustomPaint(painter: _GPainter()),
    );
  }
}

class _GPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final rect = Rect.fromCircle(center: c, radius: r * 0.78);
    final sw = size.width * 0.18;
    for (final e in [
      [const Color(0xFFEA4335), -1.57, 1.57],
      [const Color(0xFF4285F4), 0.0, 1.57],
      [const Color(0xFFFBBC05), 1.57, 1.57],
      [const Color(0xFF34A853), 3.14, 1.57],
    ]) {
      canvas.drawArc(
        rect,
        e[1] as double,
        e[2] as double,
        false,
        Paint()
          ..color = e[0] as Color
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw
          ..strokeCap = StrokeCap.butt,
      );
    }
    canvas.drawLine(
      c,
      Offset(c.dx + r * 0.78, c.dy),
      Paint()
        ..color = const Color(0xFF4285F4)
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
