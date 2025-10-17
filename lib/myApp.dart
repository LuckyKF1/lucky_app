import 'package:flutter/material.dart';
import 'myHomePage.dart'; // import หน้า HomePage

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Lucky App",
      debugShowCheckedModeBanner: false,
      home: const MyHomePage(),
    );
  }
}
