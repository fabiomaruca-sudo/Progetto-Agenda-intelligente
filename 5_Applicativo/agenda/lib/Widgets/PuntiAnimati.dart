//package di flutter e dart
import 'package:flutter/material.dart';

class PuntiAnimati extends StatelessWidget {
  final Animation<double> animazione;
  final Color colore;

  const PuntiAnimati({
    super.key,
    required this.animazione,
    this.colore = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animazione,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            // ogni puntino parte un po' dopo il precedente
            final t = (animazione.value - i * 0.2) % 1.0;
            // salta su e giù nella prima metà del ciclo
            final salto = t < 0.5 ? -8 * (1 - (2 * t - 1).abs()) : 0.0;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Transform.translate(
                offset: Offset(0, salto),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: colore,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}