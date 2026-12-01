import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/cubits/doctor_cubit.dart';
import '../../logic/cubits/doctor_state.dart';
import '../widgets/app_ui.dart';
import '../widgets/appointment_card.dart';
import '../widgets/item_card.dart';
import '../widgets/sort_dropdown.dart';
import 'appointments_screen.dart';
import 'details_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});
  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  int _tab = 0;
  final _search = TextEditingController();
  @override
  void initState() {
    super.initState();
    context.read<DoctorCubit>().fetchAppData();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _reset() {
    _search.clear();
    context.read<DoctorCubit>().resetFilters();
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: ['MediCare', 'Programările mele', 'Favorite', 'Profilul meu'][_tab],
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (index) => setState(() => _tab = index),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Acasă',
        ),
        NavigationDestination(
          icon: Icon(Icons.calendar_month_outlined),
          selectedIcon: Icon(Icons.calendar_month),
          label: 'Programări',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_border),
          selectedIcon: Icon(Icons.favorite),
          label: 'Favorite',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profil',
        ),
      ],
    ),
    body: BlocBuilder<DoctorCubit, DoctorState>(
      builder: (context, state) {
        if (state is DoctorError) {
          return Center(
            child: BlankSlate(
              icon: Icons.cloud_off,
              title: 'Nu am putut încărca datele',
              message: state.errorMessage,
              actionLabel: 'Încearcă din nou',
              onAction: () => context.read<DoctorCubit>().fetchAppData(),
            ),
          );
        }
        if (state is! DoctorSuccess) {
          return const Center(child: CircularProgressIndicator());
        }
        if (_tab == 1) return const AppointmentsScreen(embedded: true);
        if (_tab == 2) return const FavoritesScreen(embedded: true);
        if (_tab == 3) return const ProfileScreen(embedded: true);
        final cubit = context.read<DoctorCubit>();
        final upcoming = state.userAppointments
            .where(
              (a) =>
                  a.status != 'Cancelled' && a.dateTime.isAfter(DateTime.now()),
            )
            .firstOrNull;
        final categories = [
          'Toate',
          ...state.allDoctors.map((d) => d.specialty).toSet(),
        ];
        return RefreshIndicator(
          onRefresh: cubit.refreshAppData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.user.greeting.isEmpty
                              ? state.user.name
                              : state.user.greeting,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        if (state.user.subtitle.isNotEmpty)
                          Text(state.user.subtitle),
                      ],
                    ),
                  ),
                  Portrait(state.user.avatarUrl, size: 48),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF087E8B), Color(0xFF15B8A6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.health_and_safety_outlined,
                      color: Colors.white,
                      size: 34,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Sănătatea ta merită timp.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Găsește medicul potrivit și alege ziua și ora consultației.',
                      style: TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF087E8B),
                      ),
                      onPressed: () => openBooking(context),
                      child: const Text('Programare nouă'),
                    ),
                  ],
                ),
              ),
              SectionTitle(
                'Următoarea consultație',
                trailing: TextButton(
                  onPressed: () => setState(() => _tab = 1),
                  child: const Text('Vezi agenda'),
                ),
              ),
              if (upcoming != null)
                AppointmentCard(appointment: upcoming)
              else
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: const Icon(Icons.event_available_outlined),
                    title: const Text('Nu ai programări viitoare'),
                    subtitle: const Text(
                      'Rezervă prima consultație din catalogul de mai jos.',
                    ),
                    onTap: () => openBooking(context),
                  ),
                ),
              const SectionTitle('Informații despre consultații'),
              Card(
                child: ListTile(
                  leading: Portrait(
                    state.appointment.doctorAvatarUrl,
                    size: 44,
                  ),
                  title: Text(state.appointment.title),
                  subtitle: Text(
                    [
                      state.appointment.doctorName,
                      state.appointment.doctorSpecialty,
                      state.appointment.date,
                      state.appointment.time,
                    ].where((text) => text.isNotEmpty).join(' · '),
                  ),
                ),
              ),
              OutlinedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const DetailsScreen.appointment(),
                  ),
                ),
                child: const Text('Detalii consultație'),
              ),
              if (state.healthServices.isNotEmpty) ...[
                const SectionTitle('Servicii medicale'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final service in state.healthServices)
                      Chip(label: Text(service.name)),
                  ],
                ),
              ],
              const SectionTitle('Găsește un medic'),
              TextField(
                controller: _search,
                onChanged: cubit.searchDoctors,
                decoration: InputDecoration(
                  hintText:
                      state.searchHint ?? 'Nume, specialitate sau clinică',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Șterge căutarea',
                          onPressed: () {
                            _search.clear();
                            cubit.searchDoctors('');
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories
                      .map(
                        (category) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: state.selectedCategory == category,
                            onSelected: (_) => cubit.filterByCategory(category),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              SectionTitle(
                '${state.filteredDoctors.length} medici',
                trailing: SortDropdown(
                  selectedSort: state.selectedSort,
                  onChanged: cubit.sortDoctors,
                  hasRatings: state.allDoctors.any(
                    (doctor) => doctor.rating != null,
                  ),
                  hasPrices: state.allDoctors.any(
                    (doctor) => doctor.price != null,
                  ),
                ),
              ),
              if (state.searchQuery.isNotEmpty ||
                  state.selectedCategory != 'Toate')
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Resetează filtrele'),
                  ),
                ),
              if (state.filteredDoctors.isEmpty)
                BlankSlate(
                  icon: Icons.search_off,
                  title: 'Niciun medic găsit',
                  message: 'Încearcă alt nume sau altă specialitate.',
                  actionLabel: 'Arată toți medicii',
                  onAction: _reset,
                ),
              ...state.filteredDoctors.map(
                (doctor) => ItemCard(
                  doctor: doctor,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => DetailsScreen(doctor: doctor),
                    ),
                  ),
                  onFavoriteToggle: () =>
                      perform(context, () => cubit.toggleFavorite(doctor.id)),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
