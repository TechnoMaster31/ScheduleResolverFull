import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';

class TaskInputScreen extends StatefulWidget {
  const TaskInputScreen({super.key});

  @override
  State<TaskInputScreen> createState() => _TaskInputScreenState();
}

class _TaskInputScreenState extends State<TaskInputScreen> {
  final _formKey = GlobalKey<FormState>();

  String _title = '';
  String _category = 'Class';
  final DateTime _date = DateTime.now();
  TimeOfDay _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay.now().replacing(hour: TimeOfDay.now().hour + 1);
  double _urgency = 3, _importance = 3;
  final double _effort = 1.0;
  String _energy = 'Medium';

  final List<String> _categories = ['Class', 'Org Work', 'Study', 'Rest', 'Other'];
  final List<String> _energies = ['Low', 'Medium', 'High'];

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() => isStart ? _startTime = picked : _endTime = picked);
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      Provider.of<ScheduleProvider>(context, listen: false).addTask(
        title: _title,
        category: _category,
        date: _date,
        startTime: _startTime,
        endTime: _endTime,
        urgency: _urgency.toInt(),
        importance: _importance.toInt(),
        estimatedEffortHours: _effort,
        energyLevel: _energy,
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('➕ Add New Task'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colorScheme.primary.withOpacity(0.06), colorScheme.surface],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Task Title
                _buildSectionTitle('📝 Task Details'),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Task Title',
                    hintText: 'Enter task name...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.title),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a task title';
                    }
                    return null;
                  },
                  onSaved: (value) => _title = value!.trim(),
                ),

                const SizedBox(height: 20),

                // Category
                _buildSectionTitle('🏷️ Category'),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: InputDecoration(
                    labelText: 'Select Category',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.category),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Row(
                        children: [
                          Icon(_getCategoryIcon(category), size: 20),
                          const SizedBox(width: 8),
                          Text(category),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _category = val!),
                ),

                const SizedBox(height: 20),

                // Time Selection
                _buildSectionTitle('⏰ Time Schedule'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildTimeButton(
                        'Start Time',
                        _startTime.format(context),
                        () => _pickTime(true),
                        Icons.play_arrow,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTimeButton(
                        'End Time',
                        _endTime.format(context),
                        () => _pickTime(false),
                        Icons.stop,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Priority Settings
                _buildSectionTitle('⭐ Priority Settings'),
                const SizedBox(height: 16),

                // Urgency
                _buildSliderSection(
                  'Urgency Level',
                  'How urgent is this task?',
                  _urgency,
                  (val) => setState(() => _urgency = val),
                  Colors.red,
                  ['Very Low', 'Low', 'Medium', 'High', 'Critical'],
                ),

                const SizedBox(height: 20),

                // Importance
                _buildSliderSection(
                  'Importance Level',
                  'How important is this task?',
                  _importance,
                  (val) => setState(() => _importance = val),
                  Colors.blue,
                  ['Not Important', 'Somewhat', 'Moderate', 'Important', 'Very Important'],
                ),

                const SizedBox(height: 20),

                // Energy Level
                _buildSectionTitle('⚡ Energy Requirements'),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _energy,
                  decoration: InputDecoration(
                    labelText: 'Required Energy Level',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.battery_charging_full),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  items: _energies.map((energy) {
                    return DropdownMenuItem(
                      value: energy,
                      child: Row(
                        children: [
                          Icon(
                            _getEnergyIcon(energy),
                            color: _getEnergyColor(energy),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(energy),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _energy = val!),
                ),

                const SizedBox(height: 32),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.save),
                    label: const Text('Add Task to Schedule'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: colorScheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildTimeButton(String label, String time, VoidCallback onPressed, IconData icon) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.18)),
        ),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderSection(String title, String subtitle, double value,
      ValueChanged<double> onChanged, Color color, List<String> labels) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 16),
          Slider(
            value: value,
            min: 1,
            max: 5,
            divisions: 4,
            label: labels[value.toInt() - 1],
            activeColor: Theme.of(context).colorScheme.primary,
            onChanged: onChanged,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(5, (index) {
              return Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index < value ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Class':
        return Icons.school;
      case 'Study':
        return Icons.book;
      case 'Org Work':
        return Icons.group;
      case 'Rest':
        return Icons.bedtime;
      default:
        return Icons.more_horiz;
    }
  }

  IconData _getEnergyIcon(String energy) {
    switch (energy.toLowerCase()) {
      case 'high':
        return Icons.battery_full;
      case 'medium':
        return Icons.battery_6_bar;
      case 'low':
        return Icons.battery_2_bar;
      default:
        return Icons.battery_unknown;
    }
  }

  Color _getEnergyColor(String energy) {
    switch (energy.toLowerCase()) {
      case 'high':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}