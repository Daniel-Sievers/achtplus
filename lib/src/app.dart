part of '../main.dart';

class AchtPlus extends StatelessWidget {
  const AchtPlus({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: '8+1',
        debugShowCheckedModeBanner: false,
        locale: const Locale('de', 'DE'),
        supportedLocales: const [Locale('de', 'DE')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: const ColorScheme.dark(
              primary: green, secondary: blue, surface: surface, error: red),
          scaffoldBackgroundColor: bg,
          dividerColor: line,
          inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: bg,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
        ),
        home: const Workspace(),
      );
}

class _DemoBanner extends StatelessWidget {
  const _DemoBanner();
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
          color: const Color(0xff302a20),
          borderRadius: BorderRadius.circular(9)),
      child: const Row(children: [
        Icon(Icons.science_outlined, color: gold, size: 16),
        SizedBox(width: 7),
        Expanded(
            child: Text('DEMO · Nur Testdaten · Kein dauerhafter Speicher',
                style: TextStyle(color: gold, fontSize: 11)))
      ]));
}
