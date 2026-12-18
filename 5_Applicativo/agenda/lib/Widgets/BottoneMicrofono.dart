//package di flutter e dart
import 'package:flutter/material.dart';

//models
import 'package:agenda/Models/Voce.dart';

//widgets
import 'package:agenda/Widgets/PuntiAnimati.dart';

class Microfono extends StatelessWidget {
  final VoidCallback onTap;
  final AnimationController animazione;

  const Microfono({super.key, required this.onTap, required this.animazione});

  static const Color purple = Color(0xFF66518D);
  static const Color textDark = Color(0xFF1C1C28);
  static const Color textGrey = Color(0xFF9E9E9E);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colori = tema.colorScheme;
    final bool ascolto = speech.isListening;

    const viola = Color(0xFF66518D);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ascolto ? viola : colori.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: ascolto ? viola : colori.outlineVariant),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: ascolto
                    ? Colors.white.withValues(alpha: 0.2)
                    : viola.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                ascolto ? Icons.mic : Icons.mic_none,
                color: ascolto ? Colors.white : viola,
                size: 25,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ascolto
                  ? Row(
                      children: [
                        const Text(
                          'Sto ascoltando',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        PuntiAnimati(animazione: animazione),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Parla per modificare',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: colori.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Descrivi le modifiche a voce',
                          style: TextStyle(
                            fontSize: 11,
                            color: tema.textTheme.bodySmall?.color,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
