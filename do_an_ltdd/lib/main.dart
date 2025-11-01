import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:vd5_loc/pages/signup.dart';
import 'firebase_options.dart';
import 'pages/login.dart';
import 'pages/admin.dart';
import 'pages/cart.dart';
import 'pages/main_page.dart';
import 'package:provider/provider.dart';
import 'cart_selection_provider.dart';
import 'profile_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartSelectionProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()..fetchUserData()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Phone Store',
      theme: ThemeData(
        primaryColor: const Color.fromARGB(255, 11, 5, 21),
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      routes: {
        '/login': (context) => const LoginPage(), // không có navbar
        '/signup': (context) => const SignUpPage(),
        '/cart': (context) => const CartPage(),   // không có navbar
        '/admin': (context) => const AdminPage(), // không có navbar
      },
      // main.dart
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasData) {
            return const MainPage(); // ✅ có NavBar
          } else {
            return const LoginPage(); // ✅ không có NavBar
          }
        },
      ),

    );
  }
}
