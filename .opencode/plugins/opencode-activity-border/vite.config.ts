import { defineConfig } from "vite"
import { gui } from "@opencode/plugin/gui/vite"

// Gera UM arquivo CommonJS em dist/gui-experimental.cjs.
export default defineConfig({ plugins: [gui()] })
