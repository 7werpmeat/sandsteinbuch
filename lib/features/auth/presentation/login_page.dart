import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/context_l10n.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/utils/placeholder_scaffold.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScaffold(
      title: context.l10n.loginTitle,
      content: OutlinedButton(
        onPressed: () => context.go(RoutePaths.start),
        child: Text(context.l10n.returnToAppAction),
      ),
    );
  }
}
