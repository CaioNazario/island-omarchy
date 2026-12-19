export function outsideBarPress(event, surfaces) {
    var _a, _b;
    const parts = event.split(',');
    if (parts.length !== 3 || parts[0] !== 'island-pointer-press')
        return false;
    if (!((_a = parts[1]) === null || _a === void 0 ? void 0 : _a.trim()) || !((_b = parts[2]) === null || _b === void 0 ? void 0 : _b.trim()))
        return false;
    const x = Number(parts[1]);
    const y = Number(parts[2]);
    if (!Number.isFinite(x) || !Number.isFinite(y))
        return false;
    return !surfaces.some((rect) => x >= rect.x && x < rect.x + rect.width && y >= rect.y && y < rect.y + rect.height);
}
