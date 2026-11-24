import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/cubits/doctor_cubit.dart';
import '../../logic/cubits/doctor_state.dart';
import '../widgets/app_ui.dart';
import '../widgets/item_card.dart';
import 'details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  final bool embedded;
  const FavoritesScreen({super.key, this.embedded = false});
  @override
  Widget build(BuildContext context) {
    final body = BlocBuilder<DoctorCubit, DoctorState>(
      builder: (context, state) {
        if (state is! DoctorSuccess) {
          return const Center(child: CircularProgressIndicator());
        }
        final favorites = state.allDoctors.where((d) => d.isFavorite).toList();
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SectionTitle('Medicii tăi favoriți (${favorites.length})'),
            const Text(
              'Salvează medicii preferați pentru următoarea consultație.',
            ),
            const SizedBox(height: 16),
            if (favorites.isEmpty)
              BlankSlate(
                icon: Icons.favorite_border,
                title: 'Încă nu ai favorite',
                message:
                    'Apasă pe inimă în lista medicilor pentru a-i păstra aici.',
                actionLabel: 'Programează o consultație',
                onAction: () => openBooking(context),
              ),
            ...favorites.map(
              (doctor) => ItemCard(
                doctor: doctor,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => DetailsScreen(doctor: doctor),
                  ),
                ),
                onFavoriteToggle: () => perform(
                  context,
                  () => context.read<DoctorCubit>().toggleFavorite(doctor.id),
                ),
              ),
            ),
          ],
        );
      },
    );
    return embedded ? body : AppPage(title: 'Favorite', body: body);
  }
}
