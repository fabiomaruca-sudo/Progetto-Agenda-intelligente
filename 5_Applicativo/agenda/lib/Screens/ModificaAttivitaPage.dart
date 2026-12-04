import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:agenda/Models/Attivita.dart';
import 'package:agenda/Models/Voce.dart';
import 'package:agenda/Models/AttivitaController.dart';
import 'package:agenda/Widgets/Errore.dart';
import 'package:agenda/Widgets/BottoneSalva.dart';
import 'package:agenda/Widgets/NavBar.dart';
import 'package:agenda/Widgets/PuntiAnimati.dart';
import 'package:agenda/Widgets/SelettoreColore.dart';
import 'package:flutter/services.dart';
import 'package:agenda/Services/Ai.dart';

class ModificaAttivitaPage extends StatefulWidget {
  final Attivita attivita;

  ModificaAttivitaPage({super.key, required this.attivita});

  @override
  State<ModificaAttivitaPage> createState() => _ModificaAttivitaPageState();
}

class _ModificaAttivitaPageState extends State<ModificaAttivitaPage>
    with SingleTickerProviderStateMixin {
  Attivita get attivita => widget.attivita;
  String coloreSelezionato = '';

  late final TextEditingController titoloController;
  late final TextEditingController descrizioneController;
  late final TextEditingController luogoController;
  late final TextEditingController dataController;
  late final TextEditingController durataController;

  late final AiService aiService;

  static const Color bg = Color(0xFFF7F7F7);
  static const Color textDark = Color(0xFF1C1C28);
  static const Color textGrey = Color(0xFF9E9E9E);
  static const Color greyBox = Color(0xFFEFEFEF);
  static const Color purple = Color(0xFF66518D);

  Map<String, List<String>> errori = {
    'titolo': [],
    'descrizione': [],
    'luogo': [],
    'data': [],
    'durata': [],
  };

  late final AnimationController _puntiController;

  String testoRiconosciuto = '';
  String jsonAI = '';

  bool _inviato = false;

  Future<void> inputVocale() async {
    if (!speech.isListening) {
      setState(() => testoRiconosciuto = '');
      _inviato = false;
      await ascolta(
        onStatus: (status) {
          print('STATUS: $status | isListening: ${speech.isListening}');
          if (!mounted) return;
          setState(() {});
          if (speech.isListening) {
            _puntiController.repeat();
          } else {
            _puntiController.stop();
            _puntiController.reset();
          }

          // invia una sola volta, a fine ascolto
          if (status == 'done' && !_inviato && testoRiconosciuto.isNotEmpty) {
            _inviato = true;
            inviaAdApertus();
          }
        },
        onTesto: (t) {
          print('TESTO: $t');
          setState(() => testoRiconosciuto = t);
        },
      );
    } else {
      await ferma(); // l'invio lo gestisce onStatus
    }
  }

  void applicaRisposta(String? risposta) {
    if (risposta == null || risposta.trim().isEmpty) {
      print('Nessuna risposta ricevuta dall’AI');
      return;
    }

    // il modello a volte aggiunge ```json ... ```
    final pulito = risposta
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    try {
      final m = jsonDecode(pulito) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        if (m['titolo'] != null) titoloController.text = m['titolo'].toString();
        if (m['descrizione'] != null)
          descrizioneController.text = m['descrizione'].toString();
        if (m['luogo'] != null) luogoController.text = m['luogo'].toString();
        if (m['data'] != null) dataController.text = m['data'].toString();
        if (m['durata'] != null) durataController.text = m['durata'].toString();
      });
    } catch (e) {
      print('JSON NON VALIDO: $e');
    }
  }

  Future<void> inviaAdApertus() async {
    print('INVIO ALLA AI: $testoRiconosciuto');

    final risultato = await aiService.invia(testoRiconosciuto);

    print('RISULTATO RICEVUTO: $risultato');

    if (!mounted) return;

    setState(() {
      jsonAI = risultato ?? '';
    });

    applicaRisposta(jsonAI);
  }

  @override
  void initState() {
    super.initState();

    coloreSelezionato = attivita.colore;

    print('GROQ_API_KEY: ${dotenv.env['GROQ_API_KEY'] ?? ''}');
    aiService = AiService(dotenv.env['GROQ_API_KEY'] ?? '');

    _puntiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    titoloController = TextEditingController(text: attivita.titolo);
    descrizioneController = TextEditingController(text: attivita.descrizione);
    luogoController = TextEditingController(text: attivita.luogo);
    dataController = TextEditingController(
      text: "${DateFormat('yyyy-MM-dd HH:mm').format(attivita.data)}",
    ); //ritorno il formato che voglio
    durataController = TextEditingController(text: '${attivita.durata}');

    //svuota tutti gli errori all'avvio della pagina
    for (var lista in errori.values) {
      lista.clear();
    }
  }

  @override
  void dispose() {
    titoloController.dispose();
    descrizioneController.dispose();
    luogoController.dispose();
    dataController.dispose();
    durataController.dispose();
    _puntiController.dispose();
    super.dispose();
  }

  void salvaModifiche() {
    // Svuota gli errori precedenti
    for (var lista in errori.values) {
      lista.clear();
    }

    // Validazione
    String? titolo = AttivitaController.controllaTitolo(titoloController.text);
    String? descrizione = AttivitaController.controllaDescrizione(
      descrizioneController.text,
    );
    String? luogo = AttivitaController.controllaLuogo(luogoController.text);
    String? data = AttivitaController.controllaData(dataController.text);
    String? durata = AttivitaController.controllaDurata(durataController.text);

    // Aggiunge gli errori alla Map
    if (titolo != null) errori['titolo']!.add(titolo);
    if (descrizione != null) errori['descrizione']!.add(descrizione);
    if (luogo != null) errori['luogo']!.add(luogo);
    if (data != null) errori['data']!.add(data);
    if (durata != null) errori['durata']!.add(durata);

    // Se ci sono errori, aggiorna la grafica e interrompe
    if (errori.values.any((lista) => lista.isNotEmpty)) {
      setState(() {});
      return;
    }

    // Aggiorna l'attività
    attivita.titolo = titoloController.text.trim();
    attivita.descrizione = descrizioneController.text;
    attivita.luogo = luogoController.text;
    attivita.data = DateFormat('yyyy-MM-dd HH:mm')
        .parseStrict(dataController.text);
    attivita.durata = int.tryParse(durataController.text) ?? 0;
    attivita.colore = coloreSelezionato;

    Attivita.sort();
    // Torna alla pagina precedente
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // HEADER
                    const Text(
                      'Modifica attività',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Modifica le informazioni del tuo evento',
                      style: TextStyle(fontSize: 12, color: textGrey),
                    ),

                    const SizedBox(height: 20),

                    // FORM
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFEAEAEA)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label(
                            'Titolo',
                            '${titoloController.text.length}/50',
                          ),
                          _field(
                            titoloController,
                            placeholder: "Titolo",
                            maxLength: 50,
                          ),
                          mostraErrori(errori['titolo']!),

                          const SizedBox(height: 18),

                          _label(
                            'Descrizione',
                            '${descrizioneController.text.length}/150',
                          ),
                          _field(
                            descrizioneController,
                            placeholder: "Descrizione",
                            height: 85,
                            maxLength: 150,
                          ),
                          mostraErrori(errori['descrizione']!),

                          const SizedBox(height: 18),

                          _label('Luogo', '${luogoController.text.length}/100'),
                          _field(
                            luogoController,
                            placeholder: "Luogo",
                            maxLength: 100,
                          ),

                          const SizedBox(height: 18),

                          _label('Data e ora di inizio'),
                          _field(
                            dataController,
                            placeholder:
                                "Inizio dell'attività (almeno il giorno)",
                          ),
                          mostraErrori(errori['data']!),

                          const SizedBox(height: 18),

                          _label('Durata'),
                          _field(
                            durataController,
                            placeholder: "Durata (opzionale)",
                          ),
                          mostraErrori(errori['durata']!),

                          const SizedBox(height: 20),

                          _label('Colore attività'),
                          const SizedBox(height: 12),

                          SelettoreColore(
                            coloreSelezionato: coloreSelezionato,
                            onChanged: (colore) {
                              setState(() {
                                coloreSelezionato = colore;
                              });
                            },
                          ),

                          const SizedBox(height: 12),

                          BottoneSalva(onPressed: salvaModifiche),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // WHISPER
                    GestureDetector(
                      onTap: inputVocale,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: speech.isListening ? purple : Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: speech.isListening
                                ? purple
                                : const Color(0xFFEAEAEA),
                          ),
                        ),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: speech.isListening
                                    ? Colors.white.withValues(alpha: 0.2)
                                    : const Color(0xFFF0EAF8),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                speech.isListening ? Icons.mic : Icons.mic_none,
                                color: speech.isListening
                                    ? Colors.white
                                    : purple,
                                size: 25,
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: speech.isListening
                                  ? Row(
                                      children: [
                                        const Text(
                                          'Sto ascoltando',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        PuntiAnimati(
                                          animazione: _puntiController,
                                        ),
                                      ],
                                    )
                                  : const Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Parla per modificare',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: textDark,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'Descrivi le modifiche a voce',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: textGrey,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const BottomBar(selezionata: VoceNav.attivita),
          ],
        ),
      ),
    );
  }

  // LABEL
  Widget _label(String testo, [String? limite]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              testo,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: textDark,
              ),
            ),
          ),
          if (limite != null)
            Text(limite, style: const TextStyle(fontSize: 10, color: textGrey)),
        ],
      ),
    );
  }

  // CAMPO GRAFICO
  Widget _field(
    TextEditingController controller, {
    String? placeholder,
    double height = 43,
    int? maxLength,
  }) {
    return SizedBox(
      height: height,
      child: TextField(
        controller: controller,

        // Limite massimo di caratteri
        inputFormatters: [
          if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
        ],

        onChanged: (valore) {
          setState(() {});
        },

        maxLines: height > 43 ? null : 1,
        expands: height > 43,

        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: const TextStyle(fontSize: 12, color: Color(0xFFAAAAAA)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFFE2E2E2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFFE2E2E2)),
          ),
        ),

        style: const TextStyle(fontSize: 12, color: textDark),
      ),
    );
  }
}
