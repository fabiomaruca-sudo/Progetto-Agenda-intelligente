import 'package:flutter/material.dart';
import 'package:agenda/Services/DBManager.dart';

class Impostazioni {
  ThemeMode tema;
  String lingua;
  String daltonia;
  double contrasto;
  double grandezzaTesto;

  Impostazioni({
    this.tema = ThemeMode.system,
    this.lingua = 'Default',
    this.daltonia = 'Nessuna',
    this.contrasto = 50,
    this.grandezzaTesto = 1.2,
  });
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
    );
  }

  Future<void> aggiornaImpostazioni() async {
    await DBManager.salvaImpostazioni({
      'id': 1,
      'tema': tema.name,
      'lingua': lingua,
      'daltonia': daltonia,
      'contrasto': contrasto.round(),
      'dimensioneTesto': grandezzaTesto,
    });

    await DBManager.stampaImpostazioni();
  }
}
