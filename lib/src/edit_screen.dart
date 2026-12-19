import 'package:material_ui/material_ui.dart';

import 'scholarship.dart';

/// Add a new scholarship or edit one that exists.
class EditScreen extends StatefulWidget {
  const EditScreen({super.key, this.existing});

  final Scholarship? existing;

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _country;
  late final TextEditingController _link;
  late final TextEditingController _notes;
  late DateTime _deadline;
  late AppStatus _status;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _country = TextEditingController(text: e?.country ?? '');
    _link = TextEditingController(text: e?.link ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _deadline = e?.deadline ?? DateTime.now().add(const Duration(days: 30));
    _status = e?.status ?? AppStatus.planning;
  }

  @override
  void dispose() {
    _name.dispose();
    _country.dispose();
    _link.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final id = widget.existing?.id ??
        DateTime.now().microsecondsSinceEpoch.toString();
    Navigator.of(context).pop(Scholarship(
      id: id,
      name: _name.text.trim(),
      country: _country.text.trim(),
      deadline: _deadline,
      status: _status,
      link: _link.text.trim(),
      notes: _notes.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final d = _deadline;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add scholarship' : 'Edit'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('name'),
              controller: _name,
              decoration: const InputDecoration(labelText: 'Scholarship name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
            ),
            TextFormField(
              controller: _country,
              decoration: const InputDecoration(labelText: 'Country'),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Deadline'),
              subtitle: Text('${d.year}-${d.month.toString().padLeft(2, '0')}'
                  '-${d.day.toString().padLeft(2, '0')}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            DropdownButtonFormField<AppStatus>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: [
                for (final s in AppStatus.values)
                  DropdownMenuItem(value: s, child: Text(s.label)),
              ],
              onChanged: (s) => setState(() => _status = s ?? _status),
            ),
            TextFormField(
              controller: _link,
              decoration: const InputDecoration(labelText: 'Website link'),
              keyboardType: TextInputType.url,
            ),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(
                  labelText: 'Notes (documents needed, contacts...)'),
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }
}
