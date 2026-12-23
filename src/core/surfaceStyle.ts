// Estilo de uma superfície (pílula ou ilha) a partir das opções de aparência
// (specs/19-aparencia.md "Superfície"). O QML só pinta o resultado. A borda
// automática, a cor "Nenhuma" e o fundo atrás dos textos seguem o omadock (MIT,
// thepathless, `Dock.qml` `rimAlpha`/`iconBackdropColor` @ 16492e5); o resto
// reproduz o design quando as opções estão no padrão.

import type { Appearance } from './appearance.js';
import { contrastRatio, fromHsl, hslOf, isLight, mix, parseHex, toHex, type Rgb } from './color.js';

/** Uma cor de texto sobre a superfície e o contraste mínimo que ela precisa. */
export interface Ink {
  color: string;
  min: number;
}

export interface SurfaceInput {
  look: Appearance;
  /** Fundo do tema da Island para esta superfície (`lane` ou `island`). */
  base: string;
  gradientColors: string[];
  inks: Ink[];
  /** `decoration:blur:enabled` do Hyprland (spec 14, S9). */
  blurAvailable: boolean;
}

export interface SurfaceGradient {
  /** Cor e opacidade sob as cores do gradiente: o shader pinta o fundo. */
  base: string;
  colors: string[];
  strength: number;
}

/** Uniforms do `liquidglass.frag`: a luz nas bordas do vidro. */
export interface SurfaceGlass {
  strength: number;
  refraction: number;
  /** Vidro claro (fundo claro) ou escuro. */
  light: boolean;
}

export interface SurfaceStyle {
  visible: boolean;
  /** `#AARRGGBB`; transparente quando o shader do gradiente pinta o fundo. */
  fill: string;
  /** O `fill` da ilha aberta e do banner: no vidro, mais denso por causa do texto. */
  fillExpanded: string;
  /** Brilho e halo do design. */
  finish: boolean;
  gradient: SurfaceGradient | null;
  glass: SurfaceGlass | null;
  /** 0 = sem borda. */
  borderWidth: number;
  borderColor: string;
  shadow: number;
  shadowExpanded: number;
  blur: boolean;
  /** Grão de filme sobre o fundo, 0 a 1 (`grain.frag`). */
  grain: number;
}

// `bg` 82% das pílulas no design, pensado para ficar sobre o blur.
const TRANSLUCENT_THEME = 0.82;
const NONE_ALPHA = 0.25;
// O anel do design (`rgba(255,255,255,.05)`) e o do omadock para fundo fraco.
const DESIGN_RIM = 0.05;
const STRONG_RIM = 0.48;
const WEAK_FILL = 0.25;
// Vidro com os valores do Liquid Glass do omadock: a película da dock,
// `opacity × (0.12 + 0.52 × glassTint)`, e a dos popups dela, `0.54 + 0.26 ×
// glassTint` (`DockStyleLogic.surfaceBody` e `popupSurface`), com opacidade
// 0.77 e tinta 0.34. A ilha aberta tem texto corrido: usa a dos popups.
// A da dock daria 0.23, mas a barra tem texto pequeno: sobre um wallpaper claro
// ele ficava abaixo do contraste mínimo.
const GLASS_TINT = 0.45;
const GLASS_TINT_EXPANDED = 0.63;
/** Vidro escuro com a força da dock; o seletor (`GlassSelector`) usa sempre este. */
export const LIQUID_GLASS: SurfaceGlass = { strength: 0.9, refraction: 0.72, light: false };
// Preto puro apaga o vidro: o omadock troca por este azul-escuro.
const GLASS_NEAR_BLACK = 0.04;
const GLASS_DARK_BASE = '#141822';
// `--isl-drop` (0.6) sobre o `SOFT_OUT` (0.5) do design.
const EXPANDED_SHADOW = 1.2;
// O omadock estima a cor atrás dos ícones com 75% da força do gradiente.
const BACKDROP_SHARE = 0.75;

function round2(value: number): number {
  return Math.round(value * 100) / 100;
}

function withAlphaOf(color: Rgb, a: number): Rgb {
  return { r: color.r, g: color.g, b: color.b, a };
}

function blurOn(input: SurfaceInput): boolean {
  const wanted = input.look.blur || input.look.fill === 'glass';
  return wanted && input.blurAvailable && input.look.background;
}

function fillOpacity(look: Appearance, blur: boolean, expanded: boolean): number {
  if (!look.opacityFromTheme) return look.opacity;
  if (blur && look.fill === 'glass') return expanded ? GLASS_TINT_EXPANDED : GLASS_TINT;
  return blur ? TRANSLUCENT_THEME : 1;
}

