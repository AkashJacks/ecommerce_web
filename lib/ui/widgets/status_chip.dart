import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/order_model.dart';

class StatusChip extends StatelessWidget {
  final OrderStatus status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    IconData icon;

    switch (status) {
      case OrderStatus.pending:
        bg = AppColors.warningLight;
        fg = const Color(0xFFB45309);
        icon = Icons.access_time_filled;
        break;
      case OrderStatus.processing:
        bg = AppColors.infoLight;
        fg = const Color(0xFF1D4ED8);
        icon = Icons.inventory_2_rounded;
        break;
      case OrderStatus.shipped:
        bg = const Color(0xFFF3E8FF);
        fg = const Color(0xFF6B21A8);
        icon = Icons.local_shipping_rounded;
        break;
      case OrderStatus.delivered:
        bg = AppColors.successLight;
        fg = const Color(0xFF047857);
        icon = Icons.check_circle_rounded;
        break;
      case OrderStatus.cancelled:
        bg = AppColors.errorLight;
        fg = const Color(0xFFB91C1C);
        icon = Icons.cancel_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
