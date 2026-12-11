import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';
import 'package:bustrack/features/passenger/presentation/passenger_providers.dart';

class PassengerSettingsAndFeedbackView extends ConsumerStatefulWidget {
  const PassengerSettingsAndFeedbackView({super.key});

  @override
  ConsumerState<PassengerSettingsAndFeedbackView> createState() =>
      _PassengerSettingsAndFeedbackViewState();
}

class _PassengerSettingsAndFeedbackViewState
    extends ConsumerState<PassengerSettingsAndFeedbackView> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _feedbackCtrl = TextEditingController();
  bool _pushEnabled = true;
  bool _savingProfile = false;
  bool _sendingFeedback = false;
  bool _hydrated = false;

  @override
  void initState() {
    super.initState();
    _loadNotifPref();
  }

  Future<void> _loadNotifPref() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _pushEnabled = prefs.getBool('push_enabled') ?? true);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _feedbackCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final useMiles = ref.watch(useMilesProvider);

    if (user != null && !_hydrated) {
      _hydrated = true;
      _nameCtrl.text = user.name;
      _phoneCtrl.text = user.phone ?? '';
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 108),
      children: [
        Text(
          'Profile',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.5),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Profile',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Display Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _savingProfile
                      ? null
                      : () async {
                          setState(() => _savingProfile = true);
                          try {
                            await ref
                                .read(authRepositoryProvider)
                                .updateProfile(
                                  name: _nameCtrl.text.trim(),
                                  phone: _phoneCtrl.text.trim(),
                                );
                            ref.invalidate(currentUserProvider);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Profile updated.'),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(extractApiError(e))),
                              );
                            }
                          } finally {
                            if (mounted) setState(() => _savingProfile = false);
                          }
                        },
                  child: Text(_savingProfile ? 'Saving...' : 'Save Profile'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Push Arrival & Delay Alerts'),
                value: _pushEnabled,
                onChanged: (v) async {
                  setState(() => _pushEnabled = v);
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('push_enabled', v);
                },
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('Language'),
                trailing: DropdownButton<String>(
                  value: locale.languageCode,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text('English')),
                    DropdownMenuItem(
                      value: 'hi',
                      child: Text('हिन्दी (Hindi)'),
                    ),
                    DropdownMenuItem(
                      value: 'pa',
                      child: Text('ਪੰਜਾਬੀ (Punjabi)'),
                    ),
                  ],
                  onChanged: (code) async {
                    if (code == null) return;
                    await ref
                        .read(localeProvider.notifier)
                        .setLocale(Locale(code));
                    try {
                      await ref
                          .read(authRepositoryProvider)
                          .updateProfile(language: code);
                    } catch (_) {}
                  },
                ),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('Theme'),
                trailing: DropdownButton<ThemeMode>(
                  value: themeMode,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text('System'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text('Light'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text('Dark'),
                    ),
                  ],
                  onChanged: (m) {
                    if (m != null) {
                      ref.read(themeModeProvider.notifier).setThemeMode(m);
                    }
                  },
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Use Miles instead of Kilometers'),
                value: useMiles,
                onChanged: (v) =>
                    ref.read(useMilesProvider.notifier).setUseMiles(v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Report Issue / Feedback to Admin',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _feedbackCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Describe a stop issue, missing route, or app feedback...',
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed: _sendingFeedback
                      ? null
                      : () async {
                          if (_feedbackCtrl.text.trim().length < 4) return;
                          setState(() => _sendingFeedback = true);
                          try {
                            await ref
                                .read(passengerRepositoryProvider)
                                .submitFeedback(
                                  message: _feedbackCtrl.text.trim(),
                                );
                            _feedbackCtrl.clear();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Thank you! Sent to Fleet Admin.',
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(extractApiError(e))),
                              );
                            }
                          } finally {
                            if (mounted) {
                              setState(() => _sendingFeedback = false);
                            }
                          }
                        },
                  child: Text(
                    _sendingFeedback ? 'Sending...' : 'Submit Feedback',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
