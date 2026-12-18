//package di flutter e dart
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/intl.dart';

//modelli
import 'package:agenda/Models/Attivita.dart';
import 'package:agenda/Models/AttivitaController.dart';

//servizi
import 'package:flutter/services.dart';
import 'package:agenda/Services/AiManager.dart';
import 'package:agenda/Services/InputVocale.dart';

//widgets
import 'package:agenda/Widgets/Errore.dart';
import 'package:agenda/Widgets/BottoneSalva.dart';
import 'package:agenda/Widgets/NavBar.dart';
import 'package:agenda/Widgets/BottoneMicrofono.dart';
import 'package:agenda/Widgets/SelettoreColore.dart';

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

  late final AiManager aiService;

  Future<void> eliminaAttivita() async {
    // Elimina l'attività dal database e dalla lista
    await attivita.elimina();

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  Map<String, List<String>> errori = {
    'titolo': [],
    'descrizione': [],
    'luogo': [],
    'data': [],
    'durata': [],
  };

  late final AnimationController _puntiController;

  final InputVocale _inputVocale = InputVocale();

  bool _ascoltoAttivo = false;
  String testoRiconosciuto = '';

  bool _inviato = false;

  Future<void> inputVocale() async {
    if (_ascoltoAttivo) {
      await _inputVocale.ferma();
      return;
    }

    setState(() {
      testoRiconosciuto = '';
      _inviato = false;
      _ascoltoAttivo = true;
    });

    _puntiController.repeat();

    final testo = await _inputVocale.ascolta(
      onStato: (ascolto) {
        if (!mounted) return;

        setState(() {
          _ascoltoAttivo = ascolto;
        });

        if (!ascolto) {
          _puntiController.stop();
          _puntiController.reset();
        }
      },
    );

    if (!mounted) return;

    setState(() {
      testoRiconosciuto = testo ?? '';
    });

    if (testo != null && testo.isNotEmpty && !_inviato) {
      _inviato = true;
      inviaAdApertus();
    }
  }

  Future<void> inviaAdApertus() async {
    final risultato = await aiService.invia(testoRiconosciuto);

    if (!mounted) return;

    final dati = aiService.elaboraRisposta(risultato);

    if (dati == null) return;

    setState(() {
      if (dati['titolo'] != null) {
        titoloController.text = dati['titolo'].toString();
      }

      if (dati['descrizione'] != null) {
        descrizioneController.text = dati['descrizione'].toString();
      }

      if (dati['luogo'] != null) {
        luogoController.text = dati['luogo'].toString();
      }

      if (dati['data'] != null) {
        dataController.text = dati['data'].toString();
      }

      if (dati['durata'] != null) {
        durataController.text = dati['durata'].toString();
      }
    });
  }

  @override
  void initState() {
    super.initState();

    coloreSelezionato = attivita.colore;

    aiService = AiManager(dotenv.env['GROQ_API_KEY'] ?? '');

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

  Future<void> salvaModifiche() async {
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

    await attivita.salva();

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colori = tema.colorScheme;

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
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
                    Text(
                      'Modifica attività',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        color: colori.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Modifica le informazioni del tuo evento',
                      style: TextStyle(
                        fontSize: 12,
                        color: tema.textTheme.bodySmall?.color,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // FORM
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colori.surface,
                        border: Border.all(color: colori.outlineVariant),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label(
                            'Titolo',
                            '${titoloController.text.length}/50',
                          ),
                          _field(
                            context,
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
                            context,
                            descrizioneController,
                            placeholder: "Descrizione",
                            height: 85,
                            maxLength: 150,
                          ),
                          mostraErrori(errori['descrizione']!),

                          const SizedBox(height: 18),

                          _label('Luogo', '${luogoController.text.length}/100'),
                          _field(
                            context,
                            luogoController,
                            placeholder: "Luogo",
                            maxLength: 100,
                          ),

                          const SizedBox(height: 18),

                          _label('Data e ora di inizio'),
                          _field(
                            context,
                            dataController,
                            placeholder:
                                "Inizio dell'attività (almeno il giorno)",
                          ),
                          mostraErrori(errori['data']!),

                          const SizedBox(height: 18),

                          _label('Durata'),
                          _field(
                            context,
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

                          Row(
                            children: [
                              Expanded(
                                child: BottoneSalva(onPressed: salvaModifiche),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                height: 45,
                                width: 65,
                                child: ElevatedButton(
                                  onPressed: eliminaAttivita,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colori.error,
                                    foregroundColor: colori.onError,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // MICROFONO
                    const SizedBox(height: 16),

                    Microfono(onTap: inputVocale, animazione: _puntiController),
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
    final colori = Theme.of(context).colorScheme;
    final testoSecondario = Theme.of(context).textTheme.bodySmall?.color;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              testo,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: colori.onSurface,
              ),
            ),
          ),
          if (limite != null)
            Text(
              limite,
              style: TextStyle(fontSize: 10, color: testoSecondario),
            ),
        ],
      ),
    );
  }

  // CAMPO GRAFICO
  Widget _field(
    BuildContext context,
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
          hintStyle: TextStyle(
            fontSize: 12,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ),

        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}
