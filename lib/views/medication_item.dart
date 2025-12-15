import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/medication.dart';
import '../viewmodels/medication_viewmodel.dart';
import 'add_medication_screen.dart';

class MedicationItem extends StatelessWidget {
  final Medication medication;

  const MedicationItem({super.key, required this.medication});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTaken = medication.isTaken;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isTaken ? 0.02 : 0.08),
            blurRadius: isTaken ? 4 : 16,
            offset: const Offset(0, 4),
          ),
        ],
        border: isTaken
            ? Border.all(color: Colors.grey.shade200)
            : Border.all(color: Colors.transparent),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            // Edit on body tap
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddMedicationScreen(medication: medication),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Toggle Status on Icon Tap
                InkWell(
                  onTap: () {
                    Provider.of<MedicationViewModel>(context, listen: false)
                        .toggleTaken(medication.id);
                  },
                  borderRadius: BorderRadius.circular(50),
                  child: _buildStatusIcon(isTaken, theme),
                ),
                const SizedBox(width: 16),
                
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        medication.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          decoration:
                              isTaken ? TextDecoration.lineThrough : null,
                          color: isTaken ? Colors.grey : const Color(0xFF2D3436),
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.access_time_rounded,
                              size: 16,
                              color: isTaken
                                  ? Colors.grey[400]
                                  : theme.colorScheme.secondary),
                          const SizedBox(width: 6),
                          Text(
                            DateFormat('HH:mm').format(medication.scheduleTime),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color:
                                  isTaken ? Colors.grey[400] : Colors.grey[700],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Delete Button
                IconButton(
                  icon: Icon(Icons.delete_outline_rounded, 
                    color: Colors.red[300], 
                    size: 24
                  ),
                  onPressed: () {
                    // Confirm delete
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('¿Eliminar?'),
                        content: const Text('Esta acción no se puede deshacer.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancelar'),
                          ),
                          TextButton(
                            onPressed: () {
                              Provider.of<MedicationViewModel>(context, listen: false)
                                  .deleteMedication(medication.id);
                              Navigator.pop(ctx);
                            },
                            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildStatusIcon(bool isTaken, ThemeData theme) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: isTaken ? Colors.grey[100] : theme.colorScheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(
        isTaken ? Icons.check_circle_outline : Icons.medication_outlined,
        color: isTaken ? Colors.grey : theme.colorScheme.onPrimaryContainer,
        size: 24,
      ),
    );
  }
}
