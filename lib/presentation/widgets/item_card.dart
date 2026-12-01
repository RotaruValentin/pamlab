import 'package:flutter/material.dart';

import '../../data/models/doctor_model.dart';
import 'app_ui.dart';

class ItemCard extends StatelessWidget {
  final DoctorModel doctor;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;
  const ItemCard({
    super.key,
    required this.doctor,
    required this.onTap,
    required this.onFavoriteToggle,
  });
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.symmetric(vertical: 6),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Portrait(doctor.avatarUrl, size: 64),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        doctor.specialty,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doctor.distance.isEmpty
                            ? doctor.location
                            : doctor.distance,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: doctor.isFavorite
                      ? 'Elimină din favorite'
                      : 'Adaugă la favorite',
                  onPressed: onFavoriteToggle,
                  icon: Icon(
                    doctor.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: doctor.isFavorite ? Colors.redAccent : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (doctor.rating case final rating?) ...[
                  const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                  Text('$rating'),
                ],
                if (doctor.formattedPrice.isNotEmpty)
                  Text(
                    doctor.formattedPrice,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                TextButton.icon(
                  onPressed: () => openBooking(context, doctor: doctor),
                  icon: const Icon(Icons.calendar_month, size: 18),
                  label: const Text('Programează'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
