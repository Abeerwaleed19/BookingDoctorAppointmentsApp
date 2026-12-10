import 'package:bot_toast/bot_toast.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  String? startupError;

  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    print("DOTENV LOAD ERROR: $e");
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    String? serverClientId;
    try {
      final id = dotenv.env["CLIENT_SERVER_ID"];
      if (id != null && id.isNotEmpty) serverClientId = id;
    } catch (_) {}
    await GoogleSignIn.instance.initialize(serverClientId: serverClientId);
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') startupError = e.toString();
  } catch (e) {
    startupError = e.toString();
  }

  runApp(
    startupError == null
        ? const MyApp()
        : StartupErrorApp(message: startupError),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HealthPal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF1F2A3C)),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: "Roboto",
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
      ),
      home: const SplashScreen(),
      builder: EasyLoading.init(builder: BotToastInit()),
    );
  }
}

class StartupErrorApp extends StatelessWidget {
  final String message;
  const StartupErrorApp({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: [
                SizedBox(height: 24),
                Icon(
                  Icons.settings_suggest_outlined,
                  size: 56,
                  color: Color(0xFF1F2A3C),
                ),
                Text(
                  "Firebase is not configured yet",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const Divider(),
                SelectableText(
                  message,
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
