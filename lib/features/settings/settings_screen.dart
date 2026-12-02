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
    final hasPasscode = await _passcodeStorage.hasPasscode();
    if (!mounted) return;
    setState(() {
      _appLockEnabled = hasPasscode;
    });
  }

  Future<void> _changePasscode() async {
    final controller = TextEditingController();

    final passcode = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.panel,
        title: Text(
          'Change passcode',
          style: GoogleFonts.cormorantGaramond(
            color: AppColors.lightText,
            fontWeight: FontWeight.w600,
            fontSize: 24,
          ),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 6,
          autofocus: true,
          style: GoogleFonts.inter(color: AppColors.lightBody),
          decoration: InputDecoration(
            hintText: 'Enter 6-digit passcode',
            hintStyle: GoogleFonts.inter(color: AppColors.placeholder),
            filled: true,
            fillColor: AppColors.field,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (passcode == null || passcode.length != 6) return;
    await _passcodeStorage.savePasscode(passcode);
    if (!mounted) return;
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
                            onChanged: (value) {
                              setState(() => _appLockEnabled = value);
                            },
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
