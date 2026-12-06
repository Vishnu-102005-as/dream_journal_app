import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/screen_size.dart';
import '../../data/local/local_journal_store.dart';
import '../lock/passcode_storage.dart';
import 'widgets/settings_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    this.journalStore,
    super.key,
  });

  final LocalJournalStore? journalStore;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final PasscodeStorage _passcodeStorage = PasscodeStorage();

  bool _appLockEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadLockStatus();
  }

  Future<void> _loadLockStatus() async {
    final enabled = await _passcodeStorage.isAppLockEnabled();
    if (!mounted) return;
    setState(() {
      _appLockEnabled = enabled;
    });
  }

  Future<void> _toggleAppLock(bool value) async {
    setState(() => _appLockEnabled = value);
    await _passcodeStorage.setAppLockEnabled(value);
  }

  Future<void> _changePasscode() async {
    final hasExisting = await _passcodeStorage.hasPasscode();
    if (!mounted) return;

    final currentController = TextEditingController();
    final nextController = TextEditingController();
    final confirmController = TextEditingController();
    String? errorMessage;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.panel,
          title: Text(
            'Change passcode',
            style: GoogleFonts.cormorantGaramond(
              color: AppColors.lightText,
              fontWeight: FontWeight.w600,
              fontSize: 24,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasExisting) ...[
                _PasscodeField(
                  controller: currentController,
                  hint: 'Current 6-digit passcode',
                ),
                SizedBox(height: ScreenSize.height(context, 0.01)),
              ],
              _PasscodeField(
                controller: nextController,
                hint: 'New 6-digit passcode',
              ),
              SizedBox(height: ScreenSize.height(context, 0.01)),
              _PasscodeField(
                controller: confirmController,
                hint: 'Confirm new passcode',
              ),
              if (errorMessage != null) ...[
                SizedBox(height: ScreenSize.height(context, 0.008)),
                Text(
                  errorMessage!,
                  style: GoogleFonts.inter(
                    color: Colors.red.shade700,
                    fontSize: ScreenSize.width(context, 0.03),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () async {
                if (hasExisting) {
                  final ok = await _passcodeStorage.verifyPasscode(
                    currentController.text.trim(),
                  );
                  if (!ok) {
                    setDialogState(
                      () => errorMessage = 'Current passcode is incorrect.',
                    );
                    return;
                  }
                }
                final next = nextController.text.trim();
                final confirm = confirmController.text.trim();
                if (next.length != 6 || int.tryParse(next) == null) {
                  setDialogState(
                    () => errorMessage = 'Enter a valid 6-digit passcode.',
                  );
                  return;
                }
                if (next != confirm) {
                  setDialogState(
                    () => errorMessage = 'New passcodes do not match.',
                  );
                  return;
                }
                await _passcodeStorage.savePasscode(next);
                await _passcodeStorage.setAppLockEnabled(true);
                if (!context.mounted) return;
                Navigator.of(context).pop(true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved != true || !mounted) return;
    setState(() => _appLockEnabled = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Passcode updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: AppColors.darkBackgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              ScreenSize.width(context, 0.045),
              ScreenSize.height(context, 0.015),
              ScreenSize.width(context, 0.045),
              ScreenSize.height(context, 0.02),
            ),
            child: Column(
              children: [
                SettingsHeader(
                  onBackTap: () => Navigator.of(context).pop(),
                ),
                SizedBox(height: ScreenSize.height(context, 0.02)),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      ScreenSize.width(context, 0.045),
                      ScreenSize.height(context, 0.022),
                      ScreenSize.width(context, 0.045),
                      ScreenSize.height(context, 0.022),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.panel,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SettingsSectionTitle(
                            icon: Icons.lock_outline_rounded,
                            title: 'App lock',
                          ),
                          SizedBox(height: ScreenSize.height(context, 0.012)),
                          SettingsToggleTile(
                            title: 'App lock',
                            subtitle:
                                'Require a passcode to open Dream Journal',
                            value: _appLockEnabled,
                            onChanged: _toggleAppLock,
                          ),
                          SizedBox(height: ScreenSize.height(context, 0.024)),
                          const SettingsSectionTitle(
                            icon: Icons.vpn_key_outlined,
                            title: 'Passcode',
                          ),
                          SizedBox(height: ScreenSize.height(context, 0.012)),
                          SettingsActionTile(
                            title: 'Change passcode',
                            onTap: _changePasscode,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PasscodeField extends StatelessWidget {
  const _PasscodeField({
    required this.controller,
    required this.hint,
  });

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      obscureText: true,
      maxLength: 6,
      style: GoogleFonts.inter(color: AppColors.lightBody),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(color: AppColors.placeholder),
        counterText: '',
        filled: true,
        fillColor: AppColors.field,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }
}
