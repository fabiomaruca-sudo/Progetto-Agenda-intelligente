import 'package:flutter/material.dart';
import 'package:agenda/Screens/AttivitaGiornoPage.dart';
import 'package:agenda/Models/DataGiorno.dart';
import 'package:agenda/Models/Attivita.dart';
import 'package:agenda/Themes/Theme.dart';
import 'package:agenda/Services/Tema.dart';
import 'package:agenda/Services/Lingua.dart';
import 'package:agenda/l10n/app_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:agenda/Models/Impostazioni.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'dart:io';

import 'package:agenda/Services/Notifiche.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  if (Platform.isWindows) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  await Notifiche.inizializza();

  await Notifiche.notificaTest();
  await Attivita.caricaDati();

  await Notifiche.programmaRiepilogoGiornaliero();

  for (final attivita in Attivita.lista) {
    await Notifiche.programmaNotifiche(attivita);
  }

  final impostazioni = await Impostazioni.caricaImpostazioni();

  temaSelezionato.value = impostazioni.tema;

  linguaSelezionata.value = impostazioni.lingua == 'Default'
      ? null
      : Locale(impostazioni.lingua);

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
              // Dimensione testi
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(1.2)),
                  child: child!,
                );
              },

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
