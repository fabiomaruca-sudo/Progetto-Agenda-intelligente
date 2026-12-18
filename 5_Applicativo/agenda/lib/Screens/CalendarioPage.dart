//package di flutter e dart
import 'package:flutter/material.dart';

//screens
import 'package:agenda/Screens/AttivitaGiornoPage.dart';

//models
import 'package:agenda/Models/DataGiorno.dart';
import 'package:agenda/Models/Attivita.dart';

//widgets
import 'package:agenda/Widgets/NavBar.dart';

//temi
import 'package:agenda/Themes/CalendarioTema.dart';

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
    final colori = Theme.of(context).colorScheme;

    final List<String> giorni = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];

    final List<DateTime> numGiorni = date.generaNumGiorni();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: CalendarioTema.paddingPagina,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titolo
                Text(
                  "${date.nomeMese} ${date.data.year}",
                  style: CalendarioTema.titolo(colori),
                ),

                const SizedBox(height: 12),

                // Selettore mese e anno
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.chevron_left,
                        color: CalendarioTema.iconaFreccia(colori),
                      ),
                      onPressed: () {
                        cambiaMeseAnno(date.data.year, date.data.month - 1);
                      },
                    ),

                    const SizedBox(width: 12),

                    // Dropdown mese
                    Expanded(
                      child: Container(
                        height: CalendarioTema.altezzaSelettore,
                        padding: CalendarioTema.paddingSelettore,
                        decoration: CalendarioTema.selettore(colori),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: date.nomeMese,
                            isExpanded: true,
                            dropdownColor: colori.surface,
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
                        height: CalendarioTema.altezzaSelettore,
                        padding: CalendarioTema.paddingSelettore,
                        decoration: CalendarioTema.selettore(colori),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            itemHeight: 50,
                            menuMaxHeight:
                                MediaQuery.of(context).size.height * 0.4,
                            value: "${date.data.year}",
                            isExpanded: true,
                            dropdownColor: colori.surface,
                            items: DataGiorno.generaAnni().map((anno) {
                              return DropdownMenuItem(
                                value: anno.toString(),
                                child: Text(anno.toString()),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                cambiaMeseAnno(
                                  int.parse(value),
                                  date.data.month,
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    IconButton(
                      icon: Icon(
                        Icons.chevron_right,
                        color: CalendarioTema.iconaFreccia(colori),
                      ),
                      onPressed: () {
                        cambiaMeseAnno(date.data.year, date.data.month + 1);
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // Giorni della settimana
                Row(
                  children: giorni.map((giorno) {
                    return Expanded(
                      child: Center(
                        child: Text(
                          giorno,
                          style: CalendarioTema.giornoSettimana(colori),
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
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    crossAxisSpacing: CalendarioTema.spaziaturaCelle,
                    mainAxisSpacing: CalendarioTema.spaziaturaCelle,
                    mainAxisExtent: CalendarioTema.altezzaCella(context),
                  ),
                  itemBuilder: (context, index) {
                    final DateTime giornoData = numGiorni[index];

                    final bool selezione = isSelezionato(giornoData);

                    final String giorno = "${giornoData.day}";

                    final bool delMeseCorrente =
                        giornoData.month == date.data.month &&
                        giornoData.year == date.data.year;

                    // Attività presenti in questo specifico giorno
                    final attivitaGiorno = Attivita.attivitaInGiorno(
                      giornoData,
                    );

                    return GestureDetector(
                      onTap: () {
                        cambiaSelezionato(giornoData);
                      },
                      onDoubleTap: () {
                        cambiaSelezionato(giornoData);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AttivitaGiornoPage(
                              date: DataGiorno(giornoData),
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: CalendarioTema.paddingCella,
                        decoration: CalendarioTema.cella(
                          colori,
                          selezionata: selezione,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Numero del giorno
                            Text(
                              giorno,
                              style: CalendarioTema.numeroGiorno(
                                colori,
                                delMeseCorrente: delMeseCorrente,
                              ),
                            ),

                            const SizedBox(height: 3),

                            // Indicatori delle attività
                            for (
                              int i = 0;
                              i < attivitaGiorno.length &&
                                  i < CalendarioTema.maxIndicatori;
                              i++
                            ) ...[
                              Container(
                                height: CalendarioTema.altezzaIndicatore,
                                width: CalendarioTema.larghezzaIndicatore,
                                decoration: BoxDecoration(
                                  color: Color(
                                    int.parse(
                                      attivitaGiorno[i].colore.replaceFirst(
                                        '#',
                                        '0xFF',
                                      ),
                                    ),
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    CalendarioTema.raggioIndicatore,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                            ],

                            // Indica eventuali altre attività
                            if (attivitaGiorno.length >
                                CalendarioTema.maxIndicatori)
                              Text(
                                "+${attivitaGiorno.length - CalendarioTema.maxIndicatori}",
                                style: CalendarioTema.altreAttivita(colori),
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
      ),
      bottomNavigationBar: const BottomBar(selezionata: VoceNav.attivita),
    );
  }
}
