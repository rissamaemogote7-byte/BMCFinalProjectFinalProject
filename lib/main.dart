import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/auth_wrapper.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

// 2. --- GOLD THEME COLOR PALETTE ---
// Primary gold and supporting neutrals/accents chosen for a professional look.
const Color kGold = Color(0xFFD4AF37); // Classic gold
const Color kGoldDark = Color(0xFFB8860B); // Rich darker gold (for buttons/accents)
const Color kIvory = Color(0xFFF6F1EA); // Warm ivory background
const Color kRichNavy = Color(0xFF1F3A5F); // Deep navy as a strong contrasting color
const Color kWarmBrown = Color(0xFF8B5E3C); // Secondary warm tone if needed
const Color kAccentTeal = Color(0xFF2AA6A0); // Accent color for highlights
// --- END OF COLOR PALETTE ---

void main() async {
  // Initialize Flutter bindings and splash
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Initialize Firebase with a timeout and error handling. If initialization
  // hangs or fails (network, misconfig), we still remove the native splash
  // and show the app so the user isn't stuck on the logo.
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)
        .timeout(const Duration(seconds: 10));
  } catch (e) {
    // Log the error; we'll continue and let the app show an error state
    // where necessary. Avoid crashing while keeping the splash visible.
    debugPrint('Firebase initialization failed or timed out: $e');
  }

  // Set persistence only on web platforms where it's supported
  if (kIsWeb) {
    await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
  }

  // Provide the CartProvider to the app
  runApp(
    ChangeNotifierProvider(
      create: (context) => CartProvider(),
      child: const MyApp(),
    ),
  );

  // Remove native splash once the app has been started.
  FlutterNativeSplash.remove();
}

 class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'eCommerce App',
      
      // 1. --- GOLD THEME ---
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme(
          brightness: Brightness.light,
          primary: kGold,
          onPrimary: Colors.black,
          secondary: const Color.fromARGB(255, 51, 75, 109),
          onSecondary: Colors.white,
          error: Colors.red,
          onError: Colors.white,
          // Use surface as the visual background surface per latest API
          surface: kIvory,
          onSurface: kRichNavy,
        ),

        // Background for app screens
        scaffoldBackgroundColor: kIvory,

        // Typography
        textTheme: GoogleFonts.latoTextTheme(Theme.of(context).textTheme).apply(
          bodyColor: kRichNavy,
          displayColor: kRichNavy,
        ),

        // Buttons
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kGoldDark,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),

        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: kRichNavy),
        ),

        // Inputs
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          labelStyle: TextStyle(color: Color.fromRGBO(31, 58, 95, 0.8)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: kGoldDark, width: 2)),
        ),

        // AppBar styling
        appBarTheme: AppBarTheme(
          backgroundColor: kIvory,
          foregroundColor: const Color.fromARGB(255, 89, 118, 158),
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Color.fromARGB(255, 27, 54, 87)),
        ),

        // Card appearance: use default Card theme to avoid SDK type mismatches.
        // Individual Card widgets can set shapes/colors where needed.
      ),
      // --- END GOLD THEME ---

      home: const AuthWrapper(),
    );
  }
}
