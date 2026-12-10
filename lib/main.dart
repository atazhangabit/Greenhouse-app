import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app/routes.dart';
import 'app/theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // The session is saved on the phone: a logged-in user goes straight to Main.
  final user = await FirebaseAuth.instance.authStateChanges().first;
  runApp(SuperGrowApp(startRoute: user == null ? AppRoutes.login : AppRoutes.home));
}

class SuperGrowApp extends StatelessWidget {
  final String startRoute;
  const SuperGrowApp({super.key, required this.startRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Super Grow',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      initialRoute: startRoute,
      routes: appRoutes,
    );
  }
}
