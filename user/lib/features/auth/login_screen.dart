import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _isLoading = false;
  String? _emailError;
  String? _passwordError;

  static const _green = Color(0xFF00B300);
  static const _ink = Color(0xFF171E2D);
  static const _muted = Color(0xFF748096);
  static const _border = Color(0xFFE0E4EA);

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  bool _validate() {
    final emailError = _emailCtrl.text.trim().isEmpty
        ? 'Nomor HP atau email tidak boleh kosong'
        : null;
    final passwordError = _passwordCtrl.text.isEmpty
        ? 'Password tidak boleh kosong'
        : _passwordCtrl.text.length < 6
        ? 'Password minimal 6 karakter'
        : null;

    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
    });
    return emailError == null && passwordError == null;
  }

  Future<void> _login() async {
    if (!_validate()) return;
    setState(() => _isLoading = true);
    try {
      final cred = await AuthService.signInWithEmail(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
      );
      final user = cred.user;
      if (user == null) throw FirebaseAuthException(code: 'USER_NOT_FOUND');
      if (mounted) {
        context.read<AppProvider>().login(
          name: user.displayName ?? 'User',
          email: user.email ?? '',
        );
        Navigator.pushReplacementNamed(context, '/home');
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        _showSnack(
          AuthService.friendlyMessageForFirebaseCode(e.code, isLogin: true),
        );
      }
    } catch (e) {
      if (mounted) _showSnack(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loginGoogle() async {
    setState(() => _isLoading = true);
    try {
      final cred = await AuthService.signInWithGoogle();
      final user = cred.user;
      if (user == null) {
        throw FirebaseAuthException(code: 'GOOGLE_SIGN_IN_FAILED');
      }
      if (mounted) {
        context.read<AppProvider>().login(
          name: user.displayName ?? 'Google User',
          email: user.email ?? '',
        );
        Navigator.pushReplacementNamed(context, '/home');
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        _showSnack(
          AuthService.friendlyMessageForFirebaseCode(e.code, isGoogle: true),
        );
      }
    } catch (e) {
      if (mounted) _showSnack(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopBar(),
                  const SizedBox(height: 24),
                  _buildIllustration(),
                  const SizedBox(height: 31),
                  Text(
                    'Masuk ke Akun',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Silakan masuk untuk melanjutkan transaksi dan kelola pesanan proyek Anda',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      height: 1.65,
                      color: _muted,
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildEmailField(),
                  const SizedBox(height: 16),
                  _buildPasswordField(),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _green,
                        disabledBackgroundColor: _green.withValues(alpha: 0.6),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Masuk',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _buildDivider(),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : _loginGoogle,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _ink,
                        side: const BorderSide(color: _border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _googleLogo(),
                          const SizedBox(width: 12),
                          Text(
                            'Masuk dengan Google',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/register'),
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: _muted,
                          ),
                          children: const [
                            TextSpan(text: 'Belum punya akun?  '),
                            TextSpan(
                              text: 'Daftar Sekarang',
                              style: TextStyle(
                                color: _green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Center(
                    child: GestureDetector(
                      onTap: () => _showSnack(
                        'Hubungi CS MATERIALKU untuk bantuan akun.',
                      ),
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF9AA3B2),
                          ),
                          children: const [
                            TextSpan(text: 'Perlu bantuan? '),
                            TextSpan(
                              text: 'Hubungi CS MATERIALKU',
                              style: TextStyle(color: Color(0xFF5E6878)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        context.read<AppProvider>().login(
                          name: 'Admin Staff',
                          role: 'staff',
                        );
                        Navigator.pushReplacementNamed(
                          context,
                          '/staff-dashboard',
                        );
                      },
                      child: Text(
                        'Masuk sebagai Staff',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: const Color(0xFFB8BEC8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return SizedBox(
      height: 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {
              if (Navigator.canPop(context)) Navigator.pop(context);
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            icon: const Icon(
              Icons.arrow_back_rounded,
              size: 23,
              color: Color(0xFF344054),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/register'),
            style: TextButton.styleFrom(
              foregroundColor: _green,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              textStyle: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Daftar'),
          ),
        ],
      ),
    );
  }

  Widget _buildIllustration() {
    return Container(
      width: double.infinity,
      height: 162,
      decoration: BoxDecoration(
        color: const Color(0xFFFCFCFD),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0F1F3)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/Materialku_Bangunan.png',
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: AppColors.textHint,
            size: 32,
          ),
        ),
      ),
    );
  }

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('NOMOR HP ATAU EMAIL'),
        const SizedBox(height: 5),
        _inputBox(
          controller: _emailCtrl,
          hint: 'Contoh: 08123456789 atau user@email.com',
          icon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
          error: _emailError,
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _fieldLabel('KATA SANDI')),
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/forgot-password'),
              child: Text(
                'Lupa Kata Sandi?',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: _green,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        _inputBox(
          controller: _passwordCtrl,
          hint: 'Masukkan kata sandi akun',
          icon: Icons.lock_outline_rounded,
          obscure: _obscurePass,
          error: _passwordError,
          suffix: TextButton(
            onPressed: () => setState(() => _obscurePass = !_obscurePass),
            style: TextButton.styleFrom(
              foregroundColor: _green,
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 13),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(_obscurePass ? 'Lihat' : 'Sembunyi'),
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF344054),
      ),
    );
  }

  Widget _inputBox({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String? error,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    Widget? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFFFAFBFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: error == null ? _border : AppColors.error,
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 13),
              Icon(icon, size: 19, color: const Color(0xFF98A2B3)),
              const SizedBox(width: 11),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  obscureText: obscure,
                  style: GoogleFonts.poppins(fontSize: 14, color: _ink),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 13,
                      color: const Color(0xFFA3ACBA),
                    ),
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),
              ?suffix,
            ],
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              error,
              style: GoogleFonts.poppins(fontSize: 11, color: AppColors.error),
            ),
          ),
      ],
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: _border, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'atau masuk dengan',
            style: GoogleFonts.poppins(fontSize: 12, color: _muted),
          ),
        ),
        const Expanded(child: Divider(color: _border, height: 1)),
      ],
    );
  }

  Widget _googleLogo() {
    return SizedBox(
      width: 21,
      height: 21,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius * 0.78);
    final strokeWidth = size.width * 0.18;

    for (final segment in [
      (-1.57, const Color(0xFFEA4335)),
      (0.0, const Color(0xFF4285F4)),
      (1.57, const Color(0xFFFBBC05)),
      (3.14, const Color(0xFF34A853)),
    ]) {
      canvas.drawArc(
        rect,
        segment.$1,
        1.57,
        false,
        Paint()
          ..color = segment.$2
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
    }

    canvas.drawLine(
      center,
      Offset(center.dx + radius * 0.78, center.dy),
      Paint()
        ..color = const Color(0xFF4285F4)
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _GoogleLogoPainter oldDelegate) => false;
}
