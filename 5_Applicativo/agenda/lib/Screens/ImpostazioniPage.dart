import 'package:flutter/material.dart';
import 'package:agenda/Widgets/NavBar.dart';
import 'package:agenda/Services/Tema.dart';
import 'package:agenda/Services/Lingua.dart';
import 'package:agenda/Models/Impostazioni.dart';
import 'package:agenda/l10n/app_localizations.dart';

// Se linguaSelezionata è in un altro file, aggiungi qui il suo import

class ImpostazioniPage extends StatefulWidget {
  const ImpostazioniPage({super.key});

  @override
  State<ImpostazioniPage> createState() => _ImpostazioniPageState();
}

class _ImpostazioniPageState extends State<ImpostazioniPage> {
  @override
  void initState() {
    super.initState();
    caricaDati();
  }

  Future<void> caricaDati() async {
    impostazioni = await Impostazioni.caricaImpostazioni();

    temaSelezionato.value = impostazioni.tema;

    linguaSelezionata.value = impostazioni.lingua == 'Default'
        ? null
        : Locale(impostazioni.lingua);

    if (!mounted) return;

    setState(() {
      caricamento = false;
    });
  }

  late Impostazioni impostazioni;
  bool caricamento = true;

  // Legge il tema direttamente dalla variabile globale
  String get temaLabel {
    switch (temaSelezionato.value) {
      case ThemeMode.light:
        return 'Chiaro';
      case ThemeMode.dark:
        return 'Scuro';
      case ThemeMode.system:
        return 'Default';
    }
  }

  // Legge la lingua direttamente dalla variabile globale
  String get linguaLabel {
    switch (linguaSelezionata.value?.languageCode) {
      case 'it':
        return 'Italiano';
      case 'en':
        return 'English';
      case 'de':
        return 'Deutsch';
      case 'fr':
        return 'Français';
      default:
        return 'Default'; // null = lingua del dispositivo
    }
  }

