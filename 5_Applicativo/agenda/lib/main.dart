//package di flutter e dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:agenda/l10n/app_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

//screens
import 'package:agenda/Screens/AttivitaGiornoPage.dart';

//models
import 'package:agenda/Models/Impostazioni.dart';
import 'package:agenda/Models/DataGiorno.dart';
import 'package:agenda/Models/Attivita.dart';

//temi
import 'package:agenda/Themes/Tema.dart';


//services
import 'package:agenda/Services/Lingua.dart';
import 'package:agenda/Services/Notifiche.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  if (Platform.isWindows) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  await Notifiche.inizializza();

  await Attivita.caricaDati();

  await Notifiche.programmaRiepilogoGiornaliero();

  for (final attivita in Attivita.lista) {
    await Notifiche.programmaNotifiche(attivita);
  }

  impostazioniGlobali = await Impostazioni.caricaImpostazioni();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: impostazioniGlobali,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,

          theme: Tema.chiaro,
          darkTheme: Tema.scuro,

          themeMode: impostazioniGlobali.tema,

          locale: impostazioniGlobali.lingua == 'Default'
              ? null
              : Locale(impostazioniGlobali.lingua),

          supportedLocales: const [
            Locale('it'),
            Locale('en'),
            Locale('de'),
            Locale('fr'),
          ],

          localizationsDelegates: AppLocalizations.localizationsDelegates,

          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(
                  impostazioniGlobali.dimensioneTesto,
                ),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },

          home: AttivitaGiornoPage(date: DataGiorno.oggi()),
        );
      },
    );
  }
}
