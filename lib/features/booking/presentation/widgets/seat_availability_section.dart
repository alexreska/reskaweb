import 'package:flutter/material.dart';

class SeatAvailabilitySection extends StatelessWidget {
  final int limit;
  final int used;
  final int available;
  final VoidCallback onBookPressed;

  const SeatAvailabilitySection({
    super.key,
    required this.limit,
    required this.used,
    required this.available,
    required this.onBookPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Limited Spots Available",
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          "$available seats left",
          style: TextStyle(
            color: available > 0 ? Colors.green : Colors.red,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: available > 0 ? onBookPressed : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              "Book Now",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                letterSpacing: 1.1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
