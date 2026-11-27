import 'package:flutter/material.dart';

/// Tema scelto dall'utente. Globale: lo vedono tutte le pagine.
final ValueNotifier<ThemeMode> temaSelezionato = ValueNotifier(
  ThemeMode.system,
);
