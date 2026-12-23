import { describe, expect, it } from 'vitest';
import { DEFAULT_APPEARANCE, type Appearance } from './appearance.js';
import { contrastRatio, hslOf, mix, parseHex } from './color.js';
import { cappedStrength, readableStop, surfaceStyle, type SurfaceInput } from './surfaceStyle.js';

const AURORA: [string, string, string] = ['#5dffb0', '#7fc4ff', '#c99cff'];
const CORAL = ['#3ebbef', '#f05a09', '#f92e0d', '#fa3694', '#777af4'];
const TEXT_INK = { color: '#e9e9ed', min: 4.5 };
// `neutral-500` do Nocturne.
const LABEL_INK = { color: '#9397ab', min: 3 };

function input(look: Partial<Appearance>, extra: Partial<SurfaceInput> = {}): SurfaceInput {
  return {
    look: { ...DEFAULT_APPEARANCE, ...look },
    base: '#161826',
    gradientColors: AURORA,
    inks: [TEXT_INK],
    blurAvailable: true,
    ...extra,
  };
}

describe('surfaceStyle', () => {
  it('o padrão é o visual do design', () => {
    expect(surfaceStyle(input({}))).toEqual({
      visible: true,
      fill: '#161826',
      fillExpanded: '#161826',
      finish: true,
      glass: null,
      gradient: null,
      borderWidth: 1,
      borderColor: '#0dffffff',
      shadow: 0.5,
      shadowExpanded: 0.6,
      blur: false,
      grain: 0,
    });
  });

  it('cor sólida escolhida, com a opacidade da opção', () => {
    const style = surfaceStyle(input({ color: '#1e1e2e', opacityFromTheme: false, opacity: 0.5 }));
    expect(style.fill).toBe('#801e1e2e');
  });

  it('opacidade do tema: opaca sem blur, 82% (a do design) com blur', () => {
    expect(surfaceStyle(input({})).fill).toBe('#161826');
    expect(surfaceStyle(input({ blur: true })).fill).toBe('#d1161826');
  });

  it('blur só com a opção ligada, o blur do sistema ligado e fundo', () => {
    expect(surfaceStyle(input({ blur: true })).blur).toBe(true);
    expect(surfaceStyle(input({ blur: true }, { blurAvailable: false })).blur).toBe(false);
    expect(surfaceStyle(input({ blur: true }, { blurAvailable: false })).fill).toBe('#161826');
    expect(surfaceStyle(input({ blur: true, background: false })).blur).toBe(false);
  });

  it('cor Nenhuma: preto 25% fixo, sem acabamento, anel mais forte', () => {
    const style = surfaceStyle(input({ color: 'none', opacityFromTheme: false, opacity: 1 }));
    expect(style.fill).toBe('#40000000');
    expect(style.finish).toBe(false);
    expect(style.borderColor).toBe('#7affffff');
  });

  it('fundo desligado: sem fundo, acabamento nem sombra; o anel fica se ligado', () => {
    const style = surfaceStyle(input({ background: false }));
    expect(style.visible).toBe(false);
    expect(style.fill).toBe('#00161826');
    expect(style.finish).toBe(false);
    expect(style.shadow).toBe(0);
    expect(style.borderWidth).toBe(1);
  });

  it('anel automático fica forte quando o fundo quase some', () => {
    const style = surfaceStyle(input({ opacityFromTheme: false, opacity: 0.1 }));
    expect(style.borderColor).toBe('#7affffff');
  });

  it('borda manual e desligada', () => {
    expect(
      surfaceStyle(input({ borderWidth: 2.5, borderOpacityAuto: false, borderOpacity: 0.4 })),
    ).toMatchObject({ borderWidth: 2.5, borderColor: '#66ffffff' });
    expect(surfaceStyle(input({ border: false })).borderWidth).toBe(0);
  });

  it('sombra: força da opção, 1.2× na ilha aberta, desligada = 0', () => {
    expect(surfaceStyle(input({ shadowStrength: 0.8 }))).toMatchObject({
      shadow: 0.8,
      shadowExpanded: 0.96,
    });
    expect(surfaceStyle(input({ shadowStrength: 1 })).shadowExpanded).toBe(1);
    expect(surfaceStyle(input({ shadow: false }))).toMatchObject({ shadow: 0, shadowExpanded: 0 });
  });

  it('gradiente: o fundo vai para o shader como base, com as cores e a força', () => {
    const style = surfaceStyle(input({ fill: 'gradient', gradientStrength: 0.3 }));
    expect(style.fill).toBe('#00161826');
    expect(style.gradient).toEqual({ base: '#161826', colors: AURORA, strength: 0.3 });
  });

  it('gradiente forte demais para os textos é limitado', () => {
    const style = surfaceStyle(
      input({ fill: 'gradient', gradientStrength: 1 }, { inks: [TEXT_INK, LABEL_INK] }),
    );
    expect(style.gradient!.strength).toBeLessThan(1);
    expect(style.gradient!.strength).toBeGreaterThan(0);
  });

  it('paleta em faixas: a força fica a pedida e cada cor escurece até os textos lerem sobre ela', () => {
    const inks = [TEXT_INK, LABEL_INK];
    const style = surfaceStyle(
      input({ fill: 'gradient', gradientStrength: 0.8 }, { inks, gradientColors: CORAL }),
    );
    expect(style.gradient!.strength).toBe(0.8);
    expect(style.gradient!.colors).toHaveLength(5);
    for (const color of style.gradient!.colors) {
      const backdrop = mix(parseHex('#161826'), parseHex(color), 0.8 * 0.75);
      for (const ink of inks) {
        expect(contrastRatio(parseHex(ink.color), backdrop)).toBeGreaterThanOrEqual(ink.min);
      }
    }
  });
});

