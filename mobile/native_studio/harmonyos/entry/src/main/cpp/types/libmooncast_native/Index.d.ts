export const open: (font: Uint8Array) => object;
export const paint: (handle: object, width: number, height: number, scale: number) => ArrayBuffer;
export const next: (handle: object) => string;
export const send: (handle: object, event: string) => void;
export const tap: (handle: object, x: number, y: number) => void;
export const scroll: (handle: object, distance: number) => void;
