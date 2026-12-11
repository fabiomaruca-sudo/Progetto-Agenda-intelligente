import 'dart:async';

import 'package:agenda/Models/Voce.dart' as voce;

class InputVocale {
  Completer<String?>? _completer;
  String _testo = '';

  void Function(bool)? _onStato;

  Future<String?> ascolta({void Function(bool ascolto)? onStato}) async {
    // Evita di avviare due ascolti contemporaneamente
    if (_completer != null) return null;

    _testo = '';
    _onStato = onStato;
    _completer = Completer<String?>();

    final completer = _completer!;

    try {
      final disponibile = await voce.ascoltaVoce(
        onStatus: (status) {
          if (status == 'listening') {
            _onStato?.call(true);
          }

          if (status == 'notListening' || status == 'done') {
            _termina();
          }
        },
        onTesto: (testo) {
          _testo = testo;
        },
        onErrore: (errore) {
          print('ERRORE MICROFONO: $errore');
          _termina();
        },
      );

      if (!disponibile) {
        _termina();
      }
    } catch (e) {
      print('ERRORE INPUT VOCALE: $e');
      _termina();
    }

    return completer.future;
  }

  void _termina() {
    _onStato?.call(false);

    if (_completer != null && !_completer!.isCompleted) {
      _completer!.complete(_testo.trim().isEmpty ? null : _testo);
    }

    _completer = null;
    _onStato = null;
  }

  Future<void> ferma() async {
    await voce.fermaVoce();

    // Completa comunque l'ascolto anche se Android
    // non comunica correttamente il cambio di stato.
    _termina();
  }
}
