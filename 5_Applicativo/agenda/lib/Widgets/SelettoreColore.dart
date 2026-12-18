//package di flutter e dart
import 'package:flutter/material.dart';

class SelettoreColore extends StatelessWidget {
  final String coloreSelezionato;
  final Function(String) onChanged;

  SelettoreColore({
    super.key,
    required this.coloreSelezionato,
    required this.onChanged,
  });

  final List<String> colori = [
    '#66518D',
    '#6C63C7',
    '#4C9A85',
    '#E2A64A',
    '#5C83B7',
    '#555555',
    '#D96B65',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: colori.map((colore) {
        final selezionato = colore == coloreSelezionato;

        return GestureDetector(
          onTap: () => onChanged(colore),
          child: Container(
            width: 30,
            height: 30,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Color(
                int.parse(colore.replaceFirst('#', '0xFF')),
              ),
              shape: BoxShape.circle,
              border: selezionato
                  ? Border.all(color: Colors.white, width: 3)
                  : null,
              boxShadow: selezionato
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 3,
                      ),
                    ]
                  : null,
            ),
          ),
        );
      }).toList(),
    );
  }
}
