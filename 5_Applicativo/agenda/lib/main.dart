import 'package:flutter/material.dart';
import 'package:agenda/Screens/AttivitaGiornoPage.dart';
import 'package:agenda/Models/DataGiorno.dart';
import 'package:agenda/Models/Attivita.dart';

void main() {
  runApp(const MyApp());
  Attivita.caricaDati();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Home',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: AttivitaGiornoPage(date: DataGiorno.oggi()),
    );
  }
}