/** Cor do fundo com a opacidade; "Nenhuma" é preto 25% fixo. */
function fillColor(look: Appearance, base: string, opacity: number): Rgb {
  if (look.color === 'none') return { r: 0, g: 0, b: 0, a: NONE_ALPHA };
  const rgb = parseHex(look.color === 'theme' ? base : look.color);
  const nearBlack = Math.max(rgb.r, rgb.g, rgb.b) < GLASS_NEAR_BLACK;
  const body = look.fill === 'glass' && nearBlack ? parseHex(GLASS_DARK_BASE) : rgb;
  return withAlphaOf(body, look.background ? opacity : 0);
}

function glassOf(look: Appearance, fill: Rgb): SurfaceGlass | null {
  if (look.fill !== 'glass' || !look.background) return null;
  return {
    strength: LIQUID_GLASS.strength,
    refraction: LIQUID_GLASS.refraction,
    light: isLight(fill),
  };
}

function rimAlpha(look: Appearance, opacity: number): number {
  if (!look.borderOpacityAuto) return look.borderOpacity;
  const faint = !look.background || look.color === 'none' || opacity < WEAK_FILL;
  return faint ? STRONG_RIM : DESIGN_RIM;
}

function averageColor(colors: readonly string[]): Rgb {
  const parsed = colors.map((color) => parseHex(color));
  const sum = (channel: 'r' | 'g' | 'b') => parsed.reduce((total, c) => total + c[channel], 0);
  return {
    r: sum('r') / parsed.length,
    g: sum('g') / parsed.length,
    b: sum('b') / parsed.length,
    a: 1,
  };
}

/**
 * A maior força, até a pedida, em que cada tinta ainda tem o contraste mínimo
 * sobre o fundo médio (o tema misturado à média das cores, como o omadock
 * estima). Passo de 0.01.
 */
export function cappedStrength(
  strength: number,
  colors: readonly string[],
  base: string,
  inks: Ink[],
): number {
  const backdropBase = withAlphaOf(parseHex(base), 1);
  const average = averageColor(colors);
  const readable = (t: number) => {
    const backdrop = mix(backdropBase, average, Math.min(1, t * BACKDROP_SHARE));
    return inks.every((ink) => contrastRatio(parseHex(ink.color), backdrop) >= ink.min);
  };
  let t = strength;
  while (t > 0 && !readable(t)) t = round2(t - 0.01);
  return Math.max(0, t);
}

/**
 * Cor de uma paleta em faixas: cada uma cobre um trecho inteiro da superfície,
 * então vale por si, e não a média. A luminosidade desce, com o matiz e a
 * saturação intactos, até cada tinta ter o contraste mínimo sobre ela, com a
 * mesma folga (`BACKDROP_SHARE`) das paletas de 3 cores.
 */
export function readableStop(color: string, strength: number, base: string, inks: Ink[]): string {
  const backdropBase = withAlphaOf(parseHex(base), 1);
  const hsl = hslOf(parseHex(color));
  let light = 1;
  const stop = () => fromHsl({ ...hsl, l: hsl.l * light });
  const readable = () => {
    const backdrop = mix(backdropBase, stop(), strength * BACKDROP_SHARE);
    return inks.every((ink) => contrastRatio(parseHex(ink.color), backdrop) >= ink.min);
  };
  while (light > 0 && !readable()) light = round2(light - 0.01);
  return toHex(stop());
}

function gradientOf(input: SurfaceInput, fill: Rgb): SurfaceGradient | null {
  const look = input.look;
  if (look.fill !== 'gradient' || !look.background) return null;
  const { base, inks, gradientColors } = input;
  const strength = look.gradientStrength;
  if (gradientColors.length > 3) {
    const colors = gradientColors.map((color) => readableStop(color, strength, base, inks));
    return { base: toHex(fill), colors, strength };
  }
  return {
    base: toHex(fill),
    colors: gradientColors,
    strength: cappedStrength(strength, gradientColors, base, inks),
  };
}

function shadowOf(look: Appearance): number {
  return look.shadow && look.background ? look.shadowStrength : 0;
}

export function surfaceStyle(input: SurfaceInput): SurfaceStyle {
  const look = input.look;
  const blur = blurOn(input);
  const opacity = fillOpacity(look, blur, false);
  const fill = fillColor(look, input.base, opacity);
  const fillExpanded = fillColor(look, input.base, fillOpacity(look, blur, true));
  const gradient = gradientOf(input, fill);
  const glass = glassOf(look, fill);
  const shadow = shadowOf(look);
  return {
    visible: look.background,
    fill: toHex(gradient ? withAlphaOf(fill, 0) : fill),
    fillExpanded: toHex(gradient ? withAlphaOf(fill, 0) : fillExpanded),
    // No vidro, o brilho da borda faz o papel do acabamento e do anel.
    finish: look.background && look.color !== 'none' && !glass,
    gradient,
    glass,
    borderWidth: look.border && !glass ? look.borderWidth : 0,
    borderColor: toHex({ r: 1, g: 1, b: 1, a: rimAlpha(look, opacity) }),
    shadow,
    shadowExpanded: round2(Math.min(1, shadow * EXPANDED_SHADOW)),
    blur,
    grain: look.background ? look.grain : 0,
  };
}
