import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/features/booking/presentation/cubit/booking_cubit.dart';
import 'package:mobile/features/booking/presentation/cubit/booking_state.dart';
import 'package:mobile/injected_container.dart';
import 'package:qr_flutter/qr_flutter.dart';

class MyBookingsView extends StatefulWidget {
  const MyBookingsView({super.key});

  @override
  State<MyBookingsView> createState() => _MyBookingsViewState();
}

class _MyBookingsViewState extends State<MyBookingsView> {
  late final BookingCubit _bookingCubit;

  // 🔐 SAME SECRET USED IN PHP
  static const String _secret = "KJD92jd92_sj29dj29dj29d";

  @override
  void initState() {
    super.initState();
    _bookingCubit = injector<BookingCubit>();
    _bookingCubit.loadBookings();
  }

  Future<void> _onRefresh() async {
    await _bookingCubit.loadBookings();
    await Future.delayed(const Duration(milliseconds: 200));
  }

  // ---------------------------------------------------------
  // SECURE QR GENERATOR (HMAC SHA256)
  // ---------------------------------------------------------
  String _generateSecureQR({
    required int bookingId,
    required int eventId,
    required int seats,
  }) {
    final ts = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final raw = "$bookingId|$eventId|$seats|$ts";

    final signature = Hmac(
      sha256,
      utf8.encode(_secret),
    ).convert(utf8.encode(raw)).toString();

    return "JT:$bookingId:$eventId:$seats:$ts:$signature";
  }

  // ---------------------------------------------------------
  // SHOW QR POPUP
  // ---------------------------------------------------------
  void _showQrPopup(String qrData) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: 260,
                  ),
                ),

                const SizedBox(height: 22),

                JetlagButton(
                  expanded: true,
                  label: "Close",
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------
  // CONFIRM DELETE BOOKING
  // ---------------------------------------------------------
  void _confirmDelete(int bookingId) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.black87,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: const Text(
            "Cancel booking?",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "Are you sure you want to cancel this booking?",
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text("No", style: TextStyle(color: Colors.white)),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text("Yes", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (ok == true) {
      _bookingCubit.cancelBooking(bookingId);
    }
  }

  // ---------------------------------------------------------
  // UI
  // ---------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Bookings',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: BlocBuilder<BookingCubit, BookingState>(
          bloc: _bookingCubit,
          builder: (context, state) {
            if (state is BookingLoading || state is BookingInitial) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFFD30000)),
              );
            }

            if (state is BookingError) {
              return Center(
                child: Text(
                  "Error loading bookings\n${state.message}",
                  textAlign: TextAlign.center,
                ),
              );
            }

            if (state is BookingEmpty) {
              return const Center(
                child: Text("You don’t have any bookings yet"),
              );
            }

            if (state is! BookingLoaded) return const SizedBox();
            final bookings = state.bookings;

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final b = bookings[index];

                final formattedDate = DateFormat(
                  'EEE, MMM d • h:mm a',
                ).format(b.eventDate);

                // -----------------------------------------------------------
                // SECURE QR PAYLOAD (HMAC SIGNED)
                // -----------------------------------------------------------
                final qrPayload = _generateSecureQR(
                  bookingId: b.id,
                  eventId: b.eventId,
                  seats: b.seats,
                );
                // -----------------------------------------------------------

                final statusColor = _statusColor(b.status);

                return GestureDetector(
                  onTap: () => _showQrPopup(qrPayload),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFD30000).withValues(alpha: 0.5),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        // IMAGE
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            bottomLeft: Radius.circular(16),
                          ),
                          child: SizedBox(
                            width: 110,
                            height: 125,
                            child: b.eventImage.isNotEmpty
                                ? OptimizedNetworkImage(
                                    imageUrl: b.eventImage,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    color: Colors.red.shade900,
                                    child: const Icon(
                                      Icons.image,
                                      color: Colors.white70,
                                    ),
                                  ),
                          ),
                        ),

                        // RIGHT SIDE
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  formattedDate,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.white70,
                                  ),
                                ),
                                const SizedBox(height: 4),

                                Text(
                                  b.venueName.isNotEmpty
                                      ? b.venueName
                                      : "JetQueen Dinner",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  '${b.seats} seat${b.seats == 1 ? '' : 's'}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: statusColor.withValues(alpha: 0.7),
                                        ),
                                      ),
                                      child: Text(
                                        b.status.toUpperCase(),
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: statusColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),

                                    const Spacer(),

                                    IconButton(
                                      onPressed: () => _confirmDelete(b.id),
                                      icon: const Icon(
                                        Icons.delete_forever,
                                        color: Colors.redAccent,
                                      ),
                                    ),

                                    Container(
                                      width: 52,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: QrImageView(
                                          data: qrPayload,
                                          version: QrVersions.auto,
                                          padding: EdgeInsets.zero,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // STATUS COLOR
  // ---------------------------------------------------------
  Color _statusColor(String status) {
    final s = status.toLowerCase();
    if (s.contains("cancel")) return const Color(0xFFD30000);
    if (s.contains("pending")) return const Color(0xFFFFC107);
    return const Color(0xFF4CAF50);
  }
}
