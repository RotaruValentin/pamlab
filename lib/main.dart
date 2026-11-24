import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'data/datasources/doctor_local_datasource.dart';
import 'data/repositories/doctor_repository.dart';
import 'data/storage/app_storage.dart';
import 'logic/cubits/doctor_cubit.dart';
import 'presentation/screens/list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  final AppStorage? storage;
  const MyApp({super.key, this.storage});

  @override
  Widget build(BuildContext context) {
    final localDataSource = DoctorLocalDataSourceImpl();
    final doctorRepository = DoctorRepository(localDataSource: localDataSource);

    return BlocProvider(
      create: (context) =>
          DoctorCubit(repository: doctorRepository, storage: storage),
      child: MaterialApp(
        title: 'MediCare',
        locale: const Locale('ro'),
        supportedLocales: const [Locale('ro'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const ListScreen(),
      ),
    );
  }
}
