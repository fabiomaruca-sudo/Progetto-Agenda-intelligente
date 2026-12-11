import 'package:flutter/material.dart';
//Pagine
import 'package:agenda/Screens/ModificaAttivitaPage.dart';
import 'package:agenda/Screens/AggiungiAttivitaPage.dart';
import 'package:agenda/Screens/CalendarioPage.dart';
//Widgets riutilizzabili
import 'package:agenda/Widgets/NavBar.dart';
//Modelli
import 'package:agenda/Models/DataGiorno.dart';
import 'package:agenda/Models/Attivita.dart';

void main() {
  Attivita.caricaDati();
  Attivita.sort();

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AttivitaGiornoPage(date: DataGiorno.oggi()),
    ),
  );
}

class AttivitaGiornoPage extends StatefulWidget {
  final DataGiorno date;

  const AttivitaGiornoPage({super.key, required this.date});

  @override
  State<AttivitaGiornoPage> createState() => _AttivitaGiornoPageState();
}

class _AttivitaGiornoPageState extends State<AttivitaGiornoPage> {
  double spostamentoSwipe = 0;
  late DateTime dataSelezionata;
  late List<Attivita> attivitaGiorno = Attivita.attivitaInGiorno(
    widget.date.data,
  );

  @override
  void initState() {
    super.initState();

    dataSelezionata = widget.date.data;

    attivitaGiorno = Attivita.attivitaInGiorno(dataSelezionata);
  }

  void cambiaGiorno(int giorni) {
    setState(() {
      dataSelezionata = dataSelezionata.add(Duration(days: giorni));

      attivitaGiorno = Attivita.attivitaInGiorno(dataSelezionata);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colori = Theme.of(context).colorScheme;

    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        spostamentoSwipe += details.delta.dx;
      },

      onHorizontalDragEnd: (details) {
        if (spostamentoSwipe > 100) {
          cambiaGiorno(-1);
        } else if (spostamentoSwipe < -100) {
          cambiaGiorno(1);
        }

        spostamentoSwipe = 0;
      },

      onHorizontalDragCancel: () {
        spostamentoSwipe = 0;
      },

      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context, DataGiorno(dataSelezionata)),
                      const SizedBox(height: 16),
                      _buildDateCard(
                        DataGiorno(dataSelezionata),
                        attivitaGiorno.length,
                      ),
                      const SizedBox(height: 24),

                      Text(
                        'Attività',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: colori.onSurface,
                        ),
                      ),

                      const SizedBox(height: 12),

                      for (final attivita in attivitaGiorno)
                        ActivityCard(
                          attivita: attivita,
                          onModifica: () {
                            setState(() {
                              attivitaGiorno = Attivita.attivitaInGiorno(
                                dataSelezionata,
                              );
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ),

              _buildFooterActions(context),
            ],
          ),
        ),
        bottomNavigationBar: const BottomBar(selezionata: VoceNav.attivita),
      ),
    );
  }

  // Titolo + sottotitolo + pulsante calendario
  Widget _buildHeader(BuildContext context, DataGiorno date) {
    final colori = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${date.nomeMese} ${date.data.year}",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: colori.onSurface,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                'Visualizza eventi · giorno',
                style: TextStyle(
                  fontSize: 12,
                  color: colori.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),

        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: colori.primary.withValues(alpha: 0.10),
            shape: BoxShape.circle,
          ),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CalendarioPage(date: date),
                ),
              );
            },
            child: Icon(
              Icons.keyboard_arrow_down,
              size: 18,
              color: colori.primary,
            ),
          ),
        ),
      ],
    );
  }

  // Card con giorno, data e badge eventi
  Widget _buildDateCard(DataGiorno date, int numEventi) {
    final colori = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colori.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: colori.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date.nomeGiorno,
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.5,
                    color: colori.onSurface.withValues(alpha: 0.55),
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  date.dataEstesa,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colori.onSurface,
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: colori.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '$numEventi eventi',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: colori.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // "vedi settimana" + pulsante +
  Widget _buildFooterActions(BuildContext context) {
    final colori = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colori.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'vedi settimana',
              style: TextStyle(fontSize: 13, color: colori.onSurface),
            ),
          ),

          const Spacer(),

          IconButton(
            onPressed: () async {
              final risultato = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (context) => AggiungiAttivitaPage(
                    attivita: Attivita(
                      titolo: '',
                      data: widget.date.data,
                      descrizione: '',
                      luogo: '',
                      durata: 0,
                      colore: '#2196F3',
                    ),
                  ),
                ),
              );

              if (risultato == true && mounted) {
                setState(() {
                  attivitaGiorno = Attivita.attivitaInGiorno(widget.date.data);
                });
              }
            },
            icon: Icon(Icons.add, size: 28, color: colori.onSurface),
          ),
        ],
      ),
    );
  }
}

// Card della singola attività
class ActivityCard extends StatefulWidget {
  final Attivita attivita;
  final VoidCallback onModifica;

  const ActivityCard({
    super.key,
    required this.attivita,
    required this.onModifica,
  });

  @override
  State<ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends State<ActivityCard> {
  bool _espansa = false;

  @override
  Widget build(BuildContext context) {
    final colori = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        setState(() {
          _espansa = !_espansa;
        });
      },
      child: Stack(
        children: [
          // STRISCIA COLORATA
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: 5,
              decoration: BoxDecoration(
                color: Color(
                  int.parse(widget.attivita.colore.replaceFirst('#', '0xFF')),
                ),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),

          // CARD
          Padding(
            padding: const EdgeInsets.only(left: 11),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colori.surface,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: colori.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TITOLO E ORARIO
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.attivita.titolo,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: colori.onSurface,
                            ),
                          ),
                        ),

                        Text(
                          "${widget.attivita.oraInizio} - ${widget.attivita.oraFine}",
                          style: TextStyle(
                            fontSize: 11,
                            color: colori.onSurface.withValues(alpha: 0.55),
                          ),
                        ),

                        const SizedBox(width: 40),
                      ],
                    ),
                  ),

                  // CONTENUTO ESPANDIBILE
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,

                    child: _espansa
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 8),

                              if (widget.attivita.descrizione.isNotEmpty)
                                Text(
                                  "Descrizione: ${widget.attivita.descrizione}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colori.onSurface,
                                  ),
                                ),

                              const SizedBox(height: 6),

                              if (widget.attivita.luogo.isNotEmpty)
                                Text(
                                  "Luogo: ${widget.attivita.luogo}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colori.onSurface,
                                  ),
                                ),

                              const SizedBox(height: 6),

                              Text(
                                "Durata: ${widget.attivita.durata} minuti",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colori.onSurface,
                                ),
                              ),

                              const SizedBox(height: 12),

                              InkWell(
                                onTap: () async {
                                  final modificata = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          ModificaAttivitaPage(
                                            attivita: widget.attivita,
                                          ),
                                    ),
                                  );

                                  if (modificata == true && mounted) {
                                    widget.onModifica();
                                  }
                                },

                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colori.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  alignment: Alignment.center,

                                  child: Text(
                                    'Modifica',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: colori.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
