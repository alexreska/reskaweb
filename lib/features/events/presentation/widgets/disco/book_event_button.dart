import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/features/account/presentation/bloc/current_account/current_account_bloc.dart';
import 'package:mobile/features/account/presentation/bloc/current_account/current_account_states.dart';
import 'package:mobile/features/events/domain/entities/mec_shortcode_event_entity.dart';
import 'package:mobile/features/events/presentation/bloc/book_table/book_table_bloc.dart';
import 'package:mobile/features/events/presentation/bloc/book_table/book_table_event.dart';
import 'package:mobile/features/events/presentation/bloc/book_table/book_table_state.dart';
import 'package:mobile/injected_container.dart';
import 'package:mobile/l10n/generated/localizations.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:mobile/core/widgets/gradient_button.dart';

class BookEventButton extends StatefulWidget {
  final MECShortCodeEventEntity event;
  const BookEventButton({super.key, required this.event});

  @override
  State<BookEventButton> createState() => _BookEventButtonState();
}

class _BookEventButtonState extends State<BookEventButton> {
  final _formKey = GlobalKey<FormState>();
  PhoneNumber? _phoneNumber;
  String _rawPhone = '';
  final _guestsController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _guestsController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _showBookingStatusDialog(
    BuildContext context,
    BookTableBloc bookTableBloc,
    AppLocalizations l10n,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return BlocProvider.value(
          value: bookTableBloc,
          child: BlocListener<BookTableBloc, BookTableState>(
            listener: (context, state) {
              if (state is BookTableSuccess) {
                Navigator.of(context).pop();
                showSnackBar(
                  context,
                  'Booking successful! We will send you an email you shortly.',
                  style: SnackBarStyle.success,
                );
                bookTableBloc.add(const BookTableReset());
              } else if (state is BookTableError) {
                Navigator.of(context).pop();
                showSnackBar(context, state.exception.message);
              }
            },
            child: BlocBuilder<BookTableBloc, BookTableState>(
              builder: (context, state) {
                return const AlertDialog(
                  title: Text('Processing Booking'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Please wait while we process your booking...'),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showBookingForm(BuildContext context, dynamic account) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        final fallbackL10n = lookupAppLocalizations(const Locale('en'));
        final l10n = AppLocalizations.of(context) ?? fallbackL10n;

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                l10n.bookNow,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 20),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    InternationalPhoneNumberInput(
                      onInputChanged: (PhoneNumber number) {
                        _phoneNumber = number;
                        _rawPhone = number.phoneNumber ?? '';
                      },
                      selectorConfig: const SelectorConfig(
                        selectorType: PhoneInputSelectorType.DIALOG,
                        useEmoji: true,
                        setSelectorButtonAsPrefixIcon: true,
                        leadingPadding: 12,
                      ),
                      ignoreBlank: false,
                      autoValidateMode: AutovalidateMode.onUserInteraction,
                      initialValue: PhoneNumber(isoCode: 'IT'),
                      inputDecoration: const InputDecoration(
                        labelText: 'Phone Number',
                        hintText: 'Enter your phone number',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your phone number';
                        }
                        if (_phoneNumber == null ||
                            _phoneNumber!.phoneNumber == null ||
                            _phoneNumber!.phoneNumber!.isEmpty) {
                          return 'Please enter a valid phone number';
                        }
                        return null;
                      },
                      textStyle: Theme.of(context).textTheme.bodyLarge,
                      selectorTextStyle: Theme.of(context).textTheme.bodyLarge,
                      spaceBetweenSelectorAndTextField: 0,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _guestsController,
                      decoration: const InputDecoration(
                        labelText: 'Number of Guests',
                        hintText: 'Enter number of guests',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter number of guests';
                        }
                        final guests = int.tryParse(value);
                        if (guests == null) {
                          return 'Please enter a valid number';
                        }
                        if (guests < 0) {
                          return 'Number of guests must be at least 1';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        labelText: 'Message (Optional)',
                        hintText: 'Any special requests or notes',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GradientButton.red(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          final bookTableBloc = injector<BookTableBloc>();

                          // Submit the booking request
                          bookTableBloc.add(
                            BookTableSubmitted(
                              eventId: widget.event.id,
                              phoneNumber: _rawPhone,
                              numberOfGuests: int.parse(_guestsController.text),
                              message: _messageController.text.trim().isEmpty
                                  ? null
                                  : _messageController.text.trim(),
                            ),
                          );

                          Navigator.of(context).pop();

                          // Show a dialog to monitor the booking status
                          _showBookingStatusDialog(
                            context,
                            bookTableBloc,
                            l10n,
                          );
                        }
                      },
                      child: Text(l10n.bookNow),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Minimum spend applies: AED 2000 for up to 4 Guests',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final fallbackL10n = lookupAppLocalizations(const Locale('en'));
    final l10n = AppLocalizations.of(context) ?? fallbackL10n;

    return BlocConsumer<CurrentAccountBloc, CurrentAccountStates>(
      listener: (context, state) {},
      builder: (context, state) {
        if (state is CurrentAccountFetched) {
          final account = state.data;
          return JetlagButton(
            label: l10n.bookNow,
            onPressed: () => _showBookingForm(context, account),
          );
        } else if (state is CurrentAccountUnFetched) {
          return JetlagButton(
            label: "Login to book",
            onPressed: () {
              GoRouter.of(context).goNamed('sign-in');
            },
          );
        } else {
          return const JetlagButton(
            isLoading: false,
            label: "loading...",
            onPressed: null,
          );
        }
      },
    );
  }
}
