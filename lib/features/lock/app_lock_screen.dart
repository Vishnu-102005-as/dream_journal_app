import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/screen_size.dart';
import 'passcode_storage.dart';
import 'widgets/lock_widgets.dart';

enum _LockStage {
  loading,
  setup,
  confirm,
  unlock,
}

class AppLockScreen extends StatefulWidget {
  const AppLockScreen({
    required this.onUnlocked,
    super.key,
  });

  final VoidCallback onUnlocked;

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  final PasscodeStorage _storage = PasscodeStorage();

  String _digits = '';
  String? _firstPasscode;
  String? _message;
  _LockStage _stage = _LockStage.loading;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadStage();
  }

  Future<void> _loadStage() async {
    final hasPasscode = await _storage.hasPasscode();
    if (!mounted) return;

    setState(() {
      _stage = hasPasscode ? _LockStage.unlock : _LockStage.setup;
    });
  }

  String get _prompt {
    switch (_stage) {
      case _LockStage.setup:
        return 'Set a 6-digit passcode';
      case _LockStage.confirm:
        return 'Re-enter your passcode';
      case _LockStage.unlock:
        return 'Enter your passcode';
      case _LockStage.loading:
        return '';
    }
  }

  Future<void> _handleKey(String key) async {
    if (_busy || _stage == _LockStage.loading) return;

    if (key == 'delete') {
      if (_digits.isNotEmpty) {
        setState(() {
          _digits = _digits.substring(0, _digits.length - 1);
          _message = null;
        });
      }
      return;
    }

    if (_digits.length >= PasscodeIndicators.digitCount) return;

    final nextDigits = '$_digits$key';

    setState(() {
      _digits = nextDigits;
      _message = null;
    });

    if (nextDigits.length == PasscodeIndicators.digitCount) {
      await _processPasscode(nextDigits);
    }
  }

  Future<void> _processPasscode(String passcode) async {
    _busy = true;

    try {
      switch (_stage) {
        case _LockStage.setup:
          setState(() {
            _firstPasscode = passcode;
            _digits = '';
            _stage = _LockStage.confirm;
          });
          break;

        case _LockStage.confirm:
          if (passcode != _firstPasscode) {
            setState(() {
              _digits = '';
              _firstPasscode = null;
              _stage = _LockStage.setup;
              _message = 'Passcodes did not match. Try again.';
            });
            break;
          }

          await _storage.savePasscode(passcode);
          if (!mounted) return;
          widget.onUnlocked();
          break;

        case _LockStage.unlock:
          final matches = await _storage.verifyPasscode(passcode);
          if (!mounted) return;

          if (matches) {
            widget.onUnlocked();
          } else {
            setState(() {
              _digits = '';
              _message = 'Incorrect passcode. Try again.';
            });
          }
          break;

        case _LockStage.loading:
          break;
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);

    return Scaffold(
      body: AppLockBackground(
        child: _stage == _LockStage.loading
            ? Center(
                child: SizedBox(
                  width: ScreenSize.width(context, 0.072),
                  height: ScreenSize.width(context, 0.072),
                  child: const CircularProgressIndicator(
                    color: AppColors.activeTab,
                  ),
                ),
              )
            : Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ScreenSize.width(context, 0.06),
                ),
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    const LockBrandHeader(),
                    SizedBox(height: ScreenSize.height(context, 0.026)),
                    Text(
                      _prompt,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: AppColors.darkMuted,
                        fontSize: textScaler.scale(
                          ScreenSize.width(context, 0.033),
                        ),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: ScreenSize.height(context, 0.019)),
                    PasscodeIndicators(enteredCount: _digits.length),
                    SizedBox(
                      height: ScreenSize.height(context, 0.04),
                      child: Center(
                        child: _message == null
                            ? const SizedBox.shrink()
                            : Text(
                                _message!,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  color: AppColors.darkMuted4,
                                  fontSize: textScaler.scale(
                                    ScreenSize.width(context, 0.031),
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const Spacer(),
                    PasscodeKeypad(onKeyPressed: _handleKey),
                    SizedBox(height: ScreenSize.height(context, 0.08)),
                  ],
                ),
              ),
      ),
    );
  }
}
