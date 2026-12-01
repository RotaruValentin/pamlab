import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';

class SortDropdown extends StatelessWidget {
  final String selectedSort;
  final ValueChanged<String> onChanged;
  final bool hasRatings;
  final bool hasPrices;

  const SortDropdown({
    super.key,
    required this.selectedSort,
    required this.onChanged,
    required this.hasRatings,
    required this.hasPrices,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      initialValue: selectedSort,
      onSelected: onChanged,
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.sort_rounded, size: 20),
          const SizedBox(width: 4),
          Text(
            'Sortează',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
      itemBuilder: (context) {
        return AppConstants.sortOptions.entries
            .where((entry) {
              if (entry.key.startsWith('rating_')) return hasRatings;
              if (entry.key.startsWith('price_')) return hasPrices;
              return true;
            })
            .map((entry) {
              final isSelected = entry.key == selectedSort;
              return PopupMenuItem<String>(
                value: entry.key,
                child: Row(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      size: 18,
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      entry.value,
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            })
            .toList();
      },
    );
  }
}