describe('vidro', () => {
  const glass = (look: Partial<Appearance> = {}, extra: Partial<SurfaceInput> = {}) =>
    surfaceStyle(input({ fill: 'glass', ...look }, extra));

  it('liga o blur sozinho e pinta só uma película: 45% na barra, 63% na ilha aberta', () => {
    expect(glass()).toMatchObject({
      blur: true,
      fill: '#73161826',
      fillExpanded: '#a1161826',
      gradient: null,
      glass: { strength: 0.9, refraction: 0.72, light: false },
    });
  });

  it('o brilho da borda substitui o acabamento e o anel do design', () => {
    expect(glass()).toMatchObject({ finish: false, borderWidth: 0 });
  });

  it('sem o blur do sistema, o fundo volta a opaco e o brilho fica', () => {
    const style = glass({}, { blurAvailable: false });
    expect(style).toMatchObject({ blur: false, fill: '#161826', fillExpanded: '#161826' });
    expect(style.glass).not.toBeNull();
  });

  it('opacidade manual vale nos dois tamanhos', () => {
    const style = glass({ opacityFromTheme: false, opacity: 0.4 });
    expect(style.fill).toBe('#66161826');
    expect(style.fillExpanded).toBe('#66161826');
  });

  it('fundo quase preto vira o azul-escuro do omadock; cor clara usa o vidro claro', () => {
    expect(glass({ color: '#000000' }).fill).toBe('#73141822');
    expect(glass({ color: '#f2f2f2' }).glass!.light).toBe(true);
  });

  it('fundo desligado: sem vidro nem blur', () => {
    expect(glass({ background: false })).toMatchObject({ glass: null, blur: false });
  });
});

describe('readableStop', () => {
  it('cor que já deixa os textos legíveis não muda', () => {
    expect(readableStop('#0347b7', 0.3, '#161826', [TEXT_INK, LABEL_INK])).toBe('#0347b7');
  });

  it('cor clara escurece sem mudar o matiz nem a saturação', () => {
    const before = hslOf(parseHex('#e2ace1'));
    const after = hslOf(parseHex(readableStop('#e2ace1', 1, '#161826', [TEXT_INK, LABEL_INK])));
    expect(after.l).toBeLessThan(before.l);
    expect(after.h).toBeCloseTo(before.h, 1);
    expect(after.s).toBeCloseTo(before.s, 1);
  });
});

describe('grão', () => {
  it('a força da opção; sem fundo, nenhum', () => {
    expect(surfaceStyle(input({ grain: 0.18 })).grain).toBe(0.18);
    expect(surfaceStyle(input({ grain: 0.18, background: false })).grain).toBe(0);
  });
});

describe('cappedStrength', () => {
  const base = parseHex('#161826');

  it('mantém a força quando os textos ainda leem', () => {
    expect(cappedStrength(0.2, AURORA, '#161826', [TEXT_INK])).toBe(0.2);
  });

  it('desce até cada tinta atingir o contraste mínimo sobre a cor média', () => {
    const capped = cappedStrength(1, AURORA, '#161826', [TEXT_INK, LABEL_INK]);
    const average = mix(
      mix(parseHex(AURORA[0]), parseHex(AURORA[1]), 0.5),
      parseHex(AURORA[2]),
      1 / 3,
    );
    const backdrop = mix(base, average, capped * 0.75);
    expect(contrastRatio(parseHex(LABEL_INK.color), backdrop)).toBeGreaterThanOrEqual(3);
  });

  it('sem tintas, a força pedida', () => {
    expect(cappedStrength(0.9, AURORA, '#161826', [])).toBe(0.9);
  });
});
