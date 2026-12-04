import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants/support_links.dart';

/// Informacja przy logowaniu, że korzystanie z aplikacji oznacza akceptację
/// regulaminu, z linkami do regulaminu i polityki prywatności (docs/095).
///
/// Regulamin trzeba udostępnić przed zawarciem umowy (art. 8 ustawy
/// o świadczeniu usług drogą elektroniczną), dlatego link jest tuż przy
/// przycisku logowania, a nie tylko w „O aplikacji".
class TermsNotice extends StatelessWidget {
  const TermsNotice({super.key});

  Future<void> _open(BuildContext context, String url) async {
    if (!await launchUrl(Uri.parse(url),
        mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Nie udało się otworzyć strony: $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Korzystając z aplikacji, akceptujesz jej regulamin.',
          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
          textAlign: TextAlign.center,
        ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            TextButton(
              onPressed: () => _open(context, kTermsUrl),
              child: const Text('Regulamin'),
            ),
            TextButton(
              onPressed: () => _open(context, kPrivacyPolicyUrl),
              child: const Text('Polityka prywatności'),
            ),
          ],
        ),
      ],
    );
  }
}
