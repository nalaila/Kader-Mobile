import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_colors.dart';
import '../../home/pages/beranda_screen.dart';
import 'lupa_password_screen.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isPasswordVisible = false;
  bool isRememberMe = true;
  bool isLoading = false;
  String? errorMessage;
  bool nikHasError = false;
  bool passwordHasError = false;

  final TextEditingController nikController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    nikController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    final nik = nikController.text.trim();
    final password = passwordController.text;

    if (nik.isEmpty || password.isEmpty) {
      setState(() {
        nikHasError = nik.isEmpty;
        passwordHasError = password.isEmpty;
        if (nik.isEmpty && password.isEmpty) {
          errorMessage = 'NIK dan Kata Sandi wajib diisi.';
        } else if (nik.isEmpty) {
          errorMessage = 'Nomor NIK wajib diisi.';
        } else {
          errorMessage = 'Kata sandi wajib diisi.';
        }
      });
      _showErrorSnackBar(errorMessage!);
      return;
    }

    if (nik.length < 16) {
      setState(() {
        nikHasError = true;
        passwordHasError = false;
        errorMessage = 'Format NIK tidak valid. Harus tepat 16 digit.';
      });
      _showErrorSnackBar('Format NIK tidak valid. Harus tepat 16 digit.');
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      nikHasError = false;
      passwordHasError = false;
    });
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;
    setState(() => isLoading = false);

    if ((nik == '3305123456789012' && password == 'kenanga') ||
        (nik.length == 16 && password.isNotEmpty)) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const BerandaScreen()),
      );
    } else {
      setState(() {
        nikHasError = true;
        passwordHasError = true;
        errorMessage = 'NIK atau Kata Sandi salah. Silakan coba lagi.';
      });
      _showErrorSnackBar('NIK atau Kata Sandi salah. Silakan coba lagi.');
    }
  }

  void _fillDemoAccount() {
    setState(() {
      nikController.text = '3305123456789012';
      passwordController.text = 'kenanga';
      errorMessage = null;
      nikHasError = false;
      passwordHasError = false;
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded,
                color: AppColors.onError, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.onError,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  InputDecoration _buildPillInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    required bool hasError,
    Widget? suffixIcon,
  }) {
    final borderColor = hasError ? AppColors.error : Colors.transparent;
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        color: AppColors.slateMuted,
        fontSize: 14,
      ),
      prefixIcon: Icon(
        prefixIcon,
        color: hasError ? AppColors.error : AppColors.onSurfaceMuted,
        size: 20,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.surfaceInput,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9999),
        borderSide: BorderSide(color: borderColor, width: hasError ? 1.4 : 0),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9999),
        borderSide: BorderSide(color: borderColor, width: hasError ? 1.4 : 0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9999),
        borderSide: BorderSide(
          color: hasError ? AppColors.error : AppColors.primary,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label, {required bool hasError}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (hasError)
          const Text(
            '*Wajib diisi',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.error,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.blushHeaderGradient,
        ),
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        // Top Blush Pink Header
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
                          child: Column(
                            children: [
                              Image.asset(
                                'assets/images/logo_kader.png',
                                width: 96,
                                height: 96,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'Kader+',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onBlush,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Catat & Pantau Sehat',
                                style: TextStyle(
                                  fontSize: 14,
                                  color:
                                      AppColors.onBlush.withValues(alpha: 0.78),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Overlapping White Rounded Sheet
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(32),
                              ),
                              boxShadow: AppColors.softShadow,
                            ),
                            padding: EdgeInsets.fromLTRB(
                              20,
                              28,
                              20,
                              MediaQuery.of(context).padding.bottom + 24,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Masuk Akun Kader',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.onSurface,
                                        letterSpacing: -0.25,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Masukkan 16 digit NIK terdaftar',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColors.onSurfaceMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 22),

                                    if (errorMessage != null) ...[
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.errorContainer,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.error_outline_rounded,
                                              color: AppColors.error,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                errorMessage!,
                                                style: const TextStyle(
                                                  color: AppColors
                                                      .onErrorContainer,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                    ],

                                    _buildFieldLabel(
                                      'NIK (16 Digit)',
                                      hasError: nikHasError,
                                    ),
                                    const SizedBox(height: 8),
                                    TextFormField(
                                      controller: nikController,
                                      keyboardType: TextInputType.number,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.onSurfaceInput,
                                      ),
                                      onChanged: (_) {
                                        if (errorMessage != null ||
                                            nikHasError) {
                                          setState(() {
                                            errorMessage = null;
                                            nikHasError = false;
                                          });
                                        }
                                      },
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(16),
                                      ],
                                      decoration: _buildPillInputDecoration(
                                        hintText: '3305123456789012',
                                        prefixIcon: Icons.badge_outlined,
                                        hasError: nikHasError,
                                      ),
                                    ),
                                    if (nikHasError) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        nikController.text.trim().isEmpty
                                            ? 'Nomor NIK tidak boleh kosong'
                                            : 'Format NIK harus 16 digit angka',
                                        style: const TextStyle(
                                          color: AppColors.error,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 16),

                                    _buildFieldLabel(
                                      'Kata Sandi',
                                      hasError: passwordHasError,
                                    ),
                                    const SizedBox(height: 8),
                                    TextFormField(
                                      controller: passwordController,
                                      obscureText: !isPasswordVisible,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.onSurfaceInput,
                                      ),
                                      onChanged: (_) {
                                        if (errorMessage != null ||
                                            passwordHasError) {
                                          setState(() {
                                            errorMessage = null;
                                            passwordHasError = false;
                                          });
                                        }
                                      },
                                      decoration: _buildPillInputDecoration(
                                        hintText: 'Masukkan kata sandi',
                                        prefixIcon: Icons.lock_outline_rounded,
                                        hasError: passwordHasError,
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            isPasswordVisible
                                                ? Icons.visibility_outlined
                                                : Icons.visibility_off_outlined,
                                            color: AppColors.onSurfaceMuted,
                                            size: 20,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              isPasswordVisible =
                                                  !isPasswordVisible;
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                    if (passwordHasError) ...[
                                      const SizedBox(height: 6),
                                      const Text(
                                        'Kata sandi tidak boleh kosong',
                                        style: TextStyle(
                                          color: AppColors.error,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 14),

                                    // Remember Me & Lupa Password Row
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: InkWell(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            onTap: () {
                                              setState(() {
                                                isRememberMe = !isRememberMe;
                                              });
                                            },
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                SizedBox(
                                                  height: 22,
                                                  width: 22,
                                                  child: Checkbox(
                                                    value: isRememberMe,
                                                    activeColor:
                                                        AppColors.primary,
                                                    side: const BorderSide(
                                                      color: AppColors.outline,
                                                      width: 1.5,
                                                    ),
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                    ),
                                                    onChanged: (val) {
                                                      setState(() {
                                                        isRememberMe =
                                                            val ?? false;
                                                      });
                                                    },
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                const Flexible(
                                                  child: Text(
                                                    'Ingat Saya',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          AppColors.onSurface,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Material(
                                          color: AppColors.blushPinkSoft,
                                          borderRadius:
                                              BorderRadius.circular(9999),
                                          child: InkWell(
                                            borderRadius:
                                                BorderRadius.circular(9999),
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const LupaPasswordScreen(),
                                                ),
                                              );
                                            },
                                            child: const Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 6,
                                              ),
                                              child: Text(
                                                'Lupa Password?',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.onBlush,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 22),

                                    // Primary CTA
                                    SizedBox(
                                      width: double.infinity,
                                      height: 52,
                                      child: ElevatedButton(
                                        onPressed:
                                            isLoading ? null : _handleLogin,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: AppColors.onPrimary,
                                          elevation: 0,
                                          shape: const StadiumBorder(),
                                        ),
                                        child: isLoading
                                            ? const SizedBox(
                                                height: 20,
                                                width: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2.4,
                                                  color: AppColors.onPrimary,
                                                ),
                                              )
                                            : const Text(
                                                'Masuk Sekarang',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),

                                    // Secondary Demo CTA
                                    SizedBox(
                                      width: double.infinity,
                                      height: 48,
                                      child: TextButton(
                                        onPressed: _fillDemoAccount,
                                        style: TextButton.styleFrom(
                                          backgroundColor:
                                              AppColors.blushPinkSoft,
                                          foregroundColor: AppColors.onBlush,
                                          shape: const StadiumBorder(),
                                        ),
                                        child: const Text(
                                          'Isi Akun Demo Kader',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Padding(
                                  padding: EdgeInsets.only(top: 24),
                                  child: Center(
                                    child: Text(
                                      'Terintegrasi ILP Kemkes RI',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.onSurfaceMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
