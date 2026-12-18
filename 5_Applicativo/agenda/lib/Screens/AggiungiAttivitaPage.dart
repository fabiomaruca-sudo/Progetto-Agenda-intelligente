//package di flutter e dart
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

//models
import 'package:agenda/Models/Attivita.dart';
import 'package:agenda/Models/AttivitaController.dart';

//servizi
import 'package:agenda/Services/AiManager.dart';
import 'package:agenda/Services/InputVocale.dart';

//widgets
import 'package:agenda/Widgets/Errore.dart';
import 'package:agenda/Widgets/BottoneSalva.dart';
import 'package:agenda/Widgets/NavBar.dart';
import 'package:agenda/Widgets/BottoneMicrofono.dart';

class AggiungiAttivitaPage extends StatefulWidget {
  final Attivita attivita;

  const AggiungiAttivitaPage({super.key, required this.attivita});

  @override
  State<AggiungiAttivitaPage> createState() => _AggiungiAttivitaPageState();
}

class _AggiungiAttivitaPageState extends State<AggiungiAttivitaPage>
    with SingleTickerProviderStateMixin {
  Attivita get attivita => widget.attivita;

  late final TextEditingController titoloController;
  late final TextEditingController descrizioneController;
  late final TextEditingController luogoController;
  late final TextEditingController dataController;
  late final TextEditingController durataController;

  late final AiManager aiService;
  late final AnimationController _puntiController;

  final InputVocale _inputVocale = InputVocale();

  String coloreSelezionato = '';

  bool _ascoltoAttivo = false;
  bool _inviato = false;

  String testoRiconosciuto = '';

  final Map<String, List<String>> errori = {
    'titolo': [],
    'descrizione': [],
    'luogo': [],
    'data': [],
    'durata': [],
  };

  Future<void> eliminaAttivita() async {

    await attivita.elimina();

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  @override
  void initState() {
    super.initState();

    aiService = AiManager(dotenv.env['GROQ_API_KEY'] ?? '');

    _puntiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    coloreSelezionato = attivita.colore;

    titoloController = TextEditingController(text: attivita.titolo);
    descrizioneController = TextEditingController(text: attivita.descrizione);
    luogoController = TextEditingController(text: attivita.luogo);

    dataController = TextEditingController(
      text: DateFormat('yyyy-MM-dd HH:mm').format(attivita.data),
    );

    durataController = TextEditingController(text: '${attivita.durata}');

    for (var lista in errori.values) {
      lista.clear();
    }
  }

  // INPUT VOCALE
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

    if (testo != null && testo.trim().isNotEmpty && !_inviato) {
      _inviato = true;
      inviaAdApertus();
    }
  }

  // INVIO ALL'AI
  Future<void> inviaAdApertus() async {
    if (testoRiconosciuto.trim().isEmpty) return;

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

  // DISPOSE
  @override
  void dispose() {
    _inputVocale.ferma();

    titoloController.dispose();
    descrizioneController.dispose();
    luogoController.dispose();
    dataController.dispose();
    durataController.dispose();

    _puntiController.dispose();

    super.dispose();
  }

  // SALVATAGGIO
  Future<void> salvaModifiche() async {
    for (var lista in errori.values) {
      lista.clear();
    }

    String? titolo = AttivitaController.controllaTitolo(titoloController.text);

    String? descrizione = AttivitaController.controllaDescrizione(
      descrizioneController.text,
    );

    String? luogo = AttivitaController.controllaLuogo(luogoController.text);

    String? data = AttivitaController.controllaData(dataController.text);

    String? durata = AttivitaController.controllaDurata(durataController.text);

    if (titolo != null) errori['titolo']!.add(titolo);
    if (descrizione != null) errori['descrizione']!.add(descrizione);
    if (luogo != null) errori['luogo']!.add(luogo);
    if (data != null) errori['data']!.add(data);
    if (durata != null) errori['durata']!.add(durata);

    if (errori.values.any((lista) => lista.isNotEmpty)) {
      setState(() {});
      return;
    }

    attivita.titolo = titoloController.text.trim();
    attivita.descrizione = descrizioneController.text;
    attivita.luogo = luogoController.text;

    attivita.data = DateFormat('yyyy-MM-dd HH:mm')
        .parseStrict(dataController.text);

    attivita.durata = int.tryParse(durataController.text) ?? 0;

    attivita.colore = coloreSelezionato;

    await attivita.salva();

    Attivita.sort();

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  // BUILD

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
                    // TITOLO
                    Text(
                      'Aggiungi attività',
                      style: tema.textTheme.titleLarge?.copyWith(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'Inserisci le informazioni del tuo evento',
                      style: tema.textTheme.bodySmall?.copyWith(fontSize: 12),
                    ),

                    const SizedBox(height: 20),

                    // FORM
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colori.surface,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: colori.outlineVariant),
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
                            placeholder: 'Titolo',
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
                            placeholder: 'Descrizione',
                            height: 85,
                            maxLength: 150,
                          ),

                          mostraErrori(errori['descrizione']!),

                          const SizedBox(height: 18),

                          _label('Luogo', '${luogoController.text.length}/100'),

                          _field(
                            luogoController,
                            placeholder: 'Luogo',
                            maxLength: 100,
                          ),

                          mostraErrori(errori['luogo']!),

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
                            placeholder: 'Durata (opzionale)',
                          ),

                          mostraErrori(errori['durata']!),

                          const SizedBox(height: 20),

                          _label('Colore attività'),

                          const SizedBox(height: 12),

                          Row(
                            children: [
                              _color(attivita.colore),
                              _color('#6C63C7'),
                              _color('#4C9A85'),
                              _color('#E2A64A'),
                              _color('#5C83B7'),
                              _color('#555555'),
                              _color('#D96B65'),
                            ],
                          ),

                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: BottoneSalva(onPressed: salvaModifiche),
                              ),
                              const SizedBox(width: 10),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // MICROFONO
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
    final tema = Theme.of(context);
    final colori = tema.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              testo,
              style: tema.textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: colori.onSurface,
              ),
            ),
          ),

          if (limite != null)
            Text(
              limite,
              style: tema.textTheme.bodySmall?.copyWith(fontSize: 10),
            ),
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
    final tema = Theme.of(context);
    final colori = tema.colorScheme;

    return SizedBox(
      height: height,
      child: TextField(
        controller: controller,

        cursorColor: colori.primary,

        inputFormatters: [
          if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
        ],

        onChanged: (valore) {
          setState(() {});
        },

        maxLines: height > 43 ? null : 1,
        expands: height > 43,

        decoration: InputDecoration(hintText: placeholder),

        style: TextStyle(fontSize: 12, color: colori.onSurface),
      ),
    );
  }

  // COLORE
  Widget _color(String hex) {
    final bool selezionato = coloreSelezionato == hex;
    final colori = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        setState(() {
          coloreSelezionato = hex;
        });
      },

      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Container(
          width: 27,
          height: 27,
          decoration: BoxDecoration(
            color: Color(int.parse(hex.replaceFirst('#', '0xFF'))),
            shape: BoxShape.circle,
            border: selezionato
                ? Border.all(color: colori.onSurface, width: 2)
                : null,
          ),
        ),
      ),
    );
  }
}