  @override
  Widget build(BuildContext context) {
    final colori = Theme.of(context).colorScheme;
    final testoSecondario =
        Theme.of(context).textTheme.bodySmall?.color ??
        colori.onSurface.withValues(alpha: 0.55);

    if (caricamento) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colori.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colori.outlineVariant),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TITOLO
                Text(
                  AppLocalizations.of(context)!.impostazioni,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colori.onSurface,
                  ),
                ),

                const SizedBox(height: 14),

                // TEMA
                _buildLabel(context, AppLocalizations.of(context)!.tema),

                _buildDropdown(
                  context,
                  valore: temaLabel,
                  opzioni: [
                    AppLocalizations.of(context)!.chiaro,
                    AppLocalizations.of(context)!.scuro,
                    AppLocalizations.of(context)!.defaultValue,
                  ],
                  onChanged: (valore) {
                    cambiaTema(valore!);
                  },
                ),

                const SizedBox(height: 16),

                // LINGUA
                _buildLabel(context, AppLocalizations.of(context)!.lingua),

                _buildDropdown(
                  context,
                  valore: linguaLabel,
                  opzioni: [
                    'Default',
                    'Italiano',
                    'English',
                    'Deutsch',
                    'Français',
                  ],
                  onChanged: (valore) {
                    cambiaLingua(valore!);
                  },
                ),

                const SizedBox(height: 22),

                // Il colore arriva dal tema (dividerColor / outlineVariant)
                const Divider(),

                const SizedBox(height: 16),

                // ACCESSIBILITÀ
                Text(
                  AppLocalizations.of(context)!.accessibilita,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colori.onSurface,
                  ),
                ),

                const SizedBox(height: 14),

                // DALTONISMO
                _buildLabel(context, AppLocalizations.of(context)!.daltonia),

                _buildDropdown(
                  context,
                  valore: impostazioni.daltonia,
                  opzioni: [
                    AppLocalizations.of(context)!.nessuna,
                    AppLocalizations.of(context)!.protanopia,
                    AppLocalizations.of(context)!.deuteranopia,
                    AppLocalizations.of(context)!.tritanopia,
                  ],
                  onChanged: (valore) {
                    setState(() {
                      impostazioni.daltonia = valore!;
                    });
                  },
                ),

                const SizedBox(height: 18),

                // CONTRASTO
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLabel(
                      context,
                      AppLocalizations.of(context)!.contrasto,
                    ),
                    Text(
                      '${impostazioni.contrasto.round()}/100',
                      style: TextStyle(fontSize: 10, color: testoSecondario),
                    ),
                  ],
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: colori.outline),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: const Color(0xFF39393D),
                          inactiveTrackColor: colori.surfaceContainerHighest,
                          thumbColor: Colors.white,
                          overlayColor: Colors.transparent,
                          trackHeight: 5,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 9,
                            elevation: 2,
                          ),
                        ),
                        child: Slider(
                          value: impostazioni.contrasto,
                          min: 0,
                          max: 100,
                          onChanged: (valore) {
                            setState(() {
                              impostazioni.contrasto = valore;
                            });
                          },
                        ),
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.basso,
                            style: TextStyle(
                              fontSize: 9,
                              color: testoSecondario,
                            ),
                          ),
                          Text(
                            AppLocalizations.of(context)!.alto,
                            style: TextStyle(
                              fontSize: 9,
                              color: testoSecondario,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // SALVA
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () async {
                      await impostazioni.aggiornaImpostazioni();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF39393D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.salvaImpostazioni,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const BottomBar(selezionata: VoceNav.impostazioni),
    );
  }

  void cambiaTema(String nuovoTema) {
    switch (nuovoTema) {
      case 'Chiaro':
        impostazioni.tema = ThemeMode.light;
        break;
      case 'Scuro':
        impostazioni.tema = ThemeMode.dark;
        break;
      default:
        impostazioni.tema = ThemeMode.system;
    }

    temaSelezionato.value = impostazioni.tema;
    setState(() {});
  }

  void cambiaLingua(String nuova) {
    switch (nuova) {
      case 'Italiano':
        impostazioni.lingua = 'it';
        break;
      case 'English':
        impostazioni.lingua = 'en';
        break;
      case 'Deutsch':
        impostazioni.lingua = 'de';
        break;
      case 'Français':
        impostazioni.lingua = 'fr';
        break;
      default:
        impostazioni.lingua = 'Default';
    }

    linguaSelezionata.value = impostazioni.lingua == 'Default'
        ? null
        : Locale(impostazioni.lingua);

    setState(() {});
  }
}

// ETICHETTE
Widget _buildLabel(BuildContext context, String testo) {
  final colori = Theme.of(context).colorScheme;

  return Padding(
    padding: const EdgeInsets.only(left: 1, bottom: 7),
    child: Text(
      testo,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: colori.onSurface,
      ),
    ),
  );
}

// MENU A TENDINA
Widget _buildDropdown(
  BuildContext context, {
  required String valore,
  required List<String> opzioni,
  required ValueChanged<String?> onChanged,
}) {
  final colori = Theme.of(context).colorScheme;

  return DropdownMenu<String>(
    key: ValueKey('$valore-${opzioni.join()}'),
    initialSelection: valore,
    expandedInsets: EdgeInsets.zero, // occupa tutta la larghezza
    requestFocusOnTap: false, // solo selezione, niente digitazione
    textStyle: TextStyle(fontSize: 12, color: colori.onSurface),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colori.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colori.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colori.outline),
      ),
    ),
    menuStyle: MenuStyle(
      backgroundColor: WidgetStatePropertyAll(colori.surface),
    ),
    dropdownMenuEntries: opzioni
        .map((o) => DropdownMenuEntry<String>(value: o, label: o))
        .toList(),
    onSelected: onChanged,
  );
}
