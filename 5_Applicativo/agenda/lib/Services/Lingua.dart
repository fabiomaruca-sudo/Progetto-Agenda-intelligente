//package di flutter e dart
import 'package:flutter/material.dart';

/// Lingua scelta dall'utente. Globale: la vedono tutte le pagine.
final ValueNotifier<Locale?> linguaSelezionata = ValueNotifier(
  null,
);