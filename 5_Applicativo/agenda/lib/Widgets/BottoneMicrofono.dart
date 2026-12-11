import 'package:flutter/material.dart';
import 'package:agenda/Models/Voce.dart';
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
    final bool ascolto = speech.isListening;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ascolto ? purple : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: ascolto ? purple : const Color(0xFFEAEAEA)),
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
                    : const Color(0xFFF0EAF8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                ascolto ? Icons.mic : Icons.mic_none,
                color: ascolto ? Colors.white : purple,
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
                  : const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Parla per modificare',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: textDark,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Descrivi le modifiche a voce',
                          style: TextStyle(fontSize: 11, color: textGrey),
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
