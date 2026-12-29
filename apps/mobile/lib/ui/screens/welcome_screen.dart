import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/scope.dart';
import '../l10n.dart';
import '../paths.dart';
import '../widgets/choice_card.dart';
import '../widgets/language_picker.dart';

/// The first screen of the app: a language, and one question. Customers look around without an account.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, window) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: window.maxHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const LanguagePicker(),
                        const SizedBox(height: 28),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Image.asset('assets/brand/icon.png', height: 64, excludeFromSemantics: true),
                        ),
                        const SizedBox(height: 16),
                        Semantics(header: true, child: Text(l.homeTitle, style: theme.textTheme.headlineMedium)),
                        const SizedBox(height: 8),
                        Text(l.appWelcome, style: theme.textTheme.bodyLarge),
                        const SizedBox(height: 20),
                        ChoiceCard(
                          icon: Icons.search,
                          title: l.authRoleCustomer,
                          text: l.authRoleCustomerText,
                          onTap: context.view.showCustomer,
                        ),
                        const SizedBox(height: 12),
                        ChoiceCard(
                          icon: Icons.handyman_outlined,
                          title: l.authRoleProvider,
                          text: l.authRoleProviderText,
                          onTap: () => context.push(registerPath(onboardingPath)),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l.appChangeLater,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        TextButton(onPressed: () => context.push('/login'), child: Text(l.appHaveAccount)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
