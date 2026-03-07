import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class FlightCard extends StatelessWidget {
  final String airline;
  final String flightNumber;
  final String origin;
  final String destination;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final double price;
  final int availableSeats;
  final VoidCallback onSelect;

  const FlightCard({
    super.key,
    required this.airline,
    required this.flightNumber,
    required this.origin,
    required this.destination,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.price,
    required this.availableSeats,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusL),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Airline Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingS,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.borderRadiusS),
                  ),
                  child: Text(
                    airline,
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spacingS),
                Text(
                  flightNumber,
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                ),
                const Spacer(),
                Text(
                  'Rp ${_formatPrice(price)}',
                  style: AppTheme.headlineSmall.copyWith(color: AppTheme.primaryColor),
                ),
              ],
            ),
            
            const SizedBox(height: AppTheme.spacingM),
            
            // Flight Route
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      departureTime,
                      style: AppTheme.headlineSmall,
                    ),
                    Text(
                      origin,
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
                
                // Duration and line
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        duration,
                        style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Divider(color: Colors.grey.shade300, thickness: 1),
                          Icon(
                            Icons.flight,
                            size: 16,
                            color: AppTheme.primaryColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      arrivalTime,
                      style: AppTheme.headlineSmall,
                    ),
                    Text(
                      destination,
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: AppTheme.spacingM),
            
            // Footer
            Row(
              children: [
                Icon(
                  Icons.event_seat,
                  size: 16,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  '$availableSeats kursi tersedia',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                ),
                const Spacer(),
                PrimaryButton(
                  text: 'Pilih',
                  onPressed: onSelect,
                  width: 100,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '\${m[1]}.',
    );
  }
}