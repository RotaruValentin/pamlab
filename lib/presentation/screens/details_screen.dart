import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/doctor_model.dart';
import '../../logic/cubits/doctor_cubit.dart';
import '../../logic/cubits/doctor_state.dart';
import '../widgets/app_ui.dart';

class DetailsScreen extends StatelessWidget {
  final DoctorModel doctor;
  const DetailsScreen({super.key, required this.doctor});
  @override
  Widget build(BuildContext context) => BlocBuilder<DoctorCubit, DoctorState>(
    builder: (context, state) {
      final current = state is DoctorSuccess
          ? state.allDoctors.firstWhere(
              (d) => d.id == doctor.id,
              orElse: () => doctor,
            )
          : doctor;
      return AppPage(
        title: 'Despre medic',
        actions: [
          IconButton(
            tooltip: current.isFavorite
                ? 'Elimină din favorite'
                : 'Adaugă la favorite',
            icon: Icon(
              current.isFavorite ? Icons.favorite : Icons.favorite_border,
            ),
            onPressed: () => perform(
              context,
              () => context.read<DoctorCubit>().toggleFavorite(current.id),
            ),
          ),
        ],
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(child: Portrait(current.avatarUrl, size: 140)),
            const SizedBox(height: 20),
            Text(
              current.name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              current.specialty,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Wrap(
                  alignment: WrapAlignment.spaceAround,
                  spacing: 24,
                  runSpacing: 16,
                  children: [
                    Column(
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber),
                        Text('${current.rating} / 5'),
                        const Text('Evaluare'),
                      ],
                    ),
                    Column(
                      children: [
                        Icon(
                          Icons.payments_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        Text(current.formattedPrice),
                        const Text('Consultație'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SectionTitle('Experiență și îngrijire'),
            Text(current.bio, style: const TextStyle(height: 1.6)),
            const SectionTitle('Locație'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.location_on_outlined),
              title: Text(current.location),
              subtitle: Text(current.distance),
            ),
            const SectionTitle('Alege un moment potrivit'),
            const Text(
              'Calendar complet și oră la minut. Poți rezerva sau modifica programările din orice pagină.',
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => openBooking(context, doctor: current),
              icon: const Icon(Icons.calendar_month),
              label: const Text('Programează'),
            ),
          ],
        ),
      );
    },
  );
}
