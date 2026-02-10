import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:expscanner/services/notification_service.dart';

class MedicineScheduleScreen extends StatefulWidget {
  const MedicineScheduleScreen({super.key});

  @override
  State<MedicineScheduleScreen> createState() => _MedicineScheduleScreenState();
}

class _MedicineScheduleScreenState extends State<MedicineScheduleScreen> {
  List<MedicineSchedule> _schedules = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('medicine_schedules');
    if (data != null) {
      final List<dynamic> json = jsonDecode(data);
      _schedules = json.map((e) => MedicineSchedule.fromJson(e)).toList();
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_schedules.map((e) => e.toJson()).toList());
    await prefs.setString('medicine_schedules', data);
  }

  void _addSchedule() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddMedicineSheet(
        onAdd: (schedule) {
          setState(() => _schedules.add(schedule));
          _saveSchedules();
          _scheduleNotification(schedule);
        },
      ),
    );
  }

  void _scheduleNotification(MedicineSchedule schedule) {
    // Schedule notification for each time
    for (int i = 0; i < schedule.times.length; i++) {
      final time = schedule.times[i];
      NotificationService.scheduleMedicineReminder(
        id: schedule.id.hashCode + i,
        medicineName: schedule.name,
        dosage: schedule.dosage,
        time: time,
      );
    }
  }

  void _deleteSchedule(MedicineSchedule schedule) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Delete Medicine?', style: TextStyle(color: Colors.white)),
        content: Text('Remove ${schedule.name} from your schedule?', style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _schedules.remove(schedule));
      _saveSchedules();
      
      // Cancel notifications
      for (int i = 0; i < schedule.times.length; i++) {
        NotificationService.cancel(schedule.id.hashCode + i);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Medicine removed'), backgroundColor: Colors.orange),
        );
      }
    }
  }

  void _toggleTaken(MedicineSchedule schedule, int timeIndex) {
    setState(() {
      schedule.takenToday[timeIndex] = !schedule.takenToday[timeIndex];
    });
    _saveSchedules();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true, 
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('💊 Medicine Schedule', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
               NotificationService.showMedicineReminderNow(
                 medicineName: 'Test Medicine',
                 dosage: '1 pill',
               );
               ScaffoldMessenger.of(context).showSnackBar(
                 const SnackBar(
                   content: Text('🔔 Alarm request sent! Check tray.'),
                   behavior: SnackBarBehavior.floating,
                   backgroundColor: Color(0xFFEC4899),
                 ),
               );
            },
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (isDark ? Colors.white : const Color(0xFFEC4899)).withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.notifications_active, size: 20, color: isDark ? Colors.white : const Color(0xFFEC4899)),
            ),
            tooltip: 'Test Alarm',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // 1. Attractive Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF0F172A), const Color(0xFF1E293B), const Color(0xFF312E81)] // Deep blue/purple
                    : [
                        const Color(0xFFFFF1F2), // Rose 50
                        const Color(0xFFFCE7F3), // Pink 100
                        const Color(0xFFE0E7FF), // Indigo 100
                      ],
              ),
            ),
          ),
          
          // 2. Background Decorative Icons (Abstract)
          Positioned(
            top: -50,
            right: -50,
            child: Icon(Icons.medication, size: 300, color: (isDark ? Colors.white : const Color(0xFF6366F1)).withOpacity(0.05)),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: Icon(Icons.favorite, size: 300, color: (isDark ? Colors.white : const Color(0xFFEC4899)).withOpacity(0.05)),
          ),
          
          // 3. Content
          SafeArea(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _schedules.isEmpty
                    ? _buildEmptyState(isDark)
                    : _buildScheduleList(isDark),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addSchedule,
        backgroundColor: const Color(0xFFEC4899),
        elevation: 4,
        icon: const Icon(Icons.add_circle, color: Colors.white),
        label: const Text('Add Medicine', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.medication_outlined, size: 80, color: Colors.grey.withOpacity(0.3)),
          const SizedBox(height: 20),
          Text(
            'No medicines scheduled',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your medicines to get reminders',
            style: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _addSchedule,
            icon: const Icon(Icons.add),
            label: const Text('Add Medicine'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEC4899),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleList(bool isDark) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _schedules.length,
      itemBuilder: (context, index) {
        return _buildMedicineCard(_schedules[index], isDark);
      },
    );
  }

  Widget _buildMedicineCard(MedicineSchedule schedule, bool isDark) {
    final allTaken = schedule.takenToday.every((t) => t);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: allTaken ? Border.all(color: const Color(0xFF10B981), width: 2) : null,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          // Header
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEC4899).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.medication, color: Color(0xFFEC4899)),
            ),
            title: Text(
              schedule.name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
                decoration: allTaken ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Text(
              '${schedule.dosage} • ${schedule.frequency}',
              style: TextStyle(color: isDark ? Colors.white60 : Colors.grey),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _deleteSchedule(schedule),
            ),
          ),
          
          // Time slots
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(schedule.times.length, (i) {
                final time = schedule.times[i];
                final taken = schedule.takenToday[i];
                
                return GestureDetector(
                  onTap: () => _toggleTaken(schedule, i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: taken 
                          ? const Color(0xFF10B981)
                          : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9)),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: taken ? const Color(0xFF10B981) : const Color(0xFFEC4899).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          taken ? Icons.check_circle : Icons.access_time,
                          size: 18,
                          color: taken ? Colors.white : const Color(0xFFEC4899),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          time.format(context),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: taken ? Colors.white : (isDark ? Colors.white : const Color(0xFF1E293B)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          
          // Note if any
          if (schedule.notes.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.notes, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      schedule.notes,
                      style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.grey[600]),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// Add Medicine Sheet
class AddMedicineSheet extends StatefulWidget {
  final Function(MedicineSchedule) onAdd;

  const AddMedicineSheet({super.key, required this.onAdd});

  @override
  State<AddMedicineSheet> createState() => _AddMedicineSheetState();
}

class _AddMedicineSheetState extends State<AddMedicineSheet> {
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _notesController = TextEditingController();
  String _frequency = 'Once daily';
  List<TimeOfDay> _times = [const TimeOfDay(hour: 9, minute: 0)];

  final List<String> _frequencies = [
    'Once daily',
    'Twice daily',
    'Three times daily',
    'Every 8 hours',
    'Every 12 hours',
    'As needed',
  ];

  void _addTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      setState(() => _times.add(time));
    }
  }

  void _removeTime(int index) {
    if (_times.length > 1) {
      setState(() => _times.removeAt(index));
    }
  }

  void _submit() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter medicine name'), backgroundColor: Colors.red),
      );
      return;
    }

    final schedule = MedicineSchedule(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      dosage: _dosageController.text.isEmpty ? '1 tablet' : _dosageController.text,
      frequency: _frequency,
      times: _times,
      notes: _notesController.text,
      takenToday: List.filled(_times.length, false),
    );

    widget.onAdd(schedule);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${schedule.name} added with ${_times.length} reminder(s)'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            
            Text(
              '💊 Add Medicine',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
            ),
            
            const SizedBox(height: 20),
            
            // Medicine Name
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Medicine Name',
                hintText: 'e.g., Paracetamol',
                prefixIcon: const Icon(Icons.medication, color: Color(0xFFEC4899)),
                filled: true,
                fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Dosage
            TextField(
              controller: _dosageController,
              decoration: InputDecoration(
                labelText: 'Dosage',
                hintText: 'e.g., 1 tablet, 5ml',
                prefixIcon: const Icon(Icons.scale, color: Color(0xFF6366F1)),
                filled: true,
                fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Frequency
            DropdownButtonFormField<String>(
              value: _frequency,
              decoration: InputDecoration(
                labelText: 'Frequency',
                prefixIcon: const Icon(Icons.repeat, color: Color(0xFF10B981)),
                filled: true,
                fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              items: _frequencies.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
              onChanged: (v) => setState(() => _frequency = v!),
            ),
            
            const SizedBox(height: 20),
            
            // Times
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Reminder Times', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B))),
                TextButton.icon(
                  onPressed: _addTime,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Time'),
                ),
              ],
            ),
            
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_times.length, (i) {
                return Chip(
                  label: Text(_times[i].format(context), style: const TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: const Color(0xFFEC4899).withOpacity(0.1),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: _times.length > 1 ? () => _removeTime(i) : null,
                );
              }),
            ),
            
            const SizedBox(height: 16),
            
            // Notes
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'e.g., Take with food',
                prefixIcon: const Icon(Icons.notes, color: Colors.grey),
                filled: true,
                fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEC4899),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Add Medicine & Set Reminders', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Medicine Schedule Model
class MedicineSchedule {
  final String id;
  final String name;
  final String dosage;
  final String frequency;
  final List<TimeOfDay> times;
  final String notes;
  List<bool> takenToday;

  MedicineSchedule({
    required this.id,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.times,
    required this.notes,
    required this.takenToday,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'dosage': dosage,
    'frequency': frequency,
    'times': times.map((t) => '${t.hour}:${t.minute}').toList(),
    'notes': notes,
    'takenToday': takenToday,
  };

  factory MedicineSchedule.fromJson(Map<String, dynamic> json) {
    final timeStrings = (json['times'] as List).cast<String>();
    final times = timeStrings.map((t) {
      final parts = t.split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }).toList();
    
    return MedicineSchedule(
      id: json['id'],
      name: json['name'],
      dosage: json['dosage'],
      frequency: json['frequency'],
      times: times,
      notes: json['notes'] ?? '',
      takenToday: (json['takenToday'] as List).cast<bool>(),
    );
  }
}
