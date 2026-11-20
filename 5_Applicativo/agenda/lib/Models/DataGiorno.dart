//serve esclusivamente come classe calcolatore, riceve una data e torna i nomi in italiano
class DataGiorno {
  final DateTime data;

  const DataGiorno(this.data);

  // Data di oggi (non può essere const, perché la data cambia)
  DataGiorno.oggi() : data = DateTime.now();
  DataGiorno.format(String date) : data = DateTime.parse(date);

  static const List<String> _mesi = [
    'Gennaio',
    'Febbraio',
    'Marzo',
    'Aprile',
    'Maggio',
    'Giugno',
    'Luglio',
    'Agosto',
    'Settembre',
    'Ottobre',
    'Novembre',
    'Dicembre',
  ];

  // DateTime.weekday va da 1 (lunedì) a 7 (domenica)
  static const List<String> _giorni = [
    'Lunedì',
    'Martedì',
    'Mercoledì',
    'Giovedì',
    'Venerdì',
    'Sabato',
    'Domenica',
  ];

  //genera una lista di 100 anni prima e dopo rispetto ad oggi
  static List<int> generaAnni() {
    int annoCorrente = DateTime.now().year;

    return List.generate(201, (index) => annoCorrente - 100 + index);
  }

// Utile per il calendario, genera i giorni considerando il mese corrente,
// l'inizio della prima settimana (lunedì anche del mese prima)
// e la settimana finale (domenica anche del mese dopo).
List<DateTime> generaNumGiorni() {
  // Primo giorno del mese, formato numerico settimanale (lun = 1, ...)
  int primoGiorno = DateTime(data.year, data.month, 1).weekday;
  // Ultimo giorno del mese precedente
  int giorniMesePrima = DateTime(data.year, data.month, 0).day;
  // Ultimo giorno del mese corrente
  int giorniMeseCorrente = DateTime(data.year, data.month + 1, 0).day;
  // Array di giorni da restituire
  List<DateTime> giorniTotali = [];

  // Giorni del mese precedente
  for (int i = primoGiorno - 1; i > 0; i--) {
    giorniTotali.add(DateTime(data.year, data.month-1, giorniMesePrima - i + 1));
  }

  // Giorni del mese corrente
  for (int i = 1; i <= giorniMeseCorrente; i++) {
    giorniTotali.add(DateTime(data.year, data.month, i));
  }

  // Giorni del mese successivo, fino a domenica
  int giorniDopo = 7 - DateTime(data.year, data.month, giorniMeseCorrente).weekday;

  for (int i = 1; i <= giorniDopo; i++) {
    giorniTotali.add(DateTime(data.year, data.month+1, i));
  }

  return giorniTotali;
}

  List<String> get mesi => _mesi;
  List<String> get giorni => _giorni;

  String get nomeMese => _mesi[data.month - 1];
  String get nomeGiorno => _giorni[data.weekday - 1];
  String get nomeGiornoMaiuscolo => nomeGiorno.toUpperCase();
  String get dataEstesa => '${data.day} $nomeMese ${data.year}';

  bool get isOggi {
    final now = DateTime.now();
    return data.year == now.year &&
        data.month == now.month &&
        data.day == now.day;
  }

  DataGiorno giornoDopo() =>
      DataGiorno(DateTime(data.year, data.month, data.day + 1));
  DataGiorno giornoPrima() =>
      DataGiorno(DateTime(data.year, data.month, data.day - 1));
}
