// Draws the showcase for one time (?t=seconds), one desktop (?shot=scheme) or the gallery (?gallery).
// Everything is computed from the time, so build.py can render frames in any order.
const P = window.PALETTES;
const TOTAL = 60;
const DEFAULT = 'catppuccin';
const q = new URLSearchParams(location.search);
const stage = document.getElementById('stage');
const SW = ['base00', 'base02', 'base08', 'base09', 'base0A', 'base0B', 'base0D', 'base0E'];
const CYCLE = ['catppuccin', 'gruvbox', 'rose-pine', 'nord', 'tokyo-night', 'everforest'];

const esc = s => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
const ease = x => x * x * (3 - 2 * x);
const fade = (t, a, b, d = 0.4) => clamp(Math.min(t - a, b - t) / d);
const pal = n => P.themes[n];
const sp = (color, text) => `<span style="color:${color}">${text}</span>`;
const grad = c => `radial-gradient(ellipse at 50% 45%, ${c.base01}, ${c.base00} 75%)`;
const lum = h =>
{
  const n = parseInt(h.slice(1), 16);
  return (0.299 * (n >> 16 & 255) + 0.587 * (n >> 8 & 255) + 0.114 * (n & 255)) / 255;
};

const cursor = c => `<span style="background:${c.base05}">&nbsp;</span>`;
const prompt = (c, cmd) =>
  sp(c.base0B, 'beplyn@anvil') + ' ' + sp(c.base0D, '~/dotfiles') + ' ' + sp(c.base0E, '❯') + ' ' + cmd;

// Typed terminal: items are {at, cmd, cps, out(c)} in seconds from the scene start.
function typedTerm(c, items, t)
{
  const rows = [];
  let last = null;
  for (const it of items)
  {
    if (t < it.at) break;
    const n = Math.floor((t - it.at) * (it.cps || 25));
    const done = n >= it.cmd.length;
    rows.push(prompt(c, esc(it.cmd.slice(0, n)) + (done ? '' : cursor(c))));
    if (done && t >= it.at + it.cmd.length / (it.cps || 25) + 0.3 && it.out)
    {
      rows.push(...it.out(c));
    }
    last = it;
  }
  if (last === null || t >= last.at + last.cmd.length / (last.cps || 25) + 0.3)
  {
    rows.push(prompt(c, cursor(c)));
  }
  return rows.join('\n');
}

const ls = (c, dirs, files) =>
  dirs.map(d => sp(c.base0D, esc(d))).join('  ') + (files.length ? '  ' + files.map(f => esc(f)).join('  ') : '');

// Typed code block: n characters shown across the lines, full lines highlighted.
function typedCode(lines, n, hlFn, cur)
{
  const out = [];
  for (const line of lines)
  {
    if (n <= 0) break;
    const shown = line.slice(0, n);
    out.push(shown.length === line.length ? hlFn(line) : esc(shown) + cur);
    n -= line.length + 1;
  }
  return out.join('\n');
}

function hl(c, line)
{
  if (line.trim().startsWith('#')) return sp(c.base03, esc(line));
  const body = esc(line).replace(/&quot;([^&]*)&quot;/g, (_, s) => sp(c.base0B, '&quot;' + s + '&quot;'));
  return body.replace(/^(\s*)([\w-]+)/, (_, ws, k) => ws + sp(c.base0D, k));
}

function caption(text, o)
{
  const c = pal(DEFAULT);
  return `<div class="cap" style="opacity:${o};background:${c.base01};color:${c.base05};border:2px solid ${c.base02}">${esc(text)}</div>`;
}

function deskTerm(c, name)
{
  const hash = (h, s) => sp(c.base0A, h) + ' ' + esc(s);
  return [
    prompt(c, 'git log --oneline -5'),
    hash('a08be67', 'garbage-collect: report freed space per step and in total'),
    hash('12cf572', 'shell: gc abbr runs garbage-collect'),
    hash('d9faca3', 'shell: garbage-collect script clears nix, journal, temp and stale caches'),
    hash('fd6fa20', 'k3s: immich upload limit to 400m for 333 MB videos'),
    hash('f82d599', 'k3s: raise immich upload limit to 300m'),
    '',
    prompt(c, 'rebuild ' + esc(name)),
    prompt(c, cursor(c)),
  ].join('\n');
}

function heatCells(c)
{
  let out = '';
  for (let i = 0; i < 98; i++)
  {
    const v = Math.abs(Math.sin(i * 12.9898 + 3.1) * 43758.5453) % 1;
    const lvl = Math.floor(v * 5);
    out += `<i style="background:${lvl === 0 ? c.base02 : c.base0B};opacity:${lvl === 0 ? 1 : 0.25 + lvl * 0.18}"></i>`;
  }
  return out;
}

