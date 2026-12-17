# DTNET+ Societal Impacts – digital card game (GameMaker)

Built from the Figma board "DTNET+ Skelton Card Pack".

## Open it
1. Unzip and open `DTNET_CardGame.yyp` in GameMaker (made for 2026.1 / IDE 2026.100).
2. Press Run (F5). The game starts on the About menu.

## What's inside
| Figma section | In the game |
|---|---|
| DTNET+ About | The main menu: About, Team, Instructions 1–3 and How to play pages |
| Gameboard | Playable A3 gameboard. You can have up to 6 boards per session |
| Digital Twins Societal Benefits | 18 cards, each with a front and a reverse |
| Digital Twins Societal Harms | 24 cards, each with a front and a reverse |

Cards are placed **front-up** (the category). The **reverse** has the prompt text.
Double-click a card to see both sides, with the reverse text in readable type.

## Controls
- Drag a card from the deck panel onto the board, or click it to preview.
- "Draw a random … card" deals a card into the Benefits or Harms slot.
- **Add post-it** (top bar): pick a colour, type, then Esc or click elsewhere to finish. Enter adds a new line. Ctrl+V pastes.
- Double-click a post-it to edit it. Right-click a card or post-it for more options.
- **F** flips the selected card. **Delete** removes it.
- Click the Project and Iteration fields to type in them. Click Yes / No / Maybe on the diamond, and click Conflict? or Resolution? to toggle them.
- Scroll to zoom. Drag empty space to pan. **F11** switches to fullscreen. **M** mutes the card sounds.
- The session autosaves (`dtnet_session.json` in the game's save folder). Use "Continue session" to pick it up again.

## PDF export
"Export results as PDF" asks where to save the file, then writes:
- for each board, an A3 page with the board exactly as laid out, and
- one or more results pages listing the project, iteration, review decision, conflict and resolution, and every card and post-it grouped by board zone (Need to Have, Want to Have, Nice to Have, Irrelevant, Discussion Space, Play Card Area, Benefits and Harms slots).

The PDF is written in pure GML, so no extension is needed.

## Code map
- `obj_game` – the only object (Create / Step / Draw GUI / Clean Up)
- `scr_data` – card text, categories and colours, menu pages
- `scr_board` – board drawing, zones and mouse interaction
- `scr_screens` – menu, top bar, deck panel and pop-ups
- `scr_session` – boards, post-its, text editing and save/load
- `scr_pdf` – PDF writer
- Card images are in `datafiles/cards/<key>_front.png` and `<key>_reverse.png`. Menu cards are in `datafiles/ui/`. You can replace any image with a new export of the same name.

## Sounds
Subtle card sounds are in `datafiles/sounds` (OGG): picking up, placing, flipping and dealing cards, plus a soft paper pat for post-its. Each has three variations and plays at a slight random pitch. Change the overall level with `SFX_VOLUME` in `scr_audio`, or replace any file with your own of the same name.

## Fonts
- **Source Sans 3** (body text, as on the cards) is bundled under the SIL Open Font License (`datafiles/fonts/OFL.txt`).
- **Gilroy SemiBold** is the card design's heading font. It is commercial, so it isn't bundled. If you have a licence, add `Gilroy-SemiBold.ttf` (or `.otf`) to **Included Files > fonts** in GameMaker. Titles in the game will use it automatically. Without it they use **Figtree SemiBold**, a free look-alike that is bundled under the SIL Open Font License (`datafiles/fonts/Figtree-OFL.txt`).

## Gameboard
`datafiles/ui/gameboard.png` is the A2 export (2380 × 1680) from the DTNET+ SIG design file. It's drawn at A3 layout size, so it stays sharp when zoomed, and the PDF renders at full A2 resolution.
