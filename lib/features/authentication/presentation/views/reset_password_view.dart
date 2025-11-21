import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jetlag_business_logic/jetlag_business_logic.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/core/utils/keyboard_utils.dart';
import 'package:mobile/features/authentication/presentation/widgets/auth_view_content.dart';
import 'package:mobile/features/authentication/presentation/widgets/backgroud_minimal.dart';
import 'package:mobile/configs/theme/theme.dart';
import 'package:mobile/features/authentication/presentation/widgets/auth_text_field.dart';

class ResetPasswordView extends StatefulWidget {
  final String login;
  final String wpKey;
  final String action;
  final String wpLang;

  const ResetPasswordView({
    super.key,
    required this.login,
    required this.wpKey,
    required this.action,
    required this.wpLang,
  });

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final _newPasswordController = TextEditingController();
  final _repeatPasswordController = TextEditingController();
  bool _isLoading = true;
  bool _isKeyValid = false;
  String _errorMessage = '';
  late final WpRecoverPaswordService _passwordService;
  // password visibility is handled by AuthTextField

  @override
  void initState() {
    super.initState();
    _passwordService = WpRecoverPaswordService();
    _validateKey();
  }

  Future<void> _validateKey() async {
    try {
      final isValid = await _passwordService.validateKey(
        login: widget.login,
        key: widget.wpKey,
      );

      setState(() {
        _isKeyValid = isValid;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Invalid or expired password reset link.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: MaterialTheme().light(),
      child: MinimalWaveBackground(
        logo: Image.asset(
          'assets/brand/white-logo.png',
          height: 71,
          width: 250,
          color: Colors.white,
        ),
        title: "Change Your Password",
        subtitle: "Create a strong password to secure your account",
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!_isKeyValid) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _errorMessage,
              style: TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: Color(0xFF912f3c),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 16.0,
                  horizontal: 24.0,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
              ),
              child: const Text('Go Back'),
            ),
          ],
        ),
      );
    }

    return _buildPasswordForm();
  }

  Widget _buildPasswordForm() {
    return AuthViewContent(
      children: [
        Form(
          child: Column(
            children: [
              StatefulBuilder(
                builder: (BuildContext context, StateSetter localSetState) {
                  return AuthTextField(
                    controller: _newPasswordController,
                    label: 'New Password',
                    isPassword: true,
                    validator: null,
                  );
                },
              ),
              const SizedBox(height: 16),
              StatefulBuilder(
                builder: (BuildContext context, StateSetter localSetState) {
                  return AuthTextField(
                    controller: _repeatPasswordController,
                    label: 'Confirm Password',
                    isPassword: true,
                    validator: null,
                  );
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _changePassword,
                style: FilledButton.styleFrom(
                  backgroundColor: Color(0xFF912f3c),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                ),
                child: const Text('Change Password'),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: Color.fromARGB(255, 255, 208, 0),
                ),
                child: const Text("Cancel"),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _changePassword() async {
    // Hide keyboard when submitting
    KeyboardUtils.hideKeyboard(context);

    if (_newPasswordController.text != _repeatPasswordController.text) {
      showSnackBar(context, 'Passwords don\'t match');
      return;
    }

    try {
      await _passwordService.changePassword(
        login: widget.login,
        key: widget.wpKey,
        password: _newPasswordController.text,
      );

      if (mounted) {
        showSnackBar(
          context,
          'Password changed successfully',
          style: SnackBarStyle.success,
        );
        GoRouter.of(context).goNamed('sign-in');
      }
    } catch (e) {
      if (mounted) {
        showSnackBar(context, 'Failed to change password');
      }
    }
  }

  @override
  void dispose() {
    _newPasswordController.dispose();
    _repeatPasswordController.dispose();
    super.dispose();
  }
}
