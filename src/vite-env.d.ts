/// <reference types="vite/client" />

// eruda ships without TypeScript declarations
declare module 'eruda' {
  const eruda: {
    init(options?: Record<string, unknown>): void;
    destroy(): void;
    show(): void;
    hide(): void;
    _devTools?: { _isShow: boolean };
  };
  export default eruda;
}
