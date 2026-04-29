import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// While the auth bloc restores any stored session the router parks here.
/// Once `AuthSignal.ready` flips true, `redirect()` bounces the user to
/// `/welcome` or `/home`.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.navyDeep,
      body: Center(
        child: Text(
          'Savorar',
          style: theme.textTheme.displayLarge?.copyWith(
            color: AppColors.whitePure,
            fontSize: 56,
          ),
        ),
      ),
    );
  }
}
