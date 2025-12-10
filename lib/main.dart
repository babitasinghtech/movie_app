import 'package:flutter/material.dart';
import 'package:movie_app/providers/MovieProvider.dart';
import 'package:movie_app/screens/HomeScreen.dart';
import 'package:movie_app/services/DatabaseHelper.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.database;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MovieProvider(),
      child: MaterialApp(
        title: 'Movie Explorer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0F0F0F),
          primaryColor: const Color(0xFFE50914),
          colorScheme: ColorScheme.dark(
            primary: const Color(0xFFE50914),
            secondary: const Color(0xFFB81D24),
            surface: const Color(0xFF1A1A1A),
          ),
          textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
          cardTheme: CardTheme(
            color: const Color(0xFF1A1A1A),
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          appBarTheme: const AppBarTheme(
            elevation: 0,
            backgroundColor: Color(0xFF0F0F0F),
            centerTitle: true,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
