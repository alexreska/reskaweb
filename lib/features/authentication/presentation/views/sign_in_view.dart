import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:mobile/core/utils/keyboard_utils.dart';
import 'package:mobile/core/utils/posthog_analytics.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_bloc.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_events.dart';
import 'package:mobile/features/authentication/presentation/bloc/authentication/authentication_states.dart';
import 'package:mobile/features/authentication/presentation/widgets/auth_view_content.dart';
import 'package:mobile/features/authentication/presentation/widgets/backgroud_minimal.dart';
import 'package:mobile/features/authentication/presentation/widgets/auth_text_field.dart';
import 'package:mobile/injected_container.dart';
import 'package:url_launcher/url_launcher.dart';

class SignInView extends StatefulWidget {
  const SignInView({super.key});

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    injector<PosthogAnalytics>().trackScreenView('Sign In View');
    return BlocListener<AuthenticationBloc, AuthenticationState>(
      listener: (context, state) {
        if (state is Authenticated) {
          GoRouter.of(context).goNamed('profile-view');
        }
      },
      child: MinimalWaveBackground(
        enableScroll: true,
        logo: Image.asset(
          'assets/brand/white-logo.png',
          height: 71,
          width: 250,
          color: Colors.white,
        ),
        title: 'Welcome back onboard',
        subtitle:
            'Log in to access your personalized experience and exclusive event invitations.',
        child: AuthViewContent(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  // Email
                  AuthTextField(
                    controller: _emailController,
                    label: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [
                      AutofillHints.username,
                      AutofillHints.email,
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!RegExp(
                        r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)*$",
                      ).hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  // Password
                  AuthTextField(
                    controller: _passwordController,
                    label: 'Password',
                    isPassword: true,
                    autofillHints: const [AutofillHints.password],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  BlocConsumer<AuthenticationBloc, AuthenticationState>(
                    listener: (context, state) {
                      if (state is Authenticated) {
                        GoRouter.of(context).go('/');
                      } else if (state is AuthenticationError) {
                        showSnackBar(context, state.message);
                      }
                    },
                    builder: (context, state) {
                      final isLoading = state is AuthenticationLoading;
                      return JetlagButton(
                        label: 'Sign In',
                        isLoading: isLoading,
                        textStyle: const TextStyle(
                          fontFamily: 'Aviator',
                          fontSize: 20,
                          color: Colors.white,
                        ),
                        onPressed: isLoading
                            ? null
                            : () {
                                KeyboardUtils.hideKeyboard(context);
                                injector<PosthogAnalytics>().trackEvent(
                                  'Sign in Button Clicked',
                                );
                                if (_formKey.currentState!.validate()) {
                                  final authBloc = context
                                      .read<AuthenticationBloc>();
                                  authBloc.add(
                                    LoggedIn(
                                      _emailController.text,
                                      _passwordController.text,
                                    ),
                                  );
                                }
                              },
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () async {
                      injector<PosthogAnalytics>().trackEvent(
                        'Forgot Password Button Clicked',
                      );
                      if (context.mounted) {
                        GoRouter.of(context).go('/forgot-password');
                      }
                    },
                    child: const Text('Forgot Password?'),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Don't have an account?"),
                      TextButton(
                        onPressed: () async {
                          injector<PosthogAnalytics>().trackEvent(
                            'Sign up Button Clicked',
                          );
                          launchUrl(
                            Uri.parse('$jetlagWebsiteBaseUrl/login/'),
                            mode: LaunchMode.inAppBrowserView,
                          );
                        },
                        child: const Text("Sign up"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