// The desktop: bar, terminal, commit map, palette and a notification, all in one scheme.
function desk(name)
{
  const c = pal(name);
  const ws = [1, 2, 3, 4, 5].map(i =>
  {
    const on = i === 2;
    return `<span style="background:${on ? c.base0E : c.base02};color:${on ? c.base00 : c.base05}">${i}</span>`;
  }).join('');
  const swatches = Object.keys(c).filter(k => k.startsWith('base')).sort().map(k =>
  {
    return `<div style="background:${c[k]};color:${lum(c[k]) > 0.6 ? c.base00 : c.base05}">${k.slice(4)}</div>`;
  }).join('');
  return `<div class="layer" style="background:${grad(c)}">
  <div class="bar" style="background:${c.base01};color:${c.base05}">
    <div class="ws">${ws}</div>
    <div class="clock">14:20</div>
    <div class="sys"><span style="color:${c.base0B}">cpu 12%</span><span style="color:${c.base0C}">mem 9.1G</span><span style="color:${c.base0D}">net 42 Mb/s</span><span style="color:${c.base0A}">vol 40%</span></div>
  </div>
  <div class="win term" style="background:${c.base00};border-color:${c.base02}">
    <div class="tbar" style="background:${c.base01};color:${c.base04}"><span style="color:${c.base08}">●</span> <span style="color:${c.base0A}">●</span> <span style="color:${c.base0B}">●</span>&nbsp;&nbsp;wezterm · ~/dotfiles</div>
    <pre style="color:${c.base05}">${deskTerm(c, name)}</pre>
  </div>
  <div class="card heat" style="background:${c.base01};border-color:${c.base02};color:${c.base05}">
    <div class="ct">commit map</div>
    <div class="grid">${heatCells(c)}</div>
    <div class="row"><span style="color:${c.base0B}">●</span> <span style="color:${c.base04}">failed units</span>  none</div>
    <div class="row"><span style="color:${c.base0D}">●</span> <span style="color:${c.base04}">last rebuild</span>  ${esc(name)}</div>
  </div>
  <div class="card pal" style="background:${c.base01};border-color:${c.base02};color:${c.base05}">
    <div class="ct">palette</div>
    <div class="swatches">${swatches}</div>
  </div>
  <div class="toast" style="background:${c.base02};border-color:${c.base0E};color:${c.base05}"><span style="color:${c.base0E};font-weight:700">rebuild</span> ${esc(name)} switched</div>
</div>`;
}

function sceneTitle(t)
{
  const c = pal(DEFAULT);
  return `<div class="layer" style="background:${grad(c)}"><div class="center" style="opacity:${fade(t, 0, 4, 0.6)}">
  <div class="kicker" style="color:${c.base0E}">NixOS · Hyprland · Home Manager</div>
  <div class="big" style="color:${c.base05}">dotfiles</div>
  <div class="sub" style="color:${c.base04}">one flake for three machines and thirty colour schemes</div>
</div></div>`;
}

function sceneLayout(t)
{
  const c = pal(DEFAULT);
  const items =
  [
    { at: 0.4, cmd: 'ls', out: () => [ls(c, ['bootwall/', 'docs/', 'hosts/', 'lib/', 'modules/', 'scripts/', 'users/', 'vars/'], ['README.md', 'flake.nix', 'install.sh', 'LICENSE'])] },
    { at: 2.4, cmd: 'ls hosts', out: () => [ls(c, ['anvil', 'beacon', 'shulker'], [])] },
    { at: 4.4, cmd: 'ls modules/nixos', out: () => [ls(c, ['base', 'desktop', 'security', 'services'], [])] },
  ];
  return `<div class="layer" style="background:${grad(c)}"><pre class="code" style="color:${c.base05}">${typedTerm(c, items, t)}</pre>` +
    caption('hosts/ has one directory per machine; modules/ holds the NixOS and Home Manager config', fade(t, 0, 8)) + '</div>';
}

const THEME_SRC =
[
  '# lib/themes.nix',
  '  catppuccin-mauve =',
  '  {',
  '    scheme = "catppuccin-mocha";',
  '    folder = "violet";',
  '    primary = "cba6f7";',
  '    leds = { main = "3d324a"; keyboard = "8c72aa"; };',
  '  };',
];

