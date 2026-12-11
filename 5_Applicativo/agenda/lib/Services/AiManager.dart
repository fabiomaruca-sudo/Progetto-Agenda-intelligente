import 'dart:convert';

import 'package:http/http.dart' as http;

class AiManager {
  static const String _baseUrl =
      'https://api.groq.com/openai/v1/chat/completions';

  static const String _modello = 'openai/gpt-oss-120b';

  final String apiKey;

  AiManager(this.apiKey);

  // INVIA IL TESTO ALL'AI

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
Sei l'assistente di un'agenda.

Oggi è ${DateTime.now()}.

Ricevi una frase e devi estrarre le informazioni di un'attività.

Rispondi esclusivamente con un oggetto JSON valido.

Il JSON deve contenere SEMPRE questi cinque campi:
- titolo
- descrizione
- luogo
- data
- durata

Regole:
1. Se un'informazione non è menzionata, restituisci null.
2. Non inventare informazioni mancanti.
3. La data deve avere il formato yyyy-MM-dd HH:mm.
4. Se viene indicato solo il giorno, usa 00:00 come orario.
5. La durata deve essere un numero intero in minuti.
6. Converti ore, giorni e settimane in minuti.
7. Non aggiungere spiegazioni o testo fuori dal JSON.

Esempio:
{
  "titolo": "Pizza con gli amici",
  "descrizione": null,
  "luogo": null,
  "data": "2026-12-09 00:00",
  "durata": 60
}
''',
            },
            {'role': 'user', 'content': stringa},
          ],
          'temperature': 0,
          'max_tokens': 500,
          'response_format': {'type': 'json_object'},
        }),
      );

      if (risposta.statusCode != 200) {
        print('ERRORE API: ${risposta.statusCode} ${risposta.body}');
        return null;
      }

      final dati = jsonDecode(utf8.decode(risposta.bodyBytes));
      final contenuto = dati['choices'][0]['message']['content'];

      return contenuto;
    } catch (e) {
      print('ERRORE AI: $e');
      return null;
    }
  }

  // CONVERTE LA RISPOSTA JSON IN UNA MAPPA
  Map<String, dynamic>? elaboraRisposta(String? risposta) {
    if (risposta == null || risposta.trim().isEmpty) {
      return null;
    }

    final pulito = risposta
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    try {
      return jsonDecode(pulito) as Map<String, dynamic>;
    } catch (e) {
      print('JSON NON VALIDO: $e');
      return null;
    }
  }
}
