import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expscanner/data/repositories/theme_repository.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _reminderDays = 3;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _reminderDays = prefs.getInt('reminder_days') ?? 3;
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _soundEnabled = prefs.getBool('sound_enabled') ?? true;
      _vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;
      final hour = prefs.getInt('reminder_hour') ?? 9;
      final minute = prefs.getInt('reminder_minute') ?? 0;
      _reminderTime = TimeOfDay(hour: hour, minute: minute);
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('reminder_days', _reminderDays);
    await prefs.setBool('notifications_enabled', _notificationsEnabled);
    await prefs.setBool('sound_enabled', _soundEnabled);
    await prefs.setBool('vibration_enabled', _vibrationEnabled);
    await prefs.setInt('reminder_hour', _reminderTime.hour);
    await prefs.setInt('reminder_minute', _reminderTime.minute);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                : [const Color(0xFF6366F1).withOpacity(0.1), const Color(0xFFEC4899).withOpacity(0.05)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Appearance Section
            _buildSectionHeader('Appearance'),
            _buildSettingsCard([
              _buildDarkModeToggle(),
            ]),
            
            const SizedBox(height: 24),
            
            // Notifications Section
            _buildSectionHeader('Notifications'),
            _buildSettingsCard([
              _buildSwitchTile(
                'Enable Notifications',
                'Get alerts for expiring products',
                Icons.notifications_active,
                _notificationsEnabled,
                (value) {
                  setState(() => _notificationsEnabled = value);
                  _saveSettings();
                },
              ),
              const Divider(),
              _buildSwitchTile(
                'Sound',
                'Play sound with notifications',
                Icons.volume_up,
                _soundEnabled,
                (value) {
                  setState(() => _soundEnabled = value);
                  _saveSettings();
                },
              ),
              const Divider(),
              _buildSwitchTile(
                'Vibration',
                'Vibrate with notifications',
                Icons.vibration,
                _vibrationEnabled,
                (value) {
                  setState(() => _vibrationEnabled = value);
                  _saveSettings();
                },
              ),
            ]),
            
            const SizedBox(height: 24),
            
            // Reminder Settings Section
            _buildSectionHeader('Reminder Settings'),
            _buildSettingsCard([
              _buildReminderDaysTile(),
              const Divider(),
              _buildReminderTimeTile(),
            ]),
            
            const SizedBox(height: 24),
            
            // Data Management Section
            _buildSectionHeader('Data Management'),
            _buildSettingsCard([
              _buildActionTile(
                'Clear Expired Items',
                'Remove all expired products',
                Icons.delete_sweep,
                Colors.orange,
                () => _showClearExpiredDialog(),
              ),
              const Divider(),
              _buildActionTile(
                'Export Data',
                'Save your data as backup',
                Icons.download,
                Colors.blue,
                () => _showExportDialog(),
              ),
              const Divider(),
              _buildActionTile(
                'Reset All Data',
                'Delete all app data',
                Icons.warning,
                Colors.red,
                () => _showResetDialog(),
              ),
            ]),
            
            const SizedBox(height: 24),
            
            // About Section
            _buildSectionHeader('About'),
            _buildSettingsCard([
              _buildInfoTile('Version', '1.0.0', Icons.info_outline),
              const Divider(),
              _buildInfoTile('App Name', 'ExpirySense', Icons.app_shortcut),
            ]),
            
            const SizedBox(height: 24),
            
            // Developer Section
            _buildSectionHeader('Developer'),
            _buildSettingsCard([
              _buildInfoTile('Name', 'Aman Raj', Icons.person),
              const Divider(),
              _buildInfoTile('Phone', '8210330277', Icons.phone),
              const Divider(),
              _buildInfoTile('Email', 'alexaman000r@gmail.com', Icons.email),
              const Divider(),
              _buildInfoTile('Team', 'CODESKY', Icons.code),
            ]),
            
            const SizedBox(height: 40),

          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDarkModeToggle() {
    return Consumer<ThemeRepository>(
      builder: (context, themeRepo, _) {
        return ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              themeRepo.isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: const Color(0xFF6366F1),
            ),
          ),
          title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(themeRepo.isDarkMode ? 'Currently using dark theme' : 'Currently using light theme'),
          trailing: Switch(
            value: themeRepo.isDarkMode,
            onChanged: (_) => themeRepo.toggleTheme(),
            activeColor: const Color(0xFF6366F1),
          ),
        );
      },
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, IconData icon, bool value, Function(bool) onChanged) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF10B981).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: const Color(0xFF10B981)),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF10B981),
      ),
    );
  }

  Widget _buildReminderDaysTile() {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFEC4899).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.calendar_today, color: Color(0xFFEC4899)),
      ),
      title: const Text('Remind Before', style: TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('$_reminderDays days before expiry'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: _reminderDays > 1
                ? () {
                    setState(() => _reminderDays--);
                    _saveSettings();
                  }
                : null,
          ),
          Text('$_reminderDays', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: _reminderDays < 30
                ? () {
                    setState(() => _reminderDays++);
                    _saveSettings();
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildReminderTimeTile() {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFEC4899).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.access_time, color: Color(0xFFEC4899)),
      ),
      title: const Text('Reminder Time', style: TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('Daily at ${_reminderTime.format(context)}'),
      trailing: TextButton(
        onPressed: () async {
          final time = await showTimePicker(
            context: context,
            initialTime: _reminderTime,
          );
          if (time != null) {
            setState(() => _reminderTime = time);
            _saveSettings();
          }
        },
        child: const Text('CHANGE'),
      ),
    );
  }

  Widget _buildActionTile(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
    );
  }

  Widget _buildInfoTile(String title, String value, IconData icon) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.grey[600]),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: Text(value, style: TextStyle(color: Colors.grey[600])),
    );
  }

  void _showClearExpiredDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Expired Items?'),
        content: const Text('This will permanently remove all expired products from your list.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Expired items cleared!'), backgroundColor: Colors.green),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('CLEAR'),
          ),
        ],
      ),
    );
  }

  void _showExportDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export feature coming soon!'), backgroundColor: Colors.blue),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset All Data?'),
        content: const Text('This action cannot be undone. All your products and settings will be deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('RESET'),
          ),
        ],
      ),
    );
  }
}
