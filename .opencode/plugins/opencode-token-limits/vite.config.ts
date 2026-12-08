import { defineConfig } from "vite"
import { gui } from "@opencode/plugin/gui/vite"

// O preset gera UM arquivo CommonJS em dist/gui-experimental.cjs e mantém
// externos os módulos que o app fornece (solid-js, @opencode/plugin/gui, ...).
export default defineConfig({ plugins: [gui()] })
