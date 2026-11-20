import 'package:flutter/material.dart';
import 'package:agenda/Widgets/NavBar.dart';
import 'package:agenda/Models/DataGiorno.dart';
import 'package:agenda/Models/Attivita.dart';
import 'package:agenda/Screens/AttivitaGiornoPage.dart';

class CalendarioPage extends StatefulWidget {
  final DataGiorno date;

  const CalendarioPage({super.key, required this.date});

  @override
  State<CalendarioPage> createState() => _CalendarioPageState();
}

class _CalendarioPageState extends State<CalendarioPage> {
  late DataGiorno date;
  late DateTime selezionato;

  @override
  void initState() {
    super.initState();

    date = widget.date;
    selezionato = date.data;
  }

  // Cambia il giorno selezionato
  void cambiaSelezionato(DateTime data) {
    setState(() {
      selezionato = data;

      // Se viene selezionato un giorno di un altro mese,
      // aggiorna anche il mese visualizzato.
      if (data.month != date.data.month || data.year != date.data.year) {
        date = DataGiorno(data);
      }
    });
  }

  // Controlla se una data è selezionata
  bool isSelezionato(DateTime data) {
    return data.year == selezionato.year &&
        data.month == selezionato.month &&
        data.day == selezionato.day;
  }

  // Cambia mese e anno
  void cambiaMeseAnno(int anno, int mese) {
    // Ultimo giorno del mese scelto
    int ultimoGiorno = DateTime(anno, mese + 1, 0).day;

    // Evita date non valide (es. 31 febbraio)
    int giorno = selezionato.day;
    if (giorno > ultimoGiorno) {
      giorno = ultimoGiorno;
    }

    DateTime nuovaData = DateTime(anno, mese, giorno);

    setState(() {
      date = DataGiorno(nuovaData);
      selezionato = nuovaData;
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color sfondo = Color(0xFFF5F5F5);

    final List<String> giorni = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];

    final List<DateTime> numGiorni = date.generaNumGiorni();

    return Scaffold(
      backgroundColor: sfondo,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Titolo
              Text(
                "${date.nomeMese} ${date.data.year}",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 12),

              // Selettore mese e anno
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: Colors.black54),
                    onPressed: () {
                      cambiaMeseAnno(date.data.year, date.data.month - 1);
                    },
                  ),

                  const SizedBox(width: 12),

                  // Dropdown mese
                  Expanded(
                    child: Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.black12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: date.nomeMese,
                          isExpanded: true,
                          items: date.mesi.map((mese) {
                            return DropdownMenuItem(
                              value: mese,
                              child: Text(mese),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              int mese = date.mesi.indexOf(value) + 1;

                              cambiaMeseAnno(date.data.year, mese);
                            }
                          },
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 6),

                  // Dropdown anno
                  Expanded(
                    child: Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.black12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          itemHeight: 50,
                          menuMaxHeight:
                              MediaQuery.of(context).size.height * 0.4,
                          value: "${date.data.year}",
                          isExpanded: true,
                          items: DataGiorno.generaAnni().map((anno) {
                            return DropdownMenuItem(
                              value: anno.toString(),
                              child: Text(anno.toString()),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              cambiaMeseAnno(int.parse(value), date.data.month);
                            }
                          },
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: Colors.black54),
                    onPressed: () {
                      cambiaMeseAnno(date.data.year, date.data.month + 1);
                    },
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Giorni della settimana
              Row(
                children: giorni.map((giorno) {
                  return Expanded(
                    child: Center(
                      child: Text(
                        giorno,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 6),

              // Griglia calendario
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: numGiorni.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                  childAspectRatio: 0.75,
                ),
                itemBuilder: (context, index) {
                  final DateTime giornoData = numGiorni[index];

                  final bool selezione = isSelezionato(giornoData);

                  final String giorno = "${giornoData.day}";

                  // Attività presenti in questo specifico giorno
                  final attivitaGiorno = Attivita.attivitaInGiorno(giornoData);

                  return GestureDetector(
                    onTap: () {
                      cambiaSelezionato(giornoData);
                    },
                    onDoubleTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              AttivitaGiornoPage(date: DataGiorno(giornoData)),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: selezione ? Colors.black54 : Colors.black12,
                          width: selezione ? 1.2 : 0.7,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Numero del giorno
                          Text(
                            giorno,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color:
                                  giornoData.month == date.data.month &&
                                      giornoData.year == date.data.year
                                  ? Colors.black87
                                  : Colors.grey,
                            ),
                          ),

                          const SizedBox(height: 3),

                          // Indicatori delle attività
                          for (
                            int i = 0;
                            i < attivitaGiorno.length && i < 3;
                            i++
                          ) ...[
                            Container(
                              height: 4,
                              width: 25,
                              decoration: BoxDecoration(
                                color: Color(
                                  int.parse(
                                    attivitaGiorno[i].colore.replaceFirst(
                                      '#',
                                      '0xFF',
                                    ),
                                  ),
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            const SizedBox(height: 2),
                          ],

                          // Indica eventuali altre attività
                          if (attivitaGiorno.length > 3)
                            Text(
                              "+${attivitaGiorno.length - 3}",
                              style: const TextStyle(fontSize: 8),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomBar(),
    );
  }
}
