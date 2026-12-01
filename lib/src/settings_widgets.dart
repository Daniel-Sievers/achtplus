part of '../main.dart';

class ModuleEditor extends StatefulWidget {
  final ModulePreferences preferences;
  final void Function(String, String) onSaved;
  const ModuleEditor(
      {super.key, required this.preferences, required this.onSaved});
  @override
  State<ModuleEditor> createState() => _ModuleEditorState();
}

class _ModuleEditorState extends State<ModuleEditor> {
  final form = GlobalKey<FormState>();
  late String title = widget.preferences.title;
  late String subtitle = widget.preferences.subtitle;
  @override
  Widget build(BuildContext context) => Form(
        key: form,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Darstellung',
              style: TextStyle(
                  color: widget.preferences.accent,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextFormField(
              key: const ValueKey('module-title'),
              initialValue: title,
              maxLength: 32,
              decoration: const InputDecoration(labelText: 'Name des Moduls'),
              onChanged: (v) => title = v,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Bitte einen Namen eingeben'
                  : null),
          const SizedBox(height: 8),
          TextFormField(
              initialValue: subtitle,
              maxLength: 60,
              decoration: const InputDecoration(labelText: 'Untertitel'),
              onChanged: (v) => subtitle = v),
          FilledButton(
              onPressed: () {
                if (!form.currentState!.validate()) return;
                widget.onSaved(title.trim(), subtitle.trim());
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Darstellung übernommen (Demo)')));
              },
              child: const Text('Darstellung übernehmen')),
        ]),
      );
}

class CategoryDraft {
  final String name;
  final Color color;
  const CategoryDraft(this.name, this.color);
}

class CategoryEditor extends StatefulWidget {
  final FinanceCategory? existing;
  final bool Function(String) isNameAvailable;
  const CategoryEditor(
      {super.key, required this.existing, required this.isNameAvailable});
  @override
  State<CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends State<CategoryEditor> {
  final form = GlobalKey<FormState>();
  late String name = widget.existing?.name ?? '';
  late Color color = widget.existing?.color ?? gold;
  static const palette = [
    (gold, 'Gelb'),
    (blue, 'Blau'),
    (violet, 'Violett'),
    (green, 'Grün'),
    (red, 'Rot'),
    (Color(0xffef9b65), 'Orange'),
    (Color(0xff70d6d1), 'Türkis'),
    (muted, 'Grau')
  ];
  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.existing == null
            ? 'Neue Kategorie'
            : 'Kategorie bearbeiten'),
        scrollable: true,
        content: Form(
            key: form,
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                      key: const ValueKey('category-name'),
                      initialValue: name,
                      maxLength: 32,
                      decoration:
                          const InputDecoration(labelText: 'Kategoriename'),
                      onChanged: (v) => name = v,
                      validator: (v) => v == null || !widget.isNameAvailable(v)
                          ? 'Name fehlt oder ist bereits vergeben'
                          : null),
                  const SizedBox(height: 8),
                  const Text('Farbe'),
                  const SizedBox(height: 8),
                  Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: palette
                          .map((e) => ChoiceChip(
                                label: Text(e.$2),
                                avatar:
                                    Icon(Icons.circle, color: e.$1, size: 16),
                                selected: color == e.$1,
                                onSelected: (_) => setState(() => color = e.$1),
                              ))
                          .toList()),
                ])),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Abbrechen')),
          FilledButton(
              onPressed: () {
                if (form.currentState!.validate())
                  Navigator.pop(context, CategoryDraft(name.trim(), color));
              },
              child: const Text('Übernehmen'))
        ],
      );
}
