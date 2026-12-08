import type { JSX } from "solid-js"

export interface ActivityFrameProps {
  /** A IA esta trabalhando agora (ou acabou de terminar, no intervalo). */
  active: boolean
  /** Ligado/desligado pelo comando (mod+shift+b). */
  enabled: boolean
  /** Espessura da borda em px. */
  width: number
  /** Volta completa do degradê em segundos. */
  speed: number
  /** Cor base do anel. */
  color: string
}

/**
 * Camada fixa, sem captura de mouse, desenhada por cima da janela inteira.
 * O anel é um gradiente recortado (mask) — só a moldura aparece.
 */
export function ActivityFrame(props: ActivityFrameProps): JSX.Element {
  return (
    <div
      class="oab-root"
      data-active={props.active ? "true" : "false"}
      data-enabled={props.enabled ? "true" : "false"}
      style={{
        "--oab-width": `${props.width}px`,
        "--oab-speed": `${props.speed}s`,
        "--oab-color": props.color,
      }}
    >
      <div class="oab-ring" />
      <div class="oab-bloom" />
    </div>
  )
}
