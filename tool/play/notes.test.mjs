import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { parseVersion, releaseNotes } from './notes.mjs';

const doc = (v, text) => `### Wersja ${v} (x)\r\n\r\n\`\`\`\r\n<pl-PL>\r\n${text}\r\n</pl-PL>\r\n\`\`\`\r\n`;

test('numer wersji z pubspec', () => {
  assert.deepEqual(parseVersion('name: a\r\nversion: 1.10.1+46\r\n'),
    { name: '1.10.1', code: 46 });
  assert.throws(() => parseVersion('name: a'));
});

test('notatki tylko z sekcji tej wersji', () => {
  const store = doc('1.10', 'stara') + doc('1.10.1', 'a\r\nb') + '## 4. Test\r\n';
  assert.equal(releaseNotes(store, '1.10.1'), 'a\nb');
  assert.equal(releaseNotes(store, '1.10'), 'stara');
  assert.throws(() => releaseNotes(store, '1.10.2'));
  assert.throws(() => releaseNotes('### Wersja 1.2\n' + doc('1.3', 'x'), '1.2'));
});

test('limit 500 znaków', () => {
  assert.throws(() => releaseNotes(doc('1.0', 'x'.repeat(501)), '1.0'));
  assert.equal(releaseNotes(doc('1.0', 'x'.repeat(500)), '1.0').length, 500);
});

test('bieżąca wersja ma notatki do Sklepu', () => {
  const root = new URL('../../', import.meta.url);
  const { name } = parseVersion(readFileSync(new URL('pubspec.yaml', root), 'utf8'));
  assert.ok(releaseNotes(readFileSync(new URL('store/sklep-play.md', root), 'utf8'), name));
});
