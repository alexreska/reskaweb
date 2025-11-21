import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:logger/logger.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:mobile/features/account/domain/entities/wp_user_response_entity.dart';
import 'package:mobile/features/memberships/domain/entities/pmpro_membership_response_entity.dart';
import 'package:mobile/injected_container.dart';
import 'package:qr_flutter/qr_flutter.dart';

class MyPassport extends StatelessWidget {
  final WpUserResponseEntity user;
  final PmproMembershipResponseEntity membership;

  final Color cardBackgroundStart = const Color(0xffa80000);
  final Color cardBackgroundEnd = const Color(0xffd30000);
  final Color labelColor = Colors.white;
  final Color accentColor = const Color(0xFFFFD100);

  MyPassport({super.key, required this.user, required this.membership});

  @override
  Widget build(BuildContext context) {
    final fullName = '${user.firstName} ${user.lastName}'.trim().isNotEmpty
        ? '${user.firstName} ${user.lastName}'.trim().toUpperCase()
        : 'CREW MEMBER';

    final media = MediaQuery.of(context).size;
    final screenW = media.width;

    // Foto molto grande stile airport badge
    final avatarSize = math.min(160.0, screenW * 0.45);

    injector<Logger>().d('USER AVATAR = ${user.avatar}');

    final memberSince = _formatDate(membership.startDate);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: cardBackgroundStart.withAlpha(77),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/metal-bk.jpg',
                fit: BoxFit.cover,
              ),
            ),

            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      cardBackgroundStart.withOpacity(0.65),
                      cardBackgroundEnd.withOpacity(0.65),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ---------------------------------------------------
                  // AVATAR QUADRATO AIRPORT BADGE
                  // ---------------------------------------------------
                  Container(
                    width: avatarSize,
                    height: avatarSize,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(12), // SQARE BADGE
                      border: Border.all(
                        color: const Color.fromARGB(179, 255, 255, 255),
                        width: 2,
                      ),
                      image: user.avatar.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(user.avatar),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: user.avatar.isEmpty
                        ? Icon(
                            Icons.person,
                            size: avatarSize * 0.6,
                            color: Colors.white70,
                          )
                        : null,
                  ),

                  const SizedBox(height: 18),

                  // ---------------------------------------------------
                  // NAME UNDER PHOTO (CENTERED)
                  // ---------------------------------------------------
                  Text(
                    fullName,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Aviator',
                      fontWeight: FontWeight.bold,
                      fontSize: math.min(26, screenW * 0.07),
                      color: labelColor,
                      letterSpacing: 1.2,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ---------------------------------------------------
                  // MEMBERSHIP INFO
                  // ---------------------------------------------------
                  _infoRow(
                    Icons.military_tech,
                    '${membership.name.toUpperCase()} - PASSPORT BASIC',
                    18,
                    22,
                  ),

                  const SizedBox(height: 14),

                  _infoRow(Icons.calendar_today, memberSince, 18, 22),

                  const SizedBox(height: 14),

                  _infoRow(
                    Icons.confirmation_number,
                    membership.subscriptionId,
                    18,
                    22,
                  ),

                  const SizedBox(height: 22),

                  GestureDetector(
                    onTap: () => _showQrDialog(context),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.qr_code, color: Colors.white70, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          'Show QR Code',
                          style: TextStyle(
                            color: Colors.white70,
                            fontFamily: 'Aviator',
                            fontSize: 18,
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
    );
  }

  Widget _infoRow(
    IconData icon,
    String value,
    double fontSize,
    double iconSize,
  ) {
    return Row(
      children: [
        Icon(icon, color: accentColor, size: iconSize),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontFamily: 'Aviator',
              fontSize: fontSize,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(String date) {
    try {
      if (date.isNotEmpty && int.tryParse(date) != null) {
        final timestamp = int.parse(date);
        final d = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
        return '${_monthName(d.month)} ${d.day}, ${d.year}';
      }
      return date;
    } catch (_) {
      return date;
    }
  }

  String _monthName(int month) {
    const months = [
      '',
      'JANUARY',
      'FEBRUARY',
      'MARCH',
      'APRIL',
      'MAY',
      'JUNE',
      'JULY',
      'AUGUST',
      'SEPTEMBER',
      'OCTOBER',
      'NOVEMBER',
      'DECEMBER',
    ];
    return months[month];
  }

  void _showQrDialog(BuildContext context) {
    final passportId = user.id.toString();
    final media = MediaQuery.of(context).size;
    final qrSize = math.min(360.0, media.width * 0.6);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Digital Passport',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: cardBackgroundStart,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      color: Colors.grey.shade400,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: EdgeInsets.all(math.max(12.0, media.width * 0.03)),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200, width: 1),
                ),
                child: QrImageView(
                  data:
                      "$jetlagWebsiteBaseUrl/jetlag-membership-card/?u=${user.id}",
                  version: QrVersions.auto,
                  size: qrSize,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Passport ID: $passportId',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 20,
                  color: cardBackgroundStart,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
