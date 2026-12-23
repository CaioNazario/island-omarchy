import { describe, expect, it } from 'vitest';
import { isPressEvent, outsideBarPress } from './barPointer.js';

const surfaces = [
  { x: 10, y: 2, width: 200, height: 26 },
  { x: 400, y: 2, width: 400, height: 300 },
  { x: 900, y: 2, width: 200, height: 26 },
  { x: 410, y: 310, width: 380, height: 58 },
];

describe('outsideBarPress', () => {
  it('detecta clique fora, inclusive em outro monitor ou com coordenada negativa', () => {
    expect(outsideBarPress('500, 500\n', surfaces)).toBe(true);
    expect(outsideBarPress('-900, 20', surfaces)).toBe(true);
  });

  it.each(['20,10', '500,250', '950,10', '500,330', '10,2', '209.9,27.9'])(
    'preserva clique dentro das superfícies em %s',
    (point) => expect(outsideBarPress(point, surfaces)).toBe(false),
  );

  it.each(['', ',', 'NaN, 10', 'Infinity, 10', '5, 5, 5', 'Invalid dispatcher'])(
    'ignora posição inválida %s',
    (event) => expect(outsideBarPress(event, surfaces)).toBe(false),
  );
});

describe('isPressEvent', () => {
  it('aceita o aviso sem coordenadas e o do módulo antigo', () => {
    expect(isPressEvent('island-pointer-press')).toBe(true);
    expect(isPressEvent('island-pointer-press,5,5')).toBe(true);
    expect(isPressEvent('other')).toBe(false);
  });
});
