# Design components — original tutorial site

Clean-room rule applied: no Samsung logo, icon, screenshot, font, or copy is
used. Layout patterns (sticky nav, cards, code blocks, accordions) are generic
UI patterns written fresh for this project.

## Button
- variants: primary (accent/on-accent), secondary (surface-2/text), ghost
- sizes: sm 36px, md 44px
- states: default, hover (lift 1px), active, focus-visible (2px accent ring), disabled
- tokens: radius pill, font sm/600
- a11y: real `<button>`, visible focus, copy buttons announce via `aria-live`

## Card
- variants: default, official (success edge), unofficial (warning edge), danger
- tokens: bg surface, border, radius lg, shadow card, padding 24px
- states: default, hover (border accent), focus-within

## Code block
- header row: OS label + Copy button
- tokens: bg surface-3, mono sm, border, radius md
- long commands wrap; horizontal scroll only inside the block on small screens

## Checklist
- native checkbox inputs with labels, progress bar with `aria-valuenow`
- state stored only in the visitor's browser (`localStorage`)
- never persists device serials or personal data

## Firmware checker
- form: model text input + CSC select + current One UI select
- result region: `role="status"`, plain-language recommendation
- conservative logic: unknown model/CSC always yields "verify manually", never "safe to flash"

## Accordion (FAQ)
- native `<details>`/`<summary>` for keyboard support without JS
- visible focus ring, expanded state conveyed by the browser

## Badges / callouts
- info, success, warning, danger roles mapped to tokens
- text never relies on colour alone: each callout has a written label
