import 'package:speech_to_text/speech_to_text.dart';

final SpeechToText speech = SpeechToText();

Future<void> ascolta({
  required Function(String) onTesto,
  required Function(String) onStatus,
}) async {
  bool disponibile = await speech.initialize(onStatus: onStatus);

  if (disponibile) {
    speech.listen(
      onResult: (result) {
        onTesto(result.recognizedWords);
      },
      listenOptions: SpeechListenOptions(localeId: 'it_IT'),
    );
  }
}

Future<void> ferma() async {
  await speech.stop();
}
