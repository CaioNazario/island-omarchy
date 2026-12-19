// O compositor observa o clique sem capturá-lo; a geometria vem da cena QML,
// já com zoom e animação, em coordenadas globais (spec 02 "Clique fora").
export interface BarSurfaceRect {
  x: number;
  y: number;
  width: number;
  height: number;
}

export function outsideBarPress(event: string, surfaces: readonly BarSurfaceRect[]): boolean {
  const parts = event.split(',');
  if (parts.length !== 3 || parts[0] !== 'island-pointer-press') return false;
  if (!parts[1]?.trim() || !parts[2]?.trim()) return false;
  const x = Number(parts[1]);
  const y = Number(parts[2]);
  if (!Number.isFinite(x) || !Number.isFinite(y)) return false;
  return !surfaces.some(
    (rect) => x >= rect.x && x < rect.x + rect.width && y >= rect.y && y < rect.y + rect.height,
  );
}
