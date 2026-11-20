import 'package:agenda/Screens/ModificaAttivitaPage.dart';
import 'package:agenda/Screens/AggiungiAttivitaPage.dart';
import 'package:agenda/Screens/CalendarioPage.dart';
import 'package:flutter/material.dart';
import 'package:agenda/Widgets/NavBar.dart';
import 'package:agenda/Models/DataGiorno.dart';
import 'package:agenda/Models/Attivita.dart';

void main() {
  // Carica gli esempi
  Attivita.caricaDati();
  Attivita.sort();

  print('Attività caricate: ${Attivita.lista.length}');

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

  static const Color bg = Color(0xFFF7F7F7);
  static const Color textDark = Color(0xFF1C1C28);
  static const Color textGrey = Color(0xFF9E9E9E);
  static const Color greyBox = Color(0xFFEFEFEF);

  @override
  State<AttivitaGiornoPage> createState() => _AttivitaGiornoPageState();
}

class _AttivitaGiornoPageState extends State<AttivitaGiornoPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AttivitaGiornoPage.bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, widget.date),
                    const SizedBox(height: 16),
                    _buildDateCard(widget.date),
                    const SizedBox(height: 24),

                    const Text(
                      'Attività',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AttivitaGiornoPage.textDark,
                      ),
                    ),

                    const SizedBox(height: 12),

                    for (final attivita in Attivita.lista)
                      if (attivita.confrontaGiorno(widget.date.data))
                        ActivityCard(attivita: attivita),
                  ],
                ),
              ),
            ),

            _buildFooterActions(context),
          ],
        ),
      ),
      bottomNavigationBar: const BottomBar(),
    );
  }

  // Titolo + sottotitolo + pulsante calendario
  Widget _buildHeader(BuildContext context, DataGiorno date) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${Attivita.lista.length}",
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AttivitaGiornoPage.textDark,
                ),
              ),

              const SizedBox(height: 2),

              const Text(
                'Visualizza eventi · giorno',
                style: TextStyle(
                  fontSize: 12,
                  color: AttivitaGiornoPage.textGrey,
                ),
              ),
            ],
          ),
        ),

        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: Color(0xFFFCEFF5),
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
            child: const Icon(
              Icons.keyboard_arrow_down,
              size: 18,
              color: Color(0xFFB0306A),
            ),
          ),
        ),
      ],
    );
  }

  // Card con giorno, data e badge eventi
  Widget _buildDateCard(DataGiorno date) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFEAEAEA)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date.nomeGiorno,
                  style: const TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.5,
                    color: AttivitaGiornoPage.textGrey,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  date.dataEstesa,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AttivitaGiornoPage.textDark,
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AttivitaGiornoPage.greyBox,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'X eventi',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AttivitaGiornoPage.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // "vedi settimana" + pulsante +
  Widget _buildFooterActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AttivitaGiornoPage.greyBox,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'vedi settimana',
              style: TextStyle(
                fontSize: 13,
                color: AttivitaGiornoPage.textDark,
              ),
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
                setState(() {});
              }
            },
            icon: const Icon(
              Icons.add,
              size: 28,
              color: AttivitaGiornoPage.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

// Card della singola attività
class ActivityCard extends StatefulWidget {
  final Attivita attivita;

  const ActivityCard({super.key, required this.attivita});

  @override
  State<ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends State<ActivityCard> {
  bool _espansa = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _espansa = !_espansa;
        });
      },

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // STRISCIA COLORATA
          Container(
            width: 5,
            height: _espansa ? 180 : 60,
            constraints: const BoxConstraints(minHeight: 60),
            decoration: BoxDecoration(
              color: Color(
                int.parse(widget.attivita.colore.replaceFirst('#', '0xFF')),
              ),
              borderRadius: BorderRadius.circular(6),
            ),
          ),

          const SizedBox(width: 6),

          // CARD
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFEAEAEA)),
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
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AttivitaGiornoPage.textDark,
                            ),
                          ),
                        ),

                        Text(
                          "${widget.attivita.oraInizio} - ${widget.attivita.oraFine}",
                          style: const TextStyle(
                            fontSize: 11,
                            color: AttivitaGiornoPage.textGrey,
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
                                  style: const TextStyle(fontSize: 12),
                                ),

                              const SizedBox(height: 6),

                              if (widget.attivita.luogo.isNotEmpty)
                                Text(
                                  "Luogo: ${widget.attivita.luogo}",
                                  style: const TextStyle(fontSize: 12),
                                ),

                              const SizedBox(height: 6),

                              Text(
                                "Durata: ${widget.attivita.durata} minuti",
                                style: const TextStyle(fontSize: 12),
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
                                    setState(() {});
                                  }
                                },

                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AttivitaGiornoPage.greyBox,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  alignment: Alignment.center,

                                  child: const Text(
                                    'Modifica',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AttivitaGiornoPage.textDark,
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
