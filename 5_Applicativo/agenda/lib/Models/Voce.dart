import 'package:speech_to_text/speech_to_text.dart';

final SpeechToText speech = SpeechToText();

Future<bool> ascoltaVoce({
  required Function(String) onTesto,
  required Function(String) onStatus,
  required Function(String) onErrore,
}) async {
  final disponibile = await speech.initialize(
    onStatus: onStatus,
    onError: (errore) {
      onErrore(errore.errorMsg);
    },
  );

  if (!disponibile) return false;

  await speech.listen(
    onResult: (result) {
      onTesto(result.recognizedWords);
    },
    listenOptions: SpeechListenOptions(localeId: 'it_IT'),
  );

  return true;
}

Future<void> fermaVoce() async {
  await speech.stop();
}
