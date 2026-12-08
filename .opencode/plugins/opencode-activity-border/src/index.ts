import { Plugin } from "@opencode/plugin"

/**
 * Parte server: minima de proposito.
 *
 * Todo o trabalho da borda acontece na GUI (`./gui-experimental`), que le o
 * status das sessoes pelo store reativo do app (`server.data.session.status`).
 * Mesmo assim a parte server precisa existir: um plugin cuja parte server falha
 * ao carregar nao tem GUI.
 */
export default Plugin.define({
  id: "activity-border",
  setup() {
    return () => undefined
  },
})
