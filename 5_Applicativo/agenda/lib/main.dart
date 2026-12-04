import 'package:flutter/material.dart';
import 'package:agenda/Screens/AttivitaGiornoPage.dart';
import 'package:agenda/Models/DataGiorno.dart';
import 'package:agenda/Models/Attivita.dart';
import 'package:agenda/Themes/Theme.dart';
import 'package:agenda/Services/Tema.dart';
import 'package:agenda/Services/Lingua.dart';
import 'package:agenda/l10n/app_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  Attivita.caricaDati();
  Attivita.sort();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: linguaSelezionata,
      builder: (context, lingua, child) {
        return ValueListenableBuilder<ThemeMode>(
          valueListenable: temaSelezionato,
          builder: (context, tema, child) {
            return MaterialApp(
              title: 'Agenda',
              debugShowCheckedModeBanner: false,

              // Temi
              theme: Tema.chiaro,
              darkTheme: Tema.scuro,
              themeMode: tema,

              // Lingue
              locale: lingua,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,

              home: AttivitaGiornoPage(date: DataGiorno.oggi()),
            );
          },
        );
      },
    );
  }
}
