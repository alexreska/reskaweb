import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/core/utils/keyboard_utils.dart';
import 'package:mobile/features/authentication/presentation/widgets/auth_view_content.dart';
import 'package:mobile/features/authentication/presentation/widgets/backgroud_minimal.dart';
import 'package:mobile/features/authentication/presentation/widgets/recover_account_dialog.dart';
import 'package:mobile/features/authentication/presentation/widgets/auth_text_field.dart';
import 'package:jetlag_business_logic/_/services/wp_recover_pasword_service.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _recoverPasswordService =
      WpRecoverPaswordService(); // Instantiate the service
  bool _isLoading = false; // Track loading state

  @override
  Widget build(BuildContext context) {
    return MinimalWaveBackground(
      logo: Image.asset(
        'assets/brand/white-logo.png',
        height: 71,
        width: 250,
        color: Colors.white,
      ),
      title: "Recover your password",
      subtitle:
          'Enter your email address and we will send you a link to reset your password.',
      child: AuthViewContent(
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                AuthTextField(
                  controller: _usernameController,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.username, AutofillHints.email],
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter your email address';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                JetlagButton(
                  label: _isLoading ? 'Loading...' : 'Recover Password',
                  isLoading: _isLoading,
                  onPressed: _isLoading
                      ? null
                      : () async {
                          if (_formKey.currentState?.validate() != true) {
                            return;
                          }

                          // Hide keyboard when submitting
                          KeyboardUtils.hideKeyboard(context);

                          if (_usernameController.text.isEmpty) {
                            showSnackBar(
                              context,
                              'Please enter your email address.',
                            );
                            return;
                          }
                          if (!RegExp(
                            r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)*$",
                          ).hasMatch(_usernameController.text)) {
                            showSnackBar(
                              context,
                              'Please enter a valid email address.',
                            );
                            return;
                          }
                          setState(() {
                            _isLoading = true;
                          });
                          try {
                            Logger().i(
                              'Recovering password for ${_usernameController.text}',
                            );
                            await _recoverPasswordService.requestPasswordChange(
                              _usernameController.text,
                            );
                            if (context.mounted) {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text(
                                      'Password Reset Email Sent',
                                    ),
                                    content: const Text(
                                      'Please check your email to reset your password.',
                                    ),
                                    actions: <Widget>[
                                      JetlagButton(
                                        label: 'OK',
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        expanded: false,
                                      ),
                                    ],
                                  );
                                },
                              );
                            }
                          } catch (e) {
                            Logger().e('Error requesting password change: $e');
                            if (context.mounted) {
                              showSnackBar(
                                context,
                                'Failed to request password change. Please try again. ',
                              );
                            }
                          } finally {
                            setState(() {
                              _isLoading = false;
                            });
                          }
                        },
                ),
                const SizedBox(height: 8),
                const RecoverAccount(),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      "Remember your password?",
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: Colors.black),
                    ),
                    TextButton(
                      onPressed: () {
                        GoRouter.of(context).goNamed('sign-in');
                      },
                      child: const Text("Sign in"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
