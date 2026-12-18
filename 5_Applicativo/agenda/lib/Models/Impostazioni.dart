import 'package:flutter/material.dart';
import 'package:agenda/Services/DBManager.dart';

class Impostazioni extends ChangeNotifier {
  ThemeMode _tema;
  String _lingua;
  String _daltonia;
  double _contrasto;
  double _dimensioneTesto;

  Impostazioni({
    ThemeMode tema = ThemeMode.system,
    String lingua = 'Default',
    String daltonia = 'Nessuna',
    double contrasto = 50,
    double dimensioneTesto = 1.2,
  }) : _tema = tema,
       _lingua = lingua,
       _daltonia = daltonia,
       _contrasto = contrasto,
       _dimensioneTesto = dimensioneTesto;

  ThemeMode get tema => _tema;
  set tema(ThemeMode valore) {
    _tema = valore;
    notifyListeners();
  }

  String get lingua => _lingua;
  set lingua(String valore) {
    _lingua = valore;
    notifyListeners();
  }

  String get daltonia => _daltonia;
  set daltonia(String valore) {
    _daltonia = valore;
    notifyListeners();
  }

  double get contrasto => _contrasto;
  set contrasto(double valore) {
    _contrasto = valore;
    notifyListeners();
  }

  double get dimensioneTesto => _dimensioneTesto;
  set dimensioneTesto(double valore) {
    _dimensioneTesto = valore;
    notifyListeners();
  }

  // Copia le impostazioni e avvisa Flutter una sola volta.
  void aggiornaDa(Impostazioni altra) {
    _tema = altra.tema;
    _lingua = altra.lingua;
    _daltonia = altra.daltonia;
    _contrasto = altra.contrasto;
    _dimensioneTesto = altra.dimensioneTesto;

    notifyListeners();
  }

  static Future<Impostazioni> caricaImpostazioni() async {
    List<Map<String, dynamic>> dati = await DBManager.leggiImpostazioni();

    if (dati.isEmpty) {
      return Impostazioni();
    }

    final riga = dati.first;

    return Impostazioni(
      tema: ThemeMode.values.firstWhere(
        (t) => t.name == riga['tema'],
        orElse: () => ThemeMode.system,
      ),
      lingua: riga['lingua'],
      daltonia: riga['daltonia'],
      contrasto: (riga['contrasto'] as num).toDouble(),
      dimensioneTesto: (riga['dimensioneTesto'] as num?)?.toDouble() ?? 1.2,
    );
  }

  Future<void> aggiornaImpostazioni() async {
    await DBManager.salvaImpostazioni({
      'id': 1,
      'tema': tema.name,
      'lingua': lingua,
      'daltonia': daltonia,
      'contrasto': contrasto.round(),
      'dimensioneTesto': dimensioneTesto,
    });

    await DBManager.stampaImpostazioni();
  }
}

//impostazioni globali da usare per tutte le pagine
late Impostazioni impostazioniGlobali;
