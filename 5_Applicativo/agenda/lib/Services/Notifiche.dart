//package di flutter e dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

//models
import 'package:agenda/Models/Attivita.dart';

class Notifiche {
  static final FlutterLocalNotificationsPlugin notifiche =
      FlutterLocalNotificationsPlugin();

  static Future<void> inizializza() async {
    // Inizializza i fusi orari
    tz.initializeTimeZones();

    // Imposta il fuso orario locale
    final fusoOrario = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(fusoOrario.identifier));

    // Impostazioni Android
    const AndroidInitializationSettings impostazioniAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Impostazioni Windows
    final WindowsInitializationSettings impostazioniWindows =
        WindowsInitializationSettings(
          appName: 'Agenda',
          appUserModelId: 'com.example.agenda',
          guid: '227d9752-f28b-49f0-b52e-33d7247bba53',
        );

    // Inizializzazione generale
    final InitializationSettings impostazioni = InitializationSettings(
      android: impostazioniAndroid,
      windows: impostazioniWindows,
    );

    await notifiche.initialize(settings: impostazioni);

    // Richiede il permesso su Android
    final android = notifiche
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await android?.requestNotificationsPermission();

    // Richiede il permesso per gli allarmi esatti
    await android?.requestExactAlarmsPermission();
  }

  static const NotificationDetails dettagli = NotificationDetails(
    android: AndroidNotificationDetails(
      'promemoria_agenda',
      'Promemoria Agenda',
      channelDescription: 'Promemoria delle attività',
      importance: Importance.max,
      priority: Priority.high,
    ),
  );

  // Programma i promemoria di un'attività
  static Future<void> programmaNotifiche(Attivita attivita) async {
    // Elimina eventuali vecchi promemoria
    await eliminaNotifiche(attivita.id);

    final data = tz.TZDateTime.from(attivita.data, tz.local);
    final ora = tz.TZDateTime.now(tz.local);

    // Promemoria un'ora prima
    final unOraPrima = data.subtract(const Duration(hours: 1));

    if (unOraPrima.isAfter(ora)) {
      await notifiche.zonedSchedule(
        id: attivita.id * 10 + 1,
        title: 'Attività tra un’ora',
        body: attivita.titolo,
        scheduledDate: unOraPrima,
        notificationDetails: dettagli,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }

    // Promemoria 15 minuti prima (o dopo 5 secondi se ne mancano meno)
    if (data.isAfter(ora)) {
      final differenza = data.difference(ora);

      final orarioNotifica = differenza > const Duration(minutes: 15)
          ? data.subtract(const Duration(minutes: 15))
          : ora.add(const Duration(seconds: 5));

      await notifiche.zonedSchedule(
        id: attivita.id * 10 + 2,
        title: 'Promemoria attività',
        body: attivita.titolo,
        scheduledDate: orarioNotifica,
        notificationDetails: dettagli,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }

  // Elimina i promemoria di un'attività
  static Future<void> eliminaNotifiche(int id) async {
    await notifiche.cancel(id: id * 10 + 1);
    await notifiche.cancel(id: id * 10 + 2);
  }

  static Future<void> programmaRiepilogoGiornaliero() async {
    final ora = tz.TZDateTime.now(tz.local);

    final mezzanotte = tz.TZDateTime(
      tz.local,
      ora.year,
      ora.month,
      ora.day + 1,
    );

    await notifiche.zonedSchedule(
      id: 0,
      title: 'Agenda Intelligente',
      body: 'Controlla le attività previste per oggi!',
      scheduledDate: mezzanotte,
      notificationDetails: dettagli,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> notificaTest(int id) async {
    await notifiche.show(
      id: id,
      title: 'Agenda Intelligente',
      body: 'Notifica numero $id',
      notificationDetails: dettagli,
    );
  }
}
