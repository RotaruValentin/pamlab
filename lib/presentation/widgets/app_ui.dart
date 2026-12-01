import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/doctor_model.dart';
import '../../data/models/appointment_item_model.dart';
import '../../logic/cubits/doctor_cubit.dart';
import '../../logic/cubits/doctor_state.dart';
import '../screens/booking_screen.dart';

void notify(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
  );
}

Future<void> perform(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
}) async {
  try {
    await action();
    if (context.mounted && success != null) notify(context, success);
  } catch (error) {
    if (context.mounted) {
      notify(
        context,
        error is ArgumentError
            ? error.message.toString()
            : 'Modificarea nu a putut fi salvată. Încearcă din nou.',
      );
    }
  }
}

Future<void> openBooking(
  BuildContext context, {
  DoctorModel? doctor,
  AppointmentItemModel? appointment,
}) async {
  final state = context.read<DoctorCubit>().state;
  if (state is! DoctorSuccess ||
      (state.allDoctors.isEmpty && doctor == null && appointment == null)) {
    notify(context, 'Așteaptă încărcarea medicilor.');
    return;
  }
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BookingScreen(doctor: doctor, appointment: appointment),
    ),
  );
}

class AppPage extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? bottomNavigationBar;
  const AppPage({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.bottomNavigationBar,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      actions: [
        ...actions,
        IconButton(
          tooltip: 'Programare nouă',
          onPressed: () => openBooking(context),
          icon: const Icon(Icons.add_circle_outline),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: body,
        ),
      ),
    ),
    bottomNavigationBar: bottomNavigationBar,
  );
}

class Portrait extends StatelessWidget {
  final String url;
  final double size;
  const Portrait(this.url, {super.key, this.size = 56});
  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Icon(
        Icons.person_rounded,
        size: size * .55,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
    Widget fallback(BuildContext _, Object error, StackTrace? stack) =>
        placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox.square(
        dimension: size,
        child: url.startsWith('http')
            ? Image.network(url, fit: BoxFit.cover, errorBuilder: fallback)
            : url.isEmpty
            ? placeholder
            : Image.asset(url, fit: BoxFit.cover, errorBuilder: fallback),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const SectionTitle(this.title, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

class BlankSlate extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  const BlankSlate({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        if (onAction != null)
          FilledButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    ),
  );
}
