import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'data/medication_repository.dart';
import 'viewmodels/medication_viewmodel.dart';
import 'views/home_screen.dart';

import 'services/notification_service.dart';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_ES', null);
  // Initialize Alarm Manager
  await AndroidAlarmManager.initialize();
  await NotificationService().initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<MedicationRepository>(
          create: (_) => ApiMedicationRepository(baseUrl: 'http://10.26.9.198:3000'),
        ),
        ChangeNotifierProxyProvider<MedicationRepository, MedicationViewModel>(
          create: (context) => MedicationViewModel(
            context.read<MedicationRepository>(),
          ),
          update: (context, repository, viewModel) =>
              viewModel ?? MedicationViewModel(repository),
        ),
      ],
      child: MaterialApp(
        title: 'MedRecord',
        debugShowCheckedModeBanner: false,
        theme: _buildThemeData(),
        home: const HomeScreen(),
      ),
    );
  }

  ThemeData _buildThemeData() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF00695C), // Elegant Teal
        secondary: const Color(0xFF26A69A),
        surface: const Color(0xFFF5F7F9),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.lato(
          color: const Color(0xFF004D40),
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: Color(0xFF004D40)),
      ),
      cardTheme: CardThemeData(
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFF00695C),
        foregroundColor: Colors.white,
        elevation: 6,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blueGrey.shade100),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF00695C), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.latoTextTheme(base.textTheme),
    );
  }
}
