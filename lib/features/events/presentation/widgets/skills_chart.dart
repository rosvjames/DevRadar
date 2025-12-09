import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';

class EventSkillsChart extends StatefulWidget {
  final List<String> tags;

  const EventSkillsChart({
    super.key,
    required this.tags,
  });

  @override
  State<EventSkillsChart> createState() => _EventSkillsChartState();
}

class _EventSkillsChartState extends State<EventSkillsChart> {
  int touchedIndex = -1;

  // Paleta de colores Neon
  final List<Color> _neonColors = const [
    Colors.cyanAccent,
    Colors.purpleAccent,
    Colors.amberAccent,
    Colors.greenAccent,
    Colors.pinkAccent,
    Colors.deepOrangeAccent,
  ];

  @override
  Widget build(BuildContext context) {
    // Lógica para Datos Vacíos
    final bool isEmpty = widget.tags.isEmpty;
    final displayTags = isEmpty ? ['General'] : widget.tags;

    return Row(
      children: [
        // --- SECCIÓN 1: EL GRÁFICO ---
        SizedBox(
          height: 140,
          width: 140,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Gráfico Donut
              PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(
                    touchCallback: (FlTouchEvent event, pieTouchResponse) {
                      setState(() {
                        if (!event.isInterestedForInteractions ||
                            pieTouchResponse == null ||
                            pieTouchResponse.touchedSection == null) {
                          touchedIndex = -1;
                          return;
                        }
                        touchedIndex = pieTouchResponse
                            .touchedSection!.touchedSectionIndex;
                      });
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 4, // Espacio "Cyber" entre secciones
                  centerSpaceRadius: 40, // El agujero del Donut
                  sections: List.generate(displayTags.length, (i) {
                    final isTouched = i == touchedIndex;
                    final radius = isTouched ? 30.0 : 20.0;

                    // Color cíclico
                    final color = isEmpty
                        ? Colors.white12
                        : _neonColors[i % _neonColors.length];

                    return PieChartSectionData(
                      color: color,
                      value:
                          100 / displayTags.length, // Distribución igualitaria
                      title: '', // Sin texto dentro del gráfico para limpieza
                      radius: radius,
                      badgeWidget: isTouched && !isEmpty
                          ? Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: color),
                              ),
                              child: Icon(
                                Icons.code,
                                size: 16,
                                color: color,
                              ),
                            )
                          : null,
                      badgePositionPercentageOffset: .98,
                    );
                  }),
                ),
                swapAnimationDuration: const Duration(milliseconds: 800),
                swapAnimationCurve: Curves.easeInOutQuad,
              ),

              // Texto central (Hoyo del Donut)
              Text(
                isEmpty ? 'N/A' : '${widget.tags.length}',
                style: GoogleFonts.orbitron(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 24),

        // --- SECCIÓN 2: LA LEYENDA ---
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(displayTags.length, (index) {
              final color = isEmpty
                  ? Colors.grey
                  : _neonColors[index % _neonColors.length];
              final text = displayTags[index];
              final isTouched = index == touchedIndex;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: (touchedIndex == -1 || isTouched) ? 1.0 : 0.3,
                  child: Row(
                    children: [
                      // Indicador (Bolita Neon)
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.6),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Texto del Tag
                      Expanded(
                        child: Text(
                          text,
                          style: GoogleFonts.robotoMono(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 14,
                            fontWeight:
                                isTouched ? FontWeight.bold : FontWeight.w400,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
