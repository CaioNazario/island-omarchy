// O compositor observa o clique sem capturá-lo; a geometria vem da cena QML,
// já com zoom e animação, em coordenadas globais (spec 02 "Clique fora").
export interface BarSurfaceRect {
  x: number;
  y: number;
  width: number;
  height: number;
}

/** Aviso de clique do `hypr/island.lua`. O módulo até a 0.11.5 mandava `,x,y` junto. */
export function isPressEvent(data: string): boolean {
  return data.split(',')[0] === 'island-pointer-press';
}

/** `cursor` é a saída do `hyprctl cursorpos`: `x, y`. */
export function outsideBarPress(cursor: string, surfaces: readonly BarSurfaceRect[]): boolean {
  const parts = cursor.trim().split(',');
  if (parts.length !== 2 || parts.some((part) => part.trim() === '')) return false;
  const x = Number(parts[0]);
  const y = Number(parts[1]);
  if (!Number.isFinite(x) || !Number.isFinite(y)) return false;
  return !surfaces.some(
    (rect) => x >= rect.x && x < rect.x + rect.width && y >= rect.y && y < rect.y + rect.height,
  );
}
