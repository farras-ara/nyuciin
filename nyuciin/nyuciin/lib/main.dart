import 'package:flutter/material.dart';
import 'views/auth/login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Nyuciin",
      home: LoginPage(),
      routes: {'/login': (context) => LoginPage()},
    );
  }
}
