//package di flutter e dart
import 'package:flutter/material.dart';

//modelli
import 'package:agenda/Models/Impostazioni.dart';

//servizi
import 'package:agenda/l10n/app_localizations.dart';

//widgets
import 'package:agenda/Widgets/NavBar.dart';
import 'package:agenda/Widgets/SliderImpostazione.dart';

//temi
import 'package:agenda/Themes/Tema.dart';

class ImpostazioniPage extends StatefulWidget {
  const ImpostazioniPage({super.key});

  @override
  State<ImpostazioniPage> createState() => _ImpostazioniPageState();
}

class _ImpostazioniPageState extends State<ImpostazioniPage> {
  late Impostazioni impostazioni;
  bool caricamento = true;

  @override
  void initState() {
    super.initState();
    caricaDati();
  }

  Future<void> caricaDati() async {
    // Crea una copia delle impostazioni globali.
    impostazioni = Impostazioni(
      tema: impostazioniGlobali.tema,
      lingua: impostazioniGlobali.lingua,
      daltonia: impostazioniGlobali.daltonia,
      contrasto: impostazioniGlobali.contrasto,
      dimensioneTesto: impostazioniGlobali.dimensioneTesto,
    );

    if (!mounted) return;

    setState(() {
      caricamento = false;
    });
  }

  // TEMA
  String get temaLabel {
    switch (impostazioni.tema) {
      case ThemeMode.light:
        return 'Chiaro';
      case ThemeMode.dark:
        return 'Scuro';
      case ThemeMode.system:
        return 'Default';
    }
  }

  // LINGUA
  String get linguaLabel {
    switch (impostazioni.lingua) {
      case 'it':
        return 'Italiano';
      case 'en':
        return 'English';
      case 'de':
        return 'Deutsch';
      case 'fr':
        return 'Français';
      default:
        return 'Default';
    }
  }

  // SALVATAGGIO
  Future<void> salvaImpostazioni() async {
    impostazioniGlobali.aggiornaDa(impostazioni);

    await impostazioniGlobali.aggiornaImpostazioni();
  }

  @override
  Widget build(BuildContext context) {
    if (caricamento) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Determina il tema locale della pagina.
    final temaScuro =
        impostazioni.tema == ThemeMode.dark ||
        (impostazioni.tema == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    return Theme(
      data: temaScuro ? Tema.scuro : Tema.chiaro,
      child: Builder(
        builder: (context) {
          // I colori vengono letti dal tema locale.
          final colori = Theme.of(context).colorScheme;

          final testoSecondario =
              Theme.of(context).textTheme.bodySmall?.color ??
              colori.onSurface.withValues(alpha: 0.55);

          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(impostazioni.dimensioneTesto),
            ),
            child: Scaffold(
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
                        _buildLabel(
                          context,
                          AppLocalizations.of(context)!.tema,
                        ),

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
                        _buildLabel(
                          context,
                          AppLocalizations.of(context)!.lingua,
                        ),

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
                        _buildLabel(
                          context,
                          AppLocalizations.of(context)!.daltonia,
                        ),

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
                        SliderImpostazione(
                          titolo: AppLocalizations.of(context)!.contrasto,
                          valore: impostazioni.contrasto,
                          minimo: 0,
                          massimo: 100,
                          testoMinimo: AppLocalizations.of(context)!.basso,
                          testoMassimo: AppLocalizations.of(context)!.alto,
                          coloreSecondario: testoSecondario,
                          coloreBordo: colori.outline,
                          coloreTraccia: const Color(0xFF39393D),
                          coloreTracciaInattiva: colori.surfaceContainerHighest,
                          onChanged: (valore) {
                            setState(() {
                              impostazioni.contrasto = double.parse(
                                valore.toStringAsFixed(2),
                              );
                            });
                          },
                        ),

                        const SizedBox(height: 18),

                        // DIMENSIONE TESTO
                        SliderImpostazione(
                          titolo: 'Dimensione Testo',
                          valore: impostazioni.dimensioneTesto,
                          minimo: 0.5,
                          massimo: 2.4,
                          testoMinimo: 'Piccolo',
                          testoMassimo: 'Grande',
                          coloreSecondario: testoSecondario,
                          coloreBordo: colori.outline,
                          coloreTraccia: const Color(0xFF39393D),
                          coloreTracciaInattiva: colori.surfaceContainerHighest,
                          onChanged: (valore) {
                            setState(() {
                              impostazioni.dimensioneTesto = double.parse(
                                valore.toStringAsFixed(2),
                              );
                            });
                          },
                        ),

                        const SizedBox(height: 18),

                        // SALVA
                        SizedBox(
                          width: double.infinity,
                          height: 40,
                          child: ElevatedButton(
                            onPressed: () {
                              salvaImpostazioni();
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
                              style: const TextStyle(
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

              bottomNavigationBar: const BottomBar(
                selezionata: VoceNav.impostazioni,
              ),
            ),
          );
        },
      ),
    );
  }

  // CAMBIA TEMA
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

    setState(() {});
  }

  // CAMBIA LINGUA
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
    expandedInsets: EdgeInsets.zero,
    requestFocusOnTap: false,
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
