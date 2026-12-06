import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants/support_links.dart';
import '../core/theme/osp_theme.dart';
import '../models/dpa_consent.dart';

/// Akceptacja umowy powierzenia przed założeniem jednostki na serwerze
/// (art. 28 RODO, docs/085). `null` — anulowano, jednostka nie powstaje.
///
/// Jednostka OSP jest administratorem danych, które jej członkowie wpisują;
/// autor aplikacji przechowuje je w jej imieniu. Umowę akceptuje osoba
/// upoważniona do reprezentowania jednostki — w aplikacji, a zapis trafia
/// na serwer razem z jednostką (decyzja Dawida z 27.11.2026).
///
/// Od fix/096: adres siedziby zawsze (podpowiedziany z adresu remizy —
/// [initialAddress]), KRS nieobowiązkowy, bez funkcji w jednostce.
Future<DpaConsent?> showDpaDialog(BuildContext context, String unitName,
        {String initialAddress = ''}) =>
    showDialog<DpaConsent>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          _DpaDialog(unitName: unitName, initialAddress: initialAddress),
    );

class _DpaDialog extends StatefulWidget {
  final String unitName;
  final String initialAddress;

  const _DpaDialog({required this.unitName, required this.initialAddress});

  @override
  State<_DpaDialog> createState() => _DpaDialogState();
}

class _DpaDialogState extends State<_DpaDialog> {
  final _form = GlobalKey<FormState>();
  late final _address = TextEditingController(text: widget.initialAddress);
  final _krs = TextEditingController();
  final _person = TextEditingController();
  bool _accepted = false;
  bool _acceptMissing = false;

  @override
  void dispose() {
    _address.dispose();
    _krs.dispose();
    _person.dispose();
    super.dispose();
  }

  void _submit() {
    final valid = _form.currentState!.validate();
    setState(() => _acceptMissing = !_accepted);
    if (!valid || !_accepted) return;
    Navigator.of(context).pop(DpaConsent(
      unitName: widget.unitName,
      address: _address.text.trim(),
      krs: _krs.text.trim().isEmpty ? null : DpaConsent.normalizeKrs(_krs.text),
      personName: _person.text.trim(),
    ));
  }

  String? _required(String? v) =>
      (v ?? '').trim().isEmpty ? 'Wpisz, żeby zaakceptować umowę' : null;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Umowa powierzenia danych'),
      content: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Dane jednostki — ratownicy, wyjazdy, przekazania mienia, '
                'ewidencja — będą na serwerze aplikacji. Ich administratorem '
                'jest jednostka, a autor aplikacji przechowuje je w jej '
                'imieniu na podstawie umowy powierzenia (art. 28 RODO). '
                'Umowę akceptuje osoba upoważniona do reprezentowania '
                'jednostki.',
                style: TextStyle(fontSize: 13),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => launchUrl(Uri.parse(kDpaUrl),
                      mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Przeczytaj umowę'),
                ),
              ),
              Text('Jednostka', style: TextStyle(color: Colors.grey[600])),
              Text(widget.unitName,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('address'),
                controller: _address,
                decoration: const InputDecoration(
                  labelText: 'Adres siedziby jednostki',
                  hintText: 'np. ul. Szkolna 1, 84-208 Kielno',
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: _required,
              ),
              TextFormField(
                key: const ValueKey('krs'),
                controller: _krs,
                decoration: const InputDecoration(
                  labelText: 'Numer KRS (jeśli jednostka ma)',
                  hintText: 'np. 0000123456',
                ),
                keyboardType: TextInputType.number,
                validator: (v) => (v ?? '').trim().isEmpty ||
                        DpaConsent.normalizeKrs(v!) != null
                    ? null
                    : 'Numer KRS ma do 10 cyfr',
              ),
              TextFormField(
                key: const ValueKey('person'),
                controller: _person,
                decoration: const InputDecoration(labelText: 'Imię i nazwisko'),
                textCapitalization: TextCapitalization.words,
                validator: _required,
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _accepted,
                onChanged: (v) => setState(() {
                  _accepted = v ?? false;
                  if (_accepted) _acceptMissing = false;
                }),
                title: const Text(
                  'Jestem upoważniony(-a) do reprezentowania jednostki '
                  'i w jej imieniu akceptuję umowę powierzenia '
                  '(wersja ${DpaConsent.version}).',
                  style: TextStyle(fontSize: 13),
                ),
                subtitle: _acceptMissing
                    ? const Text('Zaznacz, żeby założyć jednostkę',
                        style: TextStyle(color: OspTheme.danger, fontSize: 12))
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Anuluj'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Akceptuję'),
        ),
      ],
    );
  }
}
