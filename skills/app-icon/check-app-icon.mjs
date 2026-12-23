#!/usr/bin/env node
// App icon gate for skill app-icon / general/app-icon.md.
// Usage: node check-app-icon.mjs [repoDir]
// Exit 0 when every applicable surface has its icon, 1 when any surface is missing one.
// File-level only: window, taskbar and shortcut icons also need a screenshot (see the skill).
import { readdirSync, readFileSync, statSync, existsSync } from 'node:fs';
import { join, relative, basename, extname } from 'node:path';

const root = process.argv[2] ?? process.cwd();
const SKIP = new Set(['.git', 'node_modules', '.dub', 'dist', 'build', 'out', 'target', 'bin', 'obj', '.worktrees', '.next', '.output', 'coverage']);
const files = [];
(function walk(dir, depth) {
  if (depth > 7) return;
  for (const name of readdirSync(dir)) {
    if (SKIP.has(name)) continue;
    const p = join(dir, name);
    let st; try { st = statSync(p); } catch { continue; }
    if (st.isDirectory()) walk(p, depth + 1); else files.push(p);
  }
})(root, 0);
const rel = (p) => relative(root, p).replaceAll('\\', '/');
const find = (re) => files.filter((f) => re.test(rel(f)));
const text = (f) => { try { return readFileSync(f, 'utf8'); } catch { return ''; } };
const anyHas = (list, re) => list.filter((f) => re.test(text(f)));

const results = [];
const add = (level, msg) => results.push([level, msg]);

// What kind of product is this?
const dub = find(/(^|\/)dub\.(sdl|json)$/);
const dubExe = dub.some((f) => !/targetType\s*[ :=]*"?library"?/.test(text(f)) || /executable/.test(text(f)));
const native =
  (dub.length > 0 && dubExe) ||
  find(/(^|\/)Cargo\.toml$/).some((f) => /\[\[bin\]\]/.test(text(f)) || existsSync(join(f, '..', 'src', 'main.rs'))) ||
  find(/\.csproj$/).some((f) => /<OutputType>\s*(Win)?Exe/i.test(text(f))) ||
  find(/(^|\/)tauri\.conf\.json$/).length > 0 ||
  find(/(^|\/)electron-builder\.(ya?ml|json)$/).length > 0 ||
  find(/(^|\/)main\.go$/).length > 0 ||
  find(/CMakeLists\.txt$/).some((f) => /add_executable/.test(text(f)));
