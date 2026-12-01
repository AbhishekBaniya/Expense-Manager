import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_lock_controller.dart';

class AppLockGate extends GetView<AppLockController> {
  final Widget child;

  const AppLockGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!controller.isLocked.value) {
        return child;
      }
      return const _PinUnlockScreen();
    });
  }
}

class _PinUnlockScreen extends StatefulWidget {
  const _PinUnlockScreen();

  @override
  State<_PinUnlockScreen> createState() => _PinUnlockScreenState();
}

class _PinUnlockScreenState extends State<_PinUnlockScreen> {
  String _enteredPin = '';

  void _onDigitTap(String digit) async {
    if (_enteredPin.length >= 4) return;
    setState(() => _enteredPin += digit);

    if (_enteredPin.length == 4) {
      final lockCtrl = Get.find<AppLockController>();
      final ok = await lockCtrl.submitPin(_enteredPin);
      if (!ok && mounted) {
        setState(() => _enteredPin = '');
      }
    }
  }

  void _onBackspace() {
    if (_enteredPin.isEmpty) return;
    setState(() {
      _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lockCtrl = Get.find<AppLockController>();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 52, color: colors.primary),
            const SizedBox(height: 16),
            Text(
              'Expense Manager Locked',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Enter your 4-digit PIN to view financial data',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 28),

            // 4-Dot PIN Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                final filled = index < _enteredPin.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled ? colors.primary : colors.outlineVariant,
                  ),
                );
              }),
            ),

            const SizedBox(height: 12),
            Obx(
              () => Text(
                lockCtrl.errorMessage.value,
                style: TextStyle(color: colors.error, fontSize: 13),
              ),
            ),
            const SizedBox(height: 24),

            // Numeric Keypad
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 3,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.3,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  ...['1', '2', '3', '4', '5', '6', '7', '8', '9'].map(
                    (d) => _KeypadButton(label: d, onTap: () => _onDigitTap(d)),
                  ),
                  Obx(
                    () => lockCtrl.isBiometricsEnabled.value
                        ? IconButton(
                            icon: const Icon(Icons.fingerprint, size: 32),
                            onPressed: lockCtrl.tryBiometricUnlock,
                          )
                        : const SizedBox.shrink(),
                  ),
                  _KeypadButton(label: '0', onTap: () => _onDigitTap('0')),
                  IconButton(
                    icon: const Icon(Icons.backspace_outlined),
                    onPressed: _onBackspace,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeypadButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _KeypadButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: onTap,
      style: FilledButton.styleFrom(shape: const CircleBorder()),
      child: Text(
        label,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
    );
  }
}
