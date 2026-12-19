// Dane wydania z repozytorium: numer z pubspec.yaml, notatki z sklep-play.md.

export function parseVersion(pubspec) {
  const m = /^version: (\S+)\+(\d+)/m.exec(pubspec);
  if (!m) throw new Error('Brak numeru wersji w pubspec.yaml');
  return { name: m[1], code: Number(m[2]) };
}

export function releaseNotes(store, name) {
  const heading = new RegExp(
    `^### Wersja ${name.replaceAll('.', '\\.')}(?![\\d.])`, 'm').exec(store);
  if (!heading) throw new Error(`Brak sekcji „Wersja ${name}” w sklep-play.md`);
  const rest = store.slice(heading.index + 4);
  const end = rest.search(/^#{2,3} /m);
  const section = end < 0 ? rest : rest.slice(0, end);
  const m = /<pl-PL>\r?\n([\s\S]*?)\r?\n<\/pl-PL>/.exec(section);
  if (!m) throw new Error(`Brak informacji o wersji ${name} (<pl-PL>)`);
  const text = m[1].replaceAll('\r\n', '\n').trim();
  if (!text || text.length > 500) {
    throw new Error(`Informacje o wersji: ${text.length} znaków (1–500)`);
  }
  return text;
}
