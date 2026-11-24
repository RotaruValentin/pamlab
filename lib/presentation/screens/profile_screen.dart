import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/cubits/doctor_cubit.dart';
import '../../logic/cubits/doctor_state.dart';
import '../widgets/app_ui.dart';
import 'appointments_screen.dart';
import 'favorites_screen.dart';

class ProfileScreen extends StatelessWidget {
  final bool embedded;
  const ProfileScreen({super.key, this.embedded = false});
  Future<void> _editName(BuildContext context, String currentName) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(name: currentName),
    );
    if (name != null && context.mounted) {
      await perform(
        context,
        () => context.read<DoctorCubit>().updateProfile(name),
        success: 'Profil actualizat.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = BlocBuilder<DoctorCubit, DoctorState>(
      builder: (context, state) {
        if (state is! DoctorSuccess) {
          return const Center(child: CircularProgressIndicator());
        }
        final upcoming = state.userAppointments
            .where(
              (a) =>
                  a.status != 'Cancelled' && a.dateTime.isAfter(DateTime.now()),
            )
            .length;
        final favorites = state.allDoctors.where((d) => d.isFavorite).length;
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Portrait(state.user.avatarUrl, size: 96),
                    const SizedBox(height: 16),
                    Text(
                      state.user.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const Text('Spațiul tău de sănătate'),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () => _editName(context, state.user.name),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Editează numele'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: const Text('Programările mele'),
              subtitle: Text('$upcoming consultații viitoare'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const AppointmentsScreen(),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.favorite_border),
              title: const Text('Medici favoriți'),
              subtitle: Text('$favorites medici salvați'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const FavoritesScreen(),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => openBooking(context),
              icon: const Icon(Icons.add),
              label: const Text('Programare nouă'),
            ),
            const SectionTitle('Despre aplicație'),
            const Text(
              'Medicii provin din catalogul demonstrativ. Profilul, favoritele și programările sunt salvate local. Rezervările nu sunt transmise unei clinici; nu se efectuează plăți sau apeluri medicale.',
              style: TextStyle(height: 1.6),
            ),
          ],
        );
      },
    );
    return embedded ? body : AppPage(title: 'Profilul meu', body: body);
  }
}

class _NameDialog extends StatefulWidget {
  final String name;
  const _NameDialog({required this.name});
  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.name,
  );
  final _key = GlobalKey<FormState>();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Editează profilul'),
    content: Form(
      key: _key,
      child: TextFormField(
        controller: _controller,
        autofocus: true,
        maxLength: 60,
        decoration: const InputDecoration(labelText: 'Numele tău'),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Introdu un nume.' : null,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Renunță'),
      ),
      FilledButton(
        onPressed: () {
          if (_key.currentState!.validate()) {
            Navigator.pop(context, _controller.text.trim());
          }
        },
        child: const Text('Salvează'),
      ),
    ],
  );
}
