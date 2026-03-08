import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../bloc/auth_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _sendOTP() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(SendOTPEvent(_phoneController.text));
    }
  }

  void _verifyOTP() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
            VerifyOTPEvent(_phoneController.text, _otpController.text),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is OTPSent) {
            setState(() => _otpSent = true);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('OTP sent successfully')),
            );
          } else if (state is Authenticated) {
            final role = state.user.role;
            Navigator.of(context).pushReplacementNamed('/$role');
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.agriculture,
                      size: 80,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'app_name'.tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'welcome'.tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 48),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      enabled: !_otpSent && !isLoading,
                      decoration: InputDecoration(
                        labelText: 'phone_number'.tr(),
                        hintText: 'enter_phone'.tr(),
                        prefixIcon: const Icon(Icons.phone),
                        counterText: '',
                      ),
                      validator: Validators.validatePhone,
                    ),
                    const SizedBox(height: 16),
                    if (_otpSent) ...[
                      TextFormField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        enabled: !isLoading,
                        decoration: InputDecoration(
                          labelText: 'enter_otp'.tr(),
                          prefixIcon: const Icon(Icons.lock),
                          counterText: '',
                        ),
                        validator: Validators.validateOTP,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: isLoading ? null : _verifyOTP,
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text('verify_otp'.tr()),
                      ),
                      TextButton(
                        onPressed: isLoading
                            ? null
                            : () => setState(() {
                                  _otpSent = false;
                                  _otpController.clear();
                                }),
                        child: const Text('Change Phone Number'),
                      ),
                    ] else ...[
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: isLoading ? null : _sendOTP,
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text('send_otp'.tr()),
                      ),
                    ],
                    const SizedBox(height: 24),
                    _buildLanguageSelector(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLanguageSelector() {
    return PopupMenuButton<Locale>(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primary),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.language, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              'language'.tr(),
              style: const TextStyle(color: AppColors.primary),
            ),
          ],
        ),
      ),
      itemBuilder: (context) => [
        const PopupMenuItem(value: Locale('en'), child: Text('English')),
        const PopupMenuItem(value: Locale('ta'), child: Text('தமிழ்')),
        const PopupMenuItem(value: Locale('ml'), child: Text('മലയാളം')),
        const PopupMenuItem(value: Locale('hi'), child: Text('हिन्दी')),
        const PopupMenuItem(value: Locale('te'), child: Text('తెలుగు')),
        const PopupMenuItem(value: Locale('kn'), child: Text('ಕನ್ನಡ')),
        const PopupMenuItem(value: Locale('bn'), child: Text('বাংলা')),
        const PopupMenuItem(value: Locale('mr'), child: Text('मराठी')),
      ],
      onSelected: (locale) {
        context.setLocale(locale);
      },
    );
  }
}
