//package di flutter e dart
import 'package:flutter/material.dart';

//screens
import 'package:agenda/Screens/AttivitaGiornoPage.dart';
import 'package:agenda/Screens/ImpostazioniPage.dart';

//models
import 'package:agenda/Models/DataGiorno.dart';

enum VoceNav { home, attivita, impostazioni }

class BottomBar extends StatelessWidget {
  final VoceNav selezionata;

  const BottomBar({super.key, required this.selezionata});

  @override
  Widget build(BuildContext context) {
    final colori = Theme.of(context).colorScheme;

    return Container(
      color: colori.surface,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _NavItem(
              label: 'Home',
              selected: selezionata == VoceNav.home,
              onClicked: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        AttivitaGiornoPage(date: DataGiorno.oggi()),
                  ),
                );
              },
            ),
            _NavItem(
              label: 'Attività',
              selected: selezionata == VoceNav.attivita,
              onClicked: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        AttivitaGiornoPage(date: DataGiorno.oggi()),
                  ),
                );
              },
            ),
            _NavItem(
              label: 'Impostazioni',
              selected: selezionata == VoceNav.impostazioni,
              onClicked: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => ImpostazioniPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// _NavItem resta identico a quello che hai già

class _NavItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onClicked;

  const _NavItem({
    required this.label,
    required this.onClicked,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final colori = Theme.of(context).colorScheme;

    return Expanded(
      child: InkWell(
        onTap: onClicked,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          margin: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected
                ? colori.surfaceContainerHighest
                : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.stars_outlined,
                size: 22,
                color: selected
                    ? colori.primary
                    : colori.onSurface.withValues(alpha: 0.55),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected
                      ? colori.primary
                      : colori.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
