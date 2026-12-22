import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/constants.dart';
import '../../core/theme/osp_icons.dart';
import '../../core/theme/osp_theme.dart';
import '../../services/error_log.dart';
import '../../widgets/navigation.dart';
import '../../widgets/shared_account_guide.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  /// Przy zgłoszeniu problemu treść e-maila dostaje wersję aplikacji
  /// i ostatnie błędy z dziennika na telefonie (fix/087) — użytkownik widzi
  /// je przed wysłaniem i może usunąć.
  Future<void> _launchEmail(BuildContext context, String subject,
      {bool withErrorLog = false}) async {
    var body = '';
    if (withErrorLog) {
      var version = '';
      try {
        version = (await PackageInfo.fromPlatform()).version;
      } catch (_) {}
      final log = ErrorLog.forReport();
      body = 'Opis problemu:\n\n\n'
          '— Poniżej dane dla autora aplikacji (możesz je usunąć) —\n'
          'Wersja aplikacji: $version\n'
          '${log.isEmpty ? 'Dziennik błędów: pusty' : 'Ostatnie błędy:\n$log'}';
    }
    // Kodowanie ręczne, a nie queryParameters: te zamieniają spacje na
    // „+", które część aplikacji pocztowych pokazuje dosłownie.
    final uri = Uri(
      scheme: 'mailto',
      path: kContactEmail,
      query: [
        'subject=${Uri.encodeComponent(subject)}',
        if (body.isNotEmpty) 'body=${Uri.encodeComponent(body)}',
      ].join('&'),
    );
    if (!await launchUrl(uri)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nie udało się otworzyć klienta email')),
        );
      }
    }
  }

  /// Adres zbiórki „na kawę" — wystarczy wpisać tu link i przycisk zaczyna
  /// działać, bez zmian w pozostałym kodzie.
  ///
  /// Link zewnętrzny, **nie** płatność w aplikacji — płatność wewnątrz
  /// aplikacji wchodzi w regulamin rozliczeń Google, czyli dokładnie tę
  /// komplikację, dla której uniknięcia zrezygnowaliśmy z reklam.
  static const String _coffeeUrl = kCoffeeUrl;

  Future<void> _launchCoffee(BuildContext context) async {
    // Dopóki adres nie jest ustawiony, przycisk jest widoczny, ale mówi wprost,
    // że zbiórki jeszcze nie ma — zamiast prowadzić donikąd albo udawać błąd.
    if (_coffeeUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(kCoffeeNotReadyMessage),
        ),
      );
      return;
    }
    if (!await launchUrl(
      Uri.parse(_coffeeUrl),
      mode: LaunchMode.externalApplication,
    )) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nie udało się otworzyć strony')),
        );
      }
    }
  }

  /// Strona w przeglądarce — np. polityka prywatności.
  Future<void> _openPage(BuildContext context, String url) async {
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('O aplikacji'),
        actions: const [HomeButton()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              const Icon(
                Icons.local_fire_department,
                size: 64,
                color: OspTheme.primaryRed,
              ),
              const SizedBox(height: 12),
              Text(
                'Raporty OSP',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              FutureBuilder<PackageInfo>(
                future: PackageInfo.fromPlatform(),
                builder: (context, snapshot) {
                  final version = snapshot.data?.version ?? '...';
                  final build = snapshot.data?.buildNumber ?? '';
                  return Text(
                    'Wersja $version${build.isNotEmpty ? ' ($build)' : ''}',
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  );
                },
              ),
              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 16),

              // --- Do czego służy ---
              Text(
                'Do czego służy',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Aplikacja dla Ochotniczych Straży Pożarnych — do wypełniania '
                'na miejscu zdarzenia dokumentów wymaganych po działaniach '
                'ratowniczych oraz do prowadzenia ewidencji przejazdów '
                'pojazdów:',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 12),
              const _DocumentItem(
                title: 'Potwierdzenie udziału w działaniu ratowniczym',
                description:
                    'Kto brał udział, jakimi pojazdami, w jakich godzinach '
                    'i przy jakim zagrożeniu.',
              ),
              const _DocumentItem(
                title: 'Potwierdzenie przekazania terenu, obiektu lub mienia',
                description:
                    'Komu przekazano nadzór nad miejscem zdarzenia po '
                    'zakończeniu działań (§ 21 ust. 2 pkt 2 rozporządzenia '
                    'MSWiA z 17 września 2021 r.).',
              ),
              const _DocumentItem(
                title: 'Miesięczna karta drogowa pojazdu',
                description:
                    'Ewidencja wszystkich przejazdów — alarmowych, '
                    'gospodarczych i tankowania — z licznikiem, trasą '
                    'i czasem pracy urządzeń specjalnych. Jedna karta '
                    'na pojazd i miesiąc, do wydruku dla gminy.',
              ),
              const _DocumentItem(
                title: 'Miesięczna karta pracy sprzętu silnikowego',
                description:
                    'Osobna karta dla każdego urządzenia z własnym silnikiem '
                    '(pilarka, agregat, motopompa): praca przy akcjach '
                    'i ćwiczeniach zbiera się sama z przejazdów, rozruchy '
                    'kontrolne dopisujesz jednym wpisem dla całego sprzętu.',
              ),
              const SizedBox(height: 12),
              const Text(
                'Dokumenty powstają w układzie zgodnym z papierowymi '
                'formularzami. Potwierdzenia mają format A5 i drukują się po '
                'dwa na kartce A4, do rozcięcia wzdłuż przerywanej linii. '
                'Przekazanie mienia wychodzi w dwóch egzemplarzach: dla '
                'odbiorcy i dla straży. W Ustawieniach → Drukowanie zmienisz '
                'liczbę egzemplarzy i wybierzesz, czy kilka wozów ma być na '
                'jednej karcie wyjazdu, czy na osobnych. Karty drogowe i karty pracy sprzętu '
                'wyglądają jak papierowe karty gminy: karta drogowa to kartka '
                'A4 składana na pół (druk dwustronny, obracanie wzdłuż '
                'krótszej krawędzi), karty pracy — po dwie A5 na kartce. '
                'Możesz je też wysłać w Excelu, żeby przed oddaniem w gminie '
                'poprawić je na komputerze.\n\n'
                'Aplikacja prowadzi też ewidencję ratowników (z terminami '
                'badań lekarskich), pojazdów i sprzętu, liczy roczne statystyki '
                'i synchronizuje dane między urządzeniami całej jednostki.\n\n'
                'Jest darmowa i nie wyświetla reklam. Dane jednostki są na '
                'Twoim telefonie i na serwerze aplikacji (Google Firebase, '
                'w Warszawie) — widzą je tylko członkowie jednostki.\n\n'
                'Konto Google służy tylko do logowania: aplikacja dostaje '
                'adres e-mail i imię, bez dostępu do Dysku i poczty.\n\n'
                'Dane z aplikacji nie trafiają do kopii zapasowej telefonu na '
                'Twoim koncie Google. Kto odchodzi z jednostki albo oddaje '
                'telefon, usunie je w Ustawieniach → Konto Google '
                'i synchronizacja: „Wyloguj" → „Wyloguj i usuń dane" — na '
                'serwerze jednostki zostają.',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // --- Jak korzystać ---
              Text(
                'Jak korzystać',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const _HowToItem(
                icon: Icons.settings,
                title: 'Na początek: nazwa jednostki',
                description:
                    'W Ustawieniach → Jednostka wpisz pełną nazwę tak, jak '
                    'ma widnieć na dokumentach, np. „Ochotnicza Straż '
                    'Pożarna w Kielnie".',
              ),
              const _HowToItem(
                icon: Icons.fire_truck,
                title: 'Dodaj pojazdy',
                description:
                    'Wprowadź pojazdy swojej jednostki (marka, typ, rodzaj, '
                    'numer operacyjny, rejestracja). Normy zużycia paliwa '
                    'z „Danych do karty drogowej" wypełnią rozliczenie '
                    'paliwa na karcie.',
              ),
              const _HowToItem(
                icon: OspIcons.circularSaw,
                title: 'Dodaj sprzęt',
                description:
                    'Pilarki, agregaty, autopompy — przypisane do wozów. '
                    'Sprzęt z własnym silnikiem dostaje miesięczną kartę '
                    'pracy, a zasilany z wozu liczy się na karcie drogowej. '
                    'W formularzu przejazdu wybierzesz, co pracowało.',
              ),
              const _HowToItem(
                icon: Icons.people,
                title: 'Dodaj ratowników',
                description:
                    'Wprowadź strażaków z jednostki (imię, nazwisko, '
                    'funkcja). Możesz zapisać termin ważności badań '
                    'lekarskich — aplikacja ostrzeże przy układaniu '
                    'zastępu.',
              ),
              const _HowToItem(
                icon: Icons.add_circle,
                title: 'Dodaj wyjazd',
                description:
                    'Wypełnij datę, godziny, adres, rodzaj zagrożenia '
                    'i skład zastępu. Adres podpowie przycisk „Wstaw adres '
                    'z GPS" — zawsze możesz go poprawić.',
              ),
              const _HowToItem(
                icon: Icons.inventory_2,
                title: 'Dodaj przekazanie mienia',
                description:
                    'Gdy przekazujesz teren, obiekt lub mienie pod nadzór '
                    'właścicielowi, policji czy innej służbie. Możesz '
                    'powiązać je z wyjazdem — dane zdarzenia uzupełnią się '
                    'same.',
              ),
              const _HowToItem(
                icon: Icons.edit_road,
                title: 'Ewidencja przejazdów',
                description:
                    'Wyjazd alarmowy dopisuje się tu sam po zapisaniu '
                    'raportu — zostaje uzupełnić stan licznika po powrocie. '
                    'Gospodarcze i tankowanie dodajesz ręcznie. Stan licznika '
                    'przed wyjazdem podstawia się z poprzedniego przejazdu, '
                    'więc wpisujesz tylko jedną liczbę, a pod licznikiem — '
                    'jaki sprzęt pracował i ile minut. Przyciski pod tytułem '
                    'drukują albo wysyłają wszystkie karty miesiąca naraz '
                    '(każdy pojazd i każde urządzenie, także nieużywane) albo '
                    'tylko kartę wybranego pojazdu.',
              ),
              const _HowToItem(
                icon: Icons.print,
                title: 'Drukuj lub wyślij',
                description:
                    'Przyciski są zawsze w tym samym miejscu — na jasnym '
                    'pasku pod tytułem dokumentu: „Drukuj Wi-Fi" (każda '
                    'drukarka widoczna w systemie Android, także na kablu), '
                    '„Drukuj Bluetooth" (przenośna drukarka) i „Wyślij" '
                    '— PDF-em mailem lub komunikatorem. Tam też „Edytuj" '
                    'i „Usuń".',
              ),
              const _HowToItem(
                icon: Icons.table_view,
                title: 'Karta w Excelu',
                description:
                    'Karty wyślesz też przyciskiem „Excel" — np. sobie na '
                    'maila, żeby poprawić je na komputerze przed oddaniem '
                    'w gminie. Arkusz ma ten sam układ co wydruk: każda strona '
                    'karty to osobny arkusz, który drukuje się na jednej '
                    'kartce A4.',
              ),
              const _HowToItem(
                icon: Icons.bar_chart,
                title: 'Statystyki',
                description:
                    'Przeglądaj roczne statystyki wyjazdów — '
                    'udział strażaków, kategorie zagrożeń i łączny czas '
                    'działań. Zestawienie wydrukujesz (także przez '
                    'Bluetooth) albo wyślesz jako PDF.',
              ),
              const _HowToItem(
                icon: Icons.cloud_sync,
                title: 'Synchronizacja',
                description:
                    'Zaloguj się kontem Google i dołącz do jednostki — '
                    'wyjazdy, przekazania i ewidencja trafiają na wszystkie '
                    'jej urządzenia.',
              ),
              const _HowToItem(
                icon: Icons.tablet_android,
                title: 'Tablet w samochodzie',
                description:
                    'Na wspólnym urządzeniu loguje się konto jednostki. Gdy '
                    'administrator oznaczy je jako wspólne urządzenie '
                    '(Ustawienia → Członkowie jednostki), działa jak konto zwykłego członka, '
                    'a przy zapisie wyjazdu i przekazania mienia pyta „Kto '
                    'wpisuje?". W dokumencie widać wtedy osobę, a nie tylko '
                    'konto jednostki.',
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 32, bottom: 12),
                  child: TextButton.icon(
                    onPressed: () => showSharedAccountGuide(context),
                    icon: const Icon(Icons.help_outline, size: 18),
                    label: const Text('Samouczek: tablet krok po kroku'),
                  ),
                ),
              ),
              const _HowToItem(
                icon: Icons.bluetooth,
                title: 'Druk na drukarce Bluetooth',
                description:
                    'Dokument możesz wysłać wprost na przenośną drukarkę '
                    'termiczną — przycisk „Drukuj Bluetooth" jest na pasku pod '
                    'tytułem każdego dokumentu. Drukarkę wybiera się raz, '
                    'a nową można wyszukać i sparować wprost z aplikacji. '
                    'Przytrzymaj „Drukuj Bluetooth", żeby wydrukować na innej '
                    'drukarce, np. w drugim wozie — będzie odtąd domyślna.',
              ),
              const SizedBox(height: 16),

              // Uczciwe ostrzeżenie: obsługa druku Bluetooth powstała przez
              // odtworzenie zamkniętego protokołu jednego modelu drukarki,
              // więc nie ma podstaw zakładać, że zadziała z innymi.
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        color: Colors.orange[800], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Druk przez Bluetooth przetestowano wyłącznie '
                        'z drukarką NETUM XL-P801. Inne modele najpewniej '
                        'nie zadziałają — każdy producent stosuje własny '
                        'sposób komunikacji. Przed zakupem innej drukarki '
                        'najlepiej dopytaj autora aplikacji.\n\n'
                        'Niezależnie od tego zawsze działa zwykły przycisk '
                        '„Drukuj Wi-Fi" (drukarki widoczne w systemie Android) '
                        'oraz „Wyślij".',
                        style: TextStyle(
                            fontSize: 12, color: Colors.orange[900]),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),

              // --- Kontakt ---
              Text(
                'Kontakt',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _ContactButton(
                icon: Icons.bug_report,
                label: 'Zgłoś problem',
                subtitle: 'Wyślij email z opisem błędu — dołączy się wersja '
                    'aplikacji i ostatnie błędy z telefonu',
                onTap: () => _launchEmail(
                    context, 'Raporty OSP — Zgłoszenie problemu',
                    withErrorLog: true),
              ),
              const SizedBox(height: 8),
              _ContactButton(
                icon: Icons.lightbulb_outline,
                label: 'Zaproponuj usprawnienie',
                subtitle: 'Podziel się pomysłem na nową funkcję',
                onTap: () => _launchEmail(
                  context,
                  'Raporty OSP — Propozycja usprawnienia',
                ),
              ),
              const SizedBox(height: 8),
              _ContactButton(
                icon: Icons.gavel_outlined,
                label: 'Regulamin',
                subtitle: 'Zasady korzystania z aplikacji',
                onTap: () => _openPage(context, kTermsUrl),
              ),
              const SizedBox(height: 8),
              _ContactButton(
                icon: Icons.privacy_tip_outlined,
                label: 'Polityka prywatności',
                subtitle: 'Jakie dane są w aplikacji i gdzie',
                onTap: () => _openPage(context, kPrivacyPolicyUrl),
              ),
              const SizedBox(height: 8),
              _ContactButton(
                icon: Icons.coffee,
                label: 'Postaw mi kawę',
                subtitle: 'Aplikacja jest darmowa i bez reklam',
                onTap: () => _launchCoffee(context),
              ),
              const SizedBox(height: 32),

              // --- Autor ---
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      'Autor',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      kAuthorName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'github.com/mionsek/osp-app',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pozycja na liście dokumentów, które aplikacja wystawia.
class _DocumentItem extends StatelessWidget {
  final String title;
  final String description;

  const _DocumentItem({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.description, size: 18, color: OspTheme.primaryRed),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                      fontSize: 13, color: Colors.grey[700], height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HowToItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _HowToItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 28, color: OspTheme.primaryRed),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _ContactButton({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, size: 28, color: OspTheme.primaryRed),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}
