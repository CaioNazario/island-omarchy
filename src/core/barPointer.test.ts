import { describe, expect, it } from 'vitest';
import { outsideBarPress } from './barPointer.js';

const surfaces = [
  { x: 10, y: 2, width: 200, height: 26 },
  { x: 400, y: 2, width: 400, height: 300 },
  { x: 900, y: 2, width: 200, height: 26 },
  { x: 410, y: 310, width: 380, height: 58 },
];

describe('outsideBarPress', () => {
  it('detecta clique fora, inclusive em outro monitor ou com coordenada negativa', () => {
    expect(outsideBarPress('island-pointer-press,500,500', surfaces)).toBe(true);
    expect(outsideBarPress('island-pointer-press,-900,20', surfaces)).toBe(true);
  });

  it.each(['20,10', '500,250', '950,10', '500,330', '10,2', '209.9,27.9'])(
    'preserva clique dentro das superfícies em %s',
    (point) => expect(outsideBarPress(`island-pointer-press,${point}`, surfaces)).toBe(false),
  );

  it.each([
    'other,500,500',
    'island-pointer-press,,',
    'island-pointer-press,NaN,10',
    'island-pointer-press,Infinity,10',
    'island-pointer-press,5,5,5',
  ])('ignora evento inválido %s', (event) => expect(outsideBarPress(event, surfaces)).toBe(false));
});
