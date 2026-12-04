import 'dart:convert';

import 'package:http/http.dart' as http;

class AiService {
  static const String _baseUrl =
      'https://api.groq.com/openai/v1/chat/completions';

  static const String _modello = 'openai/gpt-oss-120b';

  final String apiKey;

  AiService(this.apiKey);

  Future<String?> invia(String stringa) async {
    try {
      final risposta = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': _modello,
          'messages': [
            {
              'role': 'system',
              'content':
                  '''
Sei l'assistente di un'agenda. Oggi è ${DateTime.now()}.
Ricevi una frase dettata a voce e devi estrarre le modifiche a un'attività.
Rispondi SOLO con un JSON con questi campi (null se non menzionati):
titolo, descrizione, luogo, data (formato yyyy-MM-dd HH:mm), durata (minuti).
''',
            },
            {'role': 'user', 'content': stringa},
          ],
          'temperature': 0,
          'max_tokens': 300,
        }),
      );
      print('STATUS CODE: ${risposta.statusCode}');
      print('BODY: ${risposta.body}');

      if (risposta.statusCode != 200) {
        print('ERRORE API: ${risposta.statusCode} ${risposta.body}');
        return null;
      }

      final dati = jsonDecode(utf8.decode(risposta.bodyBytes));
      final contenuto = dati['choices'][0]['message']['content'];

      print('CONTENUTO AI: $contenuto');

      return contenuto;
    } catch (e) {
      print('ERRORE: $e');
      return null;
    }
  }
}
