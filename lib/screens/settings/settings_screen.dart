import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/iptv_provider.dart';
import '../../services/auth_service.dart';
import '../../utils/constants.dart';
import '../../widgets/pin_dialog.dart';
import '../login/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();
  bool _hasParentalPin = false;

  @override
  void initState() {
    super.initState();
    _checkParentalPin();
  }

  Future<void> _checkParentalPin() async {
    final hasPin = await _authService.hasParentalPin();
    if (mounted) setState(() => _hasParentalPin = hasPin);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          _buildSectionHeader('Account'),
          _buildAccountInfo(auth),
          const Divider(color: AppColors.divider),
          _buildSectionHeader('Parental Controls'),
          _buildParentalControls(),
          const Divider(color: AppColors.divider),
          _buildSectionHeader('Data Management'),
          _buildDataManagement(),
          const Divider(color: AppColors.divider),
          _buildSectionHeader('About'),
          _buildAboutSection(),
          const SizedBox(height: 16),
          _buildLogoutButton(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildAccountInfo(AuthProvider auth) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.person, color: AppColors.textSecondary),
          title: const Text('Username', style: TextStyle(color: AppColors.textPrimary)),
          subtitle: Text(auth.username, style: const TextStyle(color: AppColors.textSecondary)),
        ),
        ListTile(
          leading: const Icon(Icons.dns, color: AppColors.textSecondary),
          title: const Text('Server', style: TextStyle(color: AppColors.textPrimary)),
          subtitle: Text(auth.serverUrl, style: const TextStyle(color: AppColors.textSecondary)),
        ),
        if (auth.userInfo != null) ...[
          ListTile(
            leading: const Icon(Icons.verified_user, color: AppColors.textSecondary),
            title: const Text('Status', style: TextStyle(color: AppColors.textPrimary)),
            subtitle: Text(
              auth.userInfo!.status,
              style: TextStyle(
                color: auth.userInfo!.isActive ? AppColors.success : AppColors.error,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today, color: AppColors.textSecondary),
            title: const Text('Expiration', style: TextStyle(color: AppColors.textPrimary)),
            subtitle: Text(
              auth.userInfo!.expirationDate,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.devices, color: AppColors.textSecondary),
            title: const Text('Max Connections', style: TextStyle(color: AppColors.textPrimary)),
            subtitle: Text(
              auth.userInfo!.maxConnections,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildParentalControls() {
    return Column(
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.lock, color: AppColors.textSecondary),
          title: const Text('PIN Lock', style: TextStyle(color: AppColors.textPrimary)),
          subtitle: Text(
            _hasParentalPin ? 'PIN is set' : 'No PIN configured',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          value: _hasParentalPin,
          activeColor: AppColors.primary,
          onChanged: (value) {
            if (value) {
              _setupPin();
            } else {
              _removePin();
            }
          },
        ),
        if (_hasParentalPin)
          ListTile(
            leading: const Icon(Icons.edit, color: AppColors.textSecondary),
            title: const Text('Change PIN', style: TextStyle(color: AppColors.textPrimary)),
            onTap: _changePin,
          ),
      ],
    );
  }

  Widget _buildDataManagement() {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.history, color: AppColors.textSecondary),
          title: const Text('Clear Watch History', style: TextStyle(color: AppColors.textPrimary)),
          subtitle: const Text('Remove all watch history', style: TextStyle(color: AppColors.textSecondary)),
          onTap: _clearHistory,
        ),
        ListTile(
          leading: const Icon(Icons.refresh, color: AppColors.textSecondary),
          title: const Text('Refresh All Content', style: TextStyle(color: AppColors.textPrimary)),
          subtitle: const Text('Reload channels, movies, and series', style: TextStyle(color: AppColors.textSecondary)),
          onTap: () {
            context.read<IptvProvider>().loadAllData();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Refreshing all content...')),
            );
          },
        ),
        ListTile(
          leading: const Icon(Icons.grid_view, color: AppColors.textSecondary),
          title: const Text('Refresh EPG', style: TextStyle(color: AppColors.textPrimary)),
          subtitle: const Text('Reload TV guide data', style: TextStyle(color: AppColors.textSecondary)),
          onTap: () {
            context.read<IptvProvider>().loadEpg(force: true);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Refreshing EPG data...')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return Column(
      children: [
        const ListTile(
          leading: Icon(Icons.info, color: AppColors.textSecondary),
          title: Text('App Version', style: TextStyle(color: AppColors.textPrimary)),
          subtitle: Text(AppConstants.appVersion, style: TextStyle(color: AppColors.textSecondary)),
        ),
        const ListTile(
          leading: Icon(Icons.code, color: AppColors.textSecondary),
          title: Text('Built with', style: TextStyle(color: AppColors.textPrimary)),
          subtitle: Text('Flutter + Xtream Codes API', style: TextStyle(color: AppColors.textSecondary)),
        ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ElevatedButton.icon(
        onPressed: _handleLogout,
        icon: const Icon(Icons.logout),
        label: const Text('Sign Out'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.error,
          padding: const EdgeInsets.symmetric(vertical: 14),
          minimumSize: const Size(double.infinity, 48),
        ),
      ),
    );
  }

  Future<void> _setupPin() async {
    final pin = await showPinDialog(
      context,
      title: 'Set PIN',
      subtitle: 'Create a 4-digit PIN for parental controls',
      isSetup: true,
    );
    if (pin != null && pin.length == 4) {
      await _authService.setParentalPin(pin);
      setState(() => _hasParentalPin = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PIN set successfully')),
        );
      }
    }
  }

  Future<void> _removePin() async {
    final pin = await showPinDialog(
      context,
      title: 'Enter PIN',
      subtitle: 'Enter your current PIN to disable it',
    );
    if (pin != null) {
      final isValid = await _authService.verifyParentalPin(pin);
      if (isValid) {
        await _authService.removeParentalPin();
        setState(() => _hasParentalPin = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PIN removed')),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Incorrect PIN'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _changePin() async {
    final currentPin = await showPinDialog(
      context,
      title: 'Current PIN',
      subtitle: 'Enter your current PIN',
    );
    if (currentPin == null) return;

    final isValid = await _authService.verifyParentalPin(currentPin);
    if (!isValid) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Incorrect PIN'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    if (!mounted) return;
    final newPin = await showPinDialog(
      context,
      title: 'New PIN',
      subtitle: 'Enter a new 4-digit PIN',
      isSetup: true,
    );
    if (newPin != null && newPin.length == 4) {
      await _authService.setParentalPin(newPin);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PIN changed successfully')),
        );
      }
    }
  }

  Future<void> _clearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Remove all watch history and continue watching data?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<IptvProvider>().clearHistory();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Watch history cleared')),
        );
      }
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<AuthProvider>().logout();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }
}
