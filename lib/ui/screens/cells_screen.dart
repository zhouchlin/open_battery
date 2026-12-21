/*
 * Open Battery (Generic Chinese BMS Companion App)
 * File: lib/ui/screens/cells_screen.dart
 * Description: Screen widget for displaying individual cell voltages in a grid layout with statistics.
 * Author: Shishir Dey
 * License: MIT
 */

import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';
import '../../providers/bms_provider.dart';
import '../theme.dart';
import '../widgets/glass_container.dart';

class CellsScreen extends StatelessWidget {
  const CellsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackground(context),
      body: SafeArea(
        child: Consumer<BmsProvider>(
          builder: (context, provider, child) {
            final cells = provider.cellVoltages;

            // Calculate stats
            double maxV = 0;
            double minV = 0;
            double diff = 0;
            double avg = 0;

            if (cells != null && cells.voltages.isNotEmpty) {
              maxV = cells.voltages.reduce(
                (curr, next) => curr > next ? curr : next,
              );
              minV = cells.voltages.reduce(
                (curr, next) => curr < next ? curr : next,
              );
              diff = maxV - minV;
              avg =
                  cells.voltages.fold(0.0, (p, c) => p + c) /
                  cells.voltages.length;
            }

            return Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 20.0,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios,
                          color: AppTheme.getTextPrimary(context),
                          size: 20,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          "Cells",
                          style: AppTheme.title2Style(context),
                        ),
                      ),
                    ],
                  ),
                ),

                // Summary Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: GlassContainer(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildMiniStat(
                            context,
                            "Max",
                            cells != null && cells.voltages.isNotEmpty
                                ? maxV.toStringAsFixed(3)
                                : "--",
                            "V",
                            AppTheme.getError(context),
                          ),
                          _buildMiniStat(
                            context,
                            "Min",
                            cells != null && cells.voltages.isNotEmpty
                                ? minV.toStringAsFixed(3)
                                : "--",
                            "V",
                            AppTheme.getPrimary(context),
                          ),
                          _buildMiniStat(
                            context,
                            "Diff",
                            cells != null && cells.voltages.isNotEmpty
                                ? (diff * 1000).toStringAsFixed(0)
                                : "--",
                            "mV",
                            (cells != null && diff > 0.02)
                                ? AppTheme.getWarning(context)
                                : AppTheme.getSuccess(context),
                          ),
                          _buildMiniStat(
                            context,
                            "Avg",
                            cells != null && cells.voltages.isNotEmpty
                                ? avg.toStringAsFixed(3)
                                : "--",
                            "V",
                            AppTheme.getTextPrimary(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Grid (6 x 4 compact layout for 24 cells)
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 6,
                          childAspectRatio: 1.05,
                          crossAxisSpacing: 6,
                          mainAxisSpacing: 6,
                        ),
                    itemCount: math.max(
                      24,
                      cells?.voltages.length ?? 0,
                    ), // 6 x 4 grid for 24 cells
                    itemBuilder: (context, index) {
                      final hasData =
                          cells != null && index < cells.voltages.length;
                      final voltage = hasData ? cells.voltages[index] : null;

                      Color voltageColor = AppTheme.getTextPrimary(context);
                      if (voltage != null) {
                        if (voltage < 3.0) {
                          voltageColor = AppTheme.getError(context);
                        } else if (voltage > 4.15) {
                          voltageColor = AppTheme.getWarning(context);
                        }
                      } else {
                        voltageColor = AppTheme.getTextSecondary(
                          context,
                        ).withValues(alpha: 0.4);
                      }

                      return GlassContainer(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        borderRadius: BorderRadius.circular(10),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "#${index + 1}",
                              style: AppTheme.labelStyle(context).copyWith(
                                color: AppTheme.getTextSecondary(context)
                                    .withValues(alpha: hasData ? 1.0 : 0.4),
                                fontSize: 9,
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                voltage != null
                                    ? voltage.toStringAsFixed(3)
                                    : "--",
                                style: AppTheme.headlineStyle(context).copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: voltageColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMiniStat(
    BuildContext context,
    String label,
    String value,
    String unit,
    Color color,
  ) {
    return Column(
      children: [
        Text(label, style: AppTheme.labelStyle(context)),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: AppTheme.title2Style(
                context,
              ).copyWith(color: color, fontSize: 18),
            ),
            const SizedBox(width: 2),
            Text(
              unit,
              style: AppTheme.labelStyle(context).copyWith(fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }
}