const pkgs = find(/(^|\/)package\.json$/);
const web = pkgs.length > 0 && (find(/(^|\/)(index\.html|app\/layout\.[jt]sx?|src\/routes\/|src\/app\.[jt]sx?|app\.config\.[jt]s|astro\.config\.[mc]?[jt]s)$/).length > 0 || find(/(^|\/)public\//).length > 0);

if (!native && !web) {
  console.log('SKIP no app artifact found (library, docs or scripts only); the icon rule applies to apps, CLIs that ship an exe, installers and web apps.');
  process.exit(0);
}

// A. Logo SVG family from skill logo-svg-marks
const svgs = find(/\.svg$/).map(rel);
const glyph = svgs.filter((f) => /-glyph\.svg$/.test(f) || /(^|\/)logo[^/]*\.svg$/.test(f));
const mark = svgs.filter((f) => /-mark\.svg$/.test(f) || /logo-mark[^/]*\.svg$/.test(f));
if (glyph.length && mark.length) add('PASS', 'logo SVGs: ' + [...glyph.slice(0, 1), ...mark.slice(0, 1)].join(', '));
else add('FAIL', 'logo SVG family missing (need a *-glyph.svg and a *-mark.svg, usually in assets/icons/); run skill logo-svg-marks');

// B. ICO with the standard sizes
const icos = find(/\.ico$/);
const need = [16, 32, 48, 256];
function icoSizes(f) {
  try {
    const b = readFileSync(f);
    if (b.length < 6 || b.readUInt16LE(2) !== 1) return null;
    const n = b.readUInt16LE(4); const sizes = [];
    for (let i = 0; i < n; i++) sizes.push(b[6 + i * 16] || 256);
    return sizes;
  } catch { return null; }
}
const appIco = icos.map((f) => [f, icoSizes(f)]).filter(([, s]) => s);
const goodIco = appIco.find(([f, s]) => need.every((n) => s.includes(n)) && !/favicon/i.test(basename(f)));
const anyGoodIco = goodIco ?? appIco.find(([, s]) => need.every((n) => s.includes(n)));
if (native) {
  if (goodIco) add('PASS', 'app .ico with sizes ' + goodIco[1].join('/') + ': ' + rel(goodIco[0]));
  else add('FAIL', 'no app .ico containing 16, 32, 48 and 256 px frames (found: ' + (appIco.map(([f, s]) => rel(f) + ' [' + s.join('/') + ']').join('; ') || 'none') + ')');
}

// C. Exe resource wiring (Windows) from the .ico
if (native) {
  const rc = anyHas(find(/\.rc$/), /\bICON\b[^\n]*\.ico/i);
  const cfg = [
    ...anyHas(find(/(^|\/)tauri\.conf\.json$/), /"icon"\s*:/),
    ...anyHas(find(/(^|\/)electron-builder\.(ya?ml|json)$/), /\bicon\b/),
    ...anyHas(find(/\.csproj$/), /<ApplicationIcon>/),
    ...anyHas(find(/(^|\/)build\.rs$/), /set_icon|embed_resource|winres|winresource/),
    ...anyHas(find(/(^|\/)dub\.(sdl|json)$/), /\.res\b|\.rc\b/),
    ...anyHas(find(/(^|\/)CMakeLists\.txt$/), /\.rc\b/),
  ];
  const resFiles = find(/\.res$/);
  if (rc.length && (cfg.length || resFiles.length)) add('PASS', 'exe icon resource: ' + rel(rc[0]) + ' linked via ' + (cfg[0] ? rel(cfg[0]) : rel(resFiles[0])));
  else if (cfg.length) add('PASS', 'exe icon wired by build config: ' + rel(cfg[0]));
  else add('FAIL', 'no exe icon resource (.rc with ICON + compiled .res linked by the build, or tauri/electron/csproj/build.rs icon config)');

  const winSrc = anyHas(find(/\.(d|rs|cs|go|c|cc|cpp|h|ts|js|py)$/), /WM_SETICON|glfwSetWindowIcon|SetWindowIcon|set_window_icon|setWindowIcon|\.icon\s*\(|hIcon\s*=|GLFW_ICON|BrowserWindow/);
  add(winSrc.length ? 'PASS' : 'WARN', winSrc.length ? 'window icon code found: ' + rel(winSrc[0]) : 'no window-icon code found (fine for a console-only CLI; a GUI must set the title-bar and taskbar icon)');
}

// D. Installers and shortcuts
if (native) {
  const checks = [
    [/\.wxs$/, /<Icon\b|ARPPRODUCTICON/, 'WiX needs <Icon> and ARPPRODUCTICON'],
    [/\.iss$/, /SetupIconFile|UninstallDisplayIcon/, 'Inno Setup needs SetupIconFile and UninstallDisplayIcon'],
    [/\.(nsi|nsh)$/, /MUI_ICON|^\s*Icon\s/mi, 'NSIS needs MUI_ICON or Icon'],
    [/(^|\/)(Package\.appxmanifest|AppxManifest\.xml)$/, /Square44x44Logo/, 'MSIX manifest needs Square44x44Logo and Square150x150Logo'],
  ];
  let any = false;
  for (const [pat, ok, why] of checks) {
    for (const f of find(pat)) { any = true; add(ok.test(text(f)) ? 'PASS' : 'FAIL', 'installer ' + rel(f) + (ok.test(text(f)) ? ' sets its icon' : ': ' + why)); }
  }
  if (!any) add('SKIP', 'no installer sources in the repo yet (add the icon to the installer when it is created)');
  for (const f of find(/\.desktop$/)) add(/^Icon=/m.test(text(f)) ? 'PASS' : 'FAIL', rel(f) + (/^Icon=/m.test(text(f)) ? ' has Icon=' : ' is missing Icon='));
  for (const f of find(/(^|\/)Info\.plist$/)) add(/CFBundleIconFile|CFBundleIconName/.test(text(f)) ? 'PASS' : 'FAIL', rel(f) + (/CFBundleIconFile|CFBundleIconName/.test(text(f)) ? ' sets the bundle icon' : ' is missing CFBundleIconFile'));
}

// E. Web favicon and manifest icons
if (web) {
  const fav = find(/(^|\/)(favicon\.(ico|svg|png)|icon\.(svg|png|ico))$/);
  add(fav.length ? 'PASS' : 'FAIL', fav.length ? 'favicon: ' + rel(fav[0]) : 'web app has no favicon (favicon.ico plus an SVG icon, apple-touch-icon and manifest icons)');
  for (const f of find(/(^|\/)(manifest\.webmanifest|site\.webmanifest|manifest\.json)$/)) {
    add(/"icons"\s*:\s*\[\s*\{/.test(text(f)) ? 'PASS' : 'FAIL', rel(f) + (/"icons"\s*:\s*\[\s*\{/.test(text(f)) ? ' lists icons' : ' has no icons array'));
  }
}

for (const [level, msg] of results) console.log(level.padEnd(4) + ' ' + msg);
const failed = results.filter(([l]) => l === 'FAIL').length;
console.log(failed ? '\nFAIL: ' + failed + ' app icon surface(s) missing. The shipping checklist stays unchecked until this passes.' : '\nOK: app icon surfaces present (take the taskbar and Start-menu screenshots too).');
process.exit(failed ? 1 : 0);
