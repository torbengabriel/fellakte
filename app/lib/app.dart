import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'features/pets/view/pets_page.dart';
import 'l10n/app_localizations.dart';

class FellakteApp extends StatelessWidget {
  const FellakteApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: const PetsPage(),
  );
}