function sceneThemes(t)
{
  const c = pal(DEFAULT);
  const cur = '<span style="background:' + c.base05 + '">&nbsp;</span>';
  const body = typedCode(THEME_SRC, Math.floor(t * 70), l => hl(c, l), cur);
  return `<div class="layer" style="background:${grad(c)}"><pre class="code" style="color:${c.base05}">${body}</pre>` +
    caption('one entry per scheme: Stylix, the wallpaper, the LEDs and Glance follow', fade(t, 0, 8)) + '</div>';
}

function sceneCycle(t)
{
  const slot = Math.min(CYCLE.length - 1, Math.floor(t / 2));
  const lt = t - slot * 2;
  const prev = CYCLE[(slot + CYCLE.length - 1) % CYCLE.length];
  const cur = CYCLE[slot];
  const o = slot === 0 ? 1 : ease(clamp(lt / 0.4));
  return desk(prev) + `<div class="layer" style="opacity:${o}">${desk(cur)}</div>` +
    caption('the same desktop in another scheme: rebuild ' + cur, fade(t, 0, 12, 0.4));
}

function sceneGallery(t, withCap = true)
{
  const c = pal(DEFAULT);
  const cards = P.order.map((n, i) =>
  {
    const k = pal(n);
    const o = clamp((t - i * 0.12) / 0.5);
    const swatch = SW.map(s => `<div style="background:${k[s]}"></div>`).join('');
    return `<div class="gcard" style="opacity:${o};background:${k.base00};border-color:${k.base02}"><div class="name" style="color:${k.base05}">${esc(n)}</div><div class="sw">${swatch}</div></div>`;
  }).join('');
  return `<div class="layer" style="background:${grad(c)}">
  <div class="head" style="color:${c.base05}">colour schemes</div>
  <div class="gallery">${cards}</div>` +
    (withCap ? caption('every entry in lib/themes.nix: a base16 scheme, an optional primary colour, LEDs', fade(t, 0, 8)) : '') +
    '</div>';
}

function sceneCommands(t)
{
  const c = pal('gruvbox');
  const note = txt => () => [sp(c.base03, txt)];
  const items =
  [
    { at: 0.4, cmd: 'rebuild', out: note('# current theme; asks for any missing vars or secrets, then switches') },
    { at: 2.8, cmd: 'rebuild rose-pine', out: note('# another theme from lib/themes.nix') },
    { at: 5.2, cmd: 'rebuild --host beacon', out: note('# build another host from this machine') },
    { at: 7.6, cmd: 'garbage-collect', out: note('# nix, journal, temp and stale caches; reports freed space') },
  ];
  return `<div class="layer" style="background:${grad(c)}"><pre class="code" style="color:${c.base05}">${typedTerm(c, items, t)}</pre>` +
    caption('rebuild applies a host and theme; garbage-collect frees space and says how much', fade(t, 0, 10)) + '</div>';
}

function sceneOutro(t)
{
  const c = pal(DEFAULT);
  const rows = [
    ['docs/install.md', 'a fresh machine, with install.sh'],
    ['docs/layout.md', 'the repo layout and how hosts are built'],
    ['docs/rebuild.md', 'rebuild by hand, and auto-rebuild on beacon'],
  ].map(([file, what], i) =>
    `<div style="opacity:${clamp((t - 0.8 - i * 0.8) / 0.5)};margin-top:22px"><span style="color:${c.base0D}">${file}</span>  <span style="color:${c.base04}">${what}</span></div>`
  ).join('');
  return `<div class="layer" style="background:${grad(c)}"><div class="center" style="opacity:${fade(t, 0, 10, 0.6)}">
  <div class="kicker" style="color:${c.base0E}">start here</div>
  <div style="font-size:40px;margin-top:20px;color:${c.base05}">dotfiles/docs</div>
  <div style="font-size:34px;text-align:left;margin-top:30px">${rows}</div>
</div></div>`;
}

function frame(t)
{
  if (t < 4) return sceneTitle(t);
  if (t < 12) return sceneLayout(t - 4);
  if (t < 20) return sceneThemes(t - 12);
  if (t < 32) return sceneCycle(t - 20);
  if (t < 40) return sceneGallery(t - 32);
  if (t < 50) return sceneCommands(t - 40);
  return sceneOutro(Math.min(t - 50, 10));
}

function progress(t)
{
  const c = pal(DEFAULT);
  return `<div class="prog" style="width:${clamp(t / TOTAL) * 1920}px;background:${c.base0E}"></div>`;
}

if (q.has('shot'))
{
  stage.innerHTML = desk(q.get('shot'));
}
else if (q.has('gallery'))
{
  stage.innerHTML = sceneGallery(8, false);
}
else
{
  const t = q.has('t') ? parseFloat(q.get('t')) : 0;
  stage.innerHTML = frame(t) + progress(t);
}
