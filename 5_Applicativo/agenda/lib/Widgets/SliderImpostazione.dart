//package di flutter e dart
import 'package:flutter/material.dart';

class SliderImpostazione extends StatelessWidget {
  final String titolo;
  final double valore;
  final double minimo;
  final double massimo;
  final String testoMinimo;
  final String testoMassimo;
  final Color coloreSecondario;
  final Color coloreBordo;
  final Color coloreTraccia;
  final Color coloreTracciaInattiva;
  final Function(double) onChanged;

  const SliderImpostazione({
    super.key,
    required this.titolo,
    required this.valore,
    required this.minimo,
    required this.massimo,
    required this.testoMinimo,
    required this.testoMassimo,
    required this.coloreSecondario,
    required this.coloreBordo,
    required this.coloreTraccia,
    required this.coloreTracciaInattiva,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(titolo),
            Text(
              '${valore % 1 == 0 ? valore.toInt() : valore}/'
              '${massimo % 1 == 0 ? massimo.toInt() : massimo}',
              style: TextStyle(fontSize: 10, color: coloreSecondario),
            ),
          ],
        ),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: coloreBordo),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: coloreTraccia,
                  inactiveTrackColor: coloreTracciaInattiva,
                  thumbColor: Colors.white,
                  overlayColor: Colors.transparent,
                  trackHeight: 5,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 9,
                    elevation: 2,
                  ),
                ),
                child: Slider(
                  value: valore,
                  min: minimo,
                  max: massimo,
                  onChanged: onChanged,
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    testoMinimo,
                    style: TextStyle(fontSize: 9, color: coloreSecondario),
                  ),
                  Text(
                    testoMassimo,
                    style: TextStyle(fontSize: 9, color: coloreSecondario),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
