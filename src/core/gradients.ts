// Paletas do fundo em gradiente (specs/19-aparencia.md "Gradiente"). Aurora,
// Floresta e a regra da paleta Tema vêm do omadock (MIT, thepathless,
// `Dock.qml` `gradientPresets` e `DockStyleLogic.themeGradientColors` @
// 16492e5). As de 5 cores são da Island, no clima dos wallpapers abstratos do
// Rik Oostenbroek. A paleta Tema sai do `colors.toml` do tema do Omarchy; sem
// ele, dos tons do realce da Island.

import { hslOf, parseHex } from './color.js';
import { msg } from './i18n.js';

export interface GradientPreset {
  id: string;
  /** Em inglês: a UI traduz na hora de mostrar. */
  name: string;
  /** 3 cores brilham nos cantos; 5 viram faixas em arco, na ordem (`gradient.frag`). */
  colors: string[];
}

export const GRADIENT_PRESETS: readonly GradientPreset[] = [
  { id: 'aurora', name: msg('Aurora'), colors: ['#5dffb0', '#7fc4ff', '#c99cff'] },
  { id: 'forest', name: msg('Forest'), colors: ['#2e8b57', '#a3c95a', '#1f6f5c'] },
  {
    id: 'coral',
    name: msg('Coral'),
    colors: ['#3ebbef', '#f05a09', '#f92e0d', '#fa3694', '#777af4'],
  },
  {
    id: 'flare',
    name: msg('Flare'),
    colors: ['#f4680f', '#fc6684', '#fb64ce', '#bb64ed', '#0e49cb'],
  },
  {
    id: 'neon',
    name: msg('Neon'),
    colors: ['#351bc0', '#b13bea', '#e82cce', '#f55a53', '#ec9a4e'],
  },
  {
    id: 'horizon',
    name: msg('Horizon'),
    colors: ['#ea3706', '#f36f09', '#f29318', '#6ba2e6', '#0b7be8'],
  },
  {
    id: 'prism',
    name: msg('Prism'),
    colors: ['#0446c7', '#0392f0', '#71cfc3', '#c6c72a', '#f8a228'],
  },
  {
    id: 'lagoon',
    name: msg('Lagoon'),
    colors: ['#031678', '#0672d5', '#6ab4e7', '#74cab2', '#8fa303'],
  },
  {
    id: 'orchid',
    name: msg('Orchid'),
    colors: ['#1d24c5', '#595df3', '#a191f4', '#e2ace1', '#f89c50'],
  },
  {
    id: 'halo',
    name: msg('Halo'),
    colors: ['#4958e5', '#ac84ef', '#eba884', '#9ec48d', '#80b6f2'],
  },
  {
    id: 'dune',
    name: msg('Dune'),
    colors: ['#5289d0', '#d0a3b7', '#d9925e', '#d97408', '#7d61cc'],
  },
];

/** `theme` primeiro: a paleta tirada do tema do Omarchy. */
export const GRADIENT_IDS: readonly string[] = [
  'theme',
  ...GRADIENT_PRESETS.map((preset) => preset.id),
];

/** O `colors.toml` tem uns 600 bytes; o omadock lê até 256 KiB. */
export const MAX_THEME_COLORS_CHARS = 262144;

// A ordem em que o omadock procura cores para juntar ao acento.
const NAMED_ORDER = ['magenta', 'blue', 'cyan', 'red', 'green', 'orange', 'yellow'];
// Matizes a menos de ~25° de distância viram uma cor só no gradiente.
const MIN_HUE_GAP = 0.07;

/** `nome = "#rrggbb"` por linha; arquivo grande demais é ignorado. */
export function parseThemeColors(text: string): Record<string, string> {
  const named: Record<string, string> = {};
  if (text.length > MAX_THEME_COLORS_CHARS) return named;
  const line = /^\s*([a-z_]+)\s*=\s*"(#[0-9a-fA-F]{6})"/gm;
  let match: RegExpExecArray | null;
  while ((match = line.exec(text)) !== null) named[match[1]!] = match[2]!.toLowerCase();
  return named;
}

function hueGap(a: string, b: string): number {
  const ha = hslOf(parseHex(a)).h;
  const hb = hslOf(parseHex(b)).h;
  if (ha < 0 || hb < 0) return 1;
  const distance = Math.abs(ha - hb);
  return Math.min(distance, 1 - distance);
}

function farFromAll(color: string, picked: string[]): boolean {
  return picked.every((other) => hueGap(color, other) >= MIN_HUE_GAP);
}

/**
 * Acento do tema + até duas cores nomeadas com matiz longe dele e entre si,
 * completando com o acento. Sem acento no tema, `fallback` (tons do realce).
 */
export function themeGradientColors(
  named: Record<string, string>,
  fallback: [string, string, string],
): [string, string, string] {
  const accent = named.accent;
  if (!accent) return fallback;
  const picked = [accent];
  for (const name of NAMED_ORDER) {
    const color = named[name];
    if (picked.length < 3 && color && farFromAll(color, picked)) picked.push(color);
  }
  while (picked.length < 3) picked.push(accent);
  return [picked[0]!, picked[1]!, picked[2]!];
}

/** Id desconhecido (arquivo editado à mão) usa a paleta Tema. */
export function gradientColors(
  id: string,
  named: Record<string, string>,
  fallback: [string, string, string],
): string[] {
  const preset = GRADIENT_PRESETS.find((candidate) => candidate.id === id);
  return preset ? preset.colors : themeGradientColors(named, fallback);
}
