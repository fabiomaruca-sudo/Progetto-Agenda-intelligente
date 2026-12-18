//package di flutter e dart
import 'package:flutter/material.dart';

/// Stile esclusivo di CalendarioPage.
/// I colori arrivano dal ColorScheme del tema generale (Theme.dart).
class CalendarioTema {
  // ---------- SPAZIATURE ----------
  static const EdgeInsets paddingPagina = EdgeInsets.all(12);
  static const EdgeInsets paddingSelettore = EdgeInsets.symmetric(
    horizontal: 8,
  );
  static const EdgeInsets paddingCella = EdgeInsets.all(4);

  // ---------- DIMENSIONI ----------
  static const double percentualeCella = 0.09; // 9% dell'altezza dello schermo
  static const double altezzaCellaMin = 40;
  static const double altezzaCellaMax = 110;

  static double altezzaCella(BuildContext context) {
    final altezzaSchermo = MediaQuery.of(context).size.height;
    return (altezzaSchermo * percentualeCella)
        .clamp(altezzaCellaMin, altezzaCellaMax)
        .toDouble();
  }

  static const double altezzaSelettore = 60;
  static const double spaziaturaCelle = 4;

  // ---------- INDICATORI ATTIVITÀ ----------
  static const int maxIndicatori = 3;
  static const double larghezzaIndicatore = 25;
  static const double altezzaIndicatore = 4;
  static const double raggioIndicatore = 5;

  // ---------- OPACITÀ ----------
  static const double opacitaSecondario = 0.55;

  // ---------- STILI TESTO ----------
  static TextStyle titolo(ColorScheme c) =>
      TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: c.onSurface);

  static TextStyle giornoSettimana(ColorScheme c) =>
      TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: c.onSurface);

  /// [delMeseCorrente] false = giorno di un altro mese (più chiaro)
  static TextStyle numeroGiorno(
    ColorScheme c, {
    required bool delMeseCorrente,
  }) => TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: delMeseCorrente
        ? c.onSurface
        : c.onSurface.withValues(alpha: opacitaSecondario),
  );

  static TextStyle altreAttivita(ColorScheme c) =>
      TextStyle(fontSize: 8, color: c.onSurface);

  // ---------- COLORI ICONE ----------
  static Color iconaFreccia(ColorScheme c) =>
      c.onSurface.withValues(alpha: opacitaSecondario);

  // ---------- DECORAZIONI ----------
  static BoxDecoration selettore(ColorScheme c) => BoxDecoration(
    color: c.surface,
    border: Border.all(color: c.outline),
  );

  static BoxDecoration cella(ColorScheme c, {required bool selezionata}) =>
      BoxDecoration(
        color: c.surface,
        border: Border.all(
          color: selezionata
              ? c.onSurface.withValues(alpha: opacitaSecondario)
              : c.outlineVariant,
          width: selezionata ? 1.2 : 0.7,
        ),
      );
}
