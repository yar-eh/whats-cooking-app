import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A small banner telling the user that saved (offline) data is shown.
class CacheNotice extends StatelessWidget {
  const CacheNotice({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.softSand,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.offline_pin_outlined,
            size: 16,
            color: AppColors.sagePrimary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}
