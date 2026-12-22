// Wydania w Sklepie Play przez Google Play Developer API (chore/110).
//
//   node tool/play/play.mjs status
//   node tool/play/play.mjs internal <paczka.aab>   test wewnętrzny
//   node tool/play/play.mjs production --wydaj      ta sama paczka na produkcję
//     --zrzuty   przy okazji podmienia zrzuty ekranu na store/zrzuty*
//
// Klucz konta usługi: ~/.keys/play-wydania.json (poza repozytorium, nigdy
// nie wypisywać) albo ścieżka w PLAY_KEY. Biblioteka logowania jest
// z firebase/test (`npm install` tam, jeśli jej brak).
import { createHash } from 'node:crypto';
import { readdirSync, readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { homedir } from 'node:os';
import { join } from 'node:path';
import { parseVersion, releaseNotes } from './notes.mjs';

const root = new URL('../../', import.meta.url);
const { GoogleAuth } = createRequire(new URL('firebase/test/package.json', root))(
  'google-auth-library');
const host = 'https://androidpublisher.googleapis.com';
const app = '/androidpublisher/v3/applications/pl.osp.osp_app';

const client = await new GoogleAuth({
  keyFile: process.env.PLAY_KEY ?? join(homedir(), '.keys', 'play-wydania.json'),
  scopes: ['https://www.googleapis.com/auth/androidpublisher'],
}).getClient();

async function call(method, path, { data, headers, upload = false } = {}) {
  try {
    const r = await client.request({
      method, url: host + (upload ? '/upload' : '') + app + path, data, headers,
      timeout: 540000, retry: false,
    });
    return r.data;
  } catch (e) {
    throw new Error(`${method} ${path.split('?')[0]}: ${e.response?.status ?? ''} `
      + (e.response?.data?.error?.message ?? e.message));
  }
}

// Zmiany idą w „edycji”; niezatwierdzona jest usuwana i nic nie zmienia.
async function withEdit(body, { commit = false } = {}) {
  const { id } = await call('POST', '/edits');
  const edit = `/edits/${id}`;
  let done = false;
  try {
    const result = await body(edit);
    if (commit) {
      await call('POST', `${edit}:validate`);
      // Trwająca recenzja zostaje — domyślnie Play by ją anulował.
      await call('POST', `${edit}:commit?changesInReviewBehavior=ERROR_IF_IN_REVIEW`);
      done = true;
    }
    return result;
  } finally {
    if (!done) await call('DELETE', edit).catch(() => {});
  }
}

const tracks = async (edit) => (await call('GET', `${edit}/tracks`)).tracks ?? [];

function print(list) {
  for (const t of list) {
    for (const r of t.releases ?? []) {
      console.log(`${t.track}: ${r.name ?? '-'} [${(r.versionCodes ?? []).join(', ')}] ${r.status}`
        + (r.releaseNotes ? ` (notatki: ${r.releaseNotes.map((n) => n.language).join(', ')})` : ''));
    }
    if (!t.releases?.length) console.log(`${t.track}: pusto`);
  }
}

function release() {
  const version = parseVersion(readFileSync(new URL('pubspec.yaml', root), 'utf8'));
  const text = releaseNotes(
    readFileSync(new URL('store/sklep-play.md', root), 'utf8'), version.name);
  return {
    version,
    body: {
      name: `${version.name} (${version.code})`,
      versionCodes: [String(version.code)],
      status: 'completed',
      releaseNotes: [{ language: 'pl-PL', text }],
    },
  };
}

const put = (edit, track, body) =>
  call('PUT', `${edit}/tracks/${track}`, { data: { track, releases: [body] } });
const has = (list, track, code) => list.find((t) => t.track === track)
  ?.releases?.some((r) => r.versionCodes?.includes(String(code)));

// Zrzuty idą w tej samej edycji co wersja — osobna trafiłaby na trwającą
// recenzję.
async function replaceScreenshots(edit) {
  for (const [type, dir] of [
    ['phoneScreenshots', 'zrzuty'],
    ['sevenInchScreenshots', 'zrzuty-tablet-7'],
    ['tenInchScreenshots', 'zrzuty-tablet-10'],
  ]) {
    const folder = new URL(`store/${dir}/`, root);
    const files = readdirSync(folder).filter((f) => f.endsWith('.png')).sort();
    if (files.length < 2 || files.length > 8) throw new Error(`${dir}: ${files.length} zrzutów`);
    const path = `${edit}/listings/pl-PL/${type}`;
    await call('DELETE', path);
    for (const f of files) {
      await call('POST', `${path}?uploadType=media`, {
        upload: true, data: readFileSync(new URL(f, folder)),
        headers: { 'Content-Type': 'image/png' },
      });
    }
    const { images = [] } = await call('GET', path);
    if (images.length !== files.length) throw new Error(`${dir}: w Play ${images.length}`);
    console.log(`${type}: ${images.length}`);
  }
}

const [command, arg, option] = process.argv.slice(2);
if (command === 'status') {
  print(await withEdit(tracks));
  // Edycja nie mówi, czy wersja jest jeszcze w recenzji.
  const { releases = [] } = await call('GET', '/tracks/production/releases');
  for (const r of releases) {
    console.log(`produkcja, stan: ${r.releaseName} `
      + r.releaseLifecycleState.replace('RELEASE_LIFECYCLE_STATE_', ''));
  }
} else if (command === 'internal' && arg) {
  const { version, body } = release();
  const file = readFileSync(arg);
  const sha = createHash('sha256').update(file).digest('hex');
  await withEdit(async (edit) => {
    const uploaded = await call('POST', `${edit}/bundles?uploadType=media`, {
      upload: true, data: file, headers: { 'Content-Type': 'application/octet-stream' },
    });
    if (uploaded.versionCode !== version.code || uploaded.sha256 !== sha) {
      throw new Error(`Play odczytał wersję ${uploaded.versionCode}, `
        + `a w pubspec.yaml jest ${version.code} (albo plik się nie zgadza)`);
    }
    await put(edit, 'internal', body);
  }, { commit: true });
  print(await withEdit(tracks));
} else if (command === 'production' && arg === '--wydaj'
    && [undefined, '--zrzuty'].includes(option)) {
  const { version, body } = release();
  await withEdit(async (edit) => {
    if (!has(await tracks(edit), 'internal', version.code)) {
      throw new Error(`Wersji ${version.code} nie ma w teście wewnętrznym`);
    }
    if (option) await replaceScreenshots(edit);
    await put(edit, 'production', body);
  }, { commit: true });
  print(await withEdit(tracks));
} else {
  console.error('Użycie: status | internal <paczka.aab> | production --wydaj [--zrzuty]');
  process.exitCode = 2;
}
