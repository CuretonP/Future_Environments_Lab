# DTNET+ Societal Impacts of Digital Twins: the card game

A digital version of the **DTNET+ Skeleton Card Pack**, built to get groups talking about how digital twins affect society. Players work through benefit and harm cards, sort them on a shared gameboard, capture their thinking on post-its, and export the results as a PDF.

It runs in any modern browser. You can play on your own, put it on a WordPress site, or run a small server so several groups can play live at the same time.

**Play it online:** https://curetonp.github.io/Future_Environments_Lab/  
**Design files on Figma Community:** https://www.figma.com/community/file/1522554687083580071

![A gameboard in play, with cards sorted into zones, connected post-its and icons](docs/board.png)

## Why this game

Digital twins are becoming everyday tools in urban planning, healthcare, heritage, nature conservation and more. That raises questions for society:

- How will they change the way decisions are made, and how we are governed?
- Who should have a say in designing them?
- How should people be involved?

The card pack gives groups a structure for that conversation. The cards prompt discussion, and the board records where the group landed.

The game comes from the **Societal Impacts of Digital Twins special interest group (SIG)** of [DTNET+](https://www.dtnetplus.ac.uk/). DTNET+'s mission is to build a UK-wide community that will transform the UK's national capability in digital twinning.

## The cards

There are 42 cards, and each has a front and a reverse. The reverse carries the fuller description.

**18 benefit cards** in six categories:

- Health and Personalised Medicine
- Infrastructure and Urban Planning
- Environment and Sustainability
- Governance and Decision-Making
- Culture, Heritage, and Social Impact
- Education and Workforce Development

**24 harm cards** in eight categories:

- Data Ownership, Privacy, and Consent
- Bias, Discrimination, and Exclusion
- Cost and Economic Inequality
- Ethics, Trust, and Public Acceptance
- Energy, Infrastructure, and Sustainability
- Governance, Regulation, and Accountability
- Digital Divides and Disempowerment
- Over-Reliance on Models

## How to play

1. Start a session and add your **Project** and **Iteration** on the gameboard.
2. Drag cards onto the board from the deck, or draw a random card.
3. Sort them into **Need to Have**, **Want to Have**, **Nice to Have**, **Irrelevant**, or the **Discussion Space**.
4. Add post-its and icons. Double-click a post-it to write on it, and drag the dots on its edges to connect it to other post-its.
5. Mark the **Review Decision** (Yes, Maybe or No), **Conflict?** and **Resolution?**
6. Export your boards as a PDF.

Double-click a card to see its front and reverse. Press **F** to flip a card and **M** to mute the sounds. Use the **+** button to add more boards, up to six per session.

![The menu, with the About, Team, Instructions and How to play pages](docs/menu.png)

## Features

- **Card viewer:** shows a card's front and reverse side by side, and places the card on the board either way up.
- **Post-its** in five colours that you can type on.
- **Connectors:** arrows between post-its, drawn from four dots around each post-it.
- **Icons:** a star, thumbs-up and question mark. If you add one while a card or post-it is selected, it sticks to it and moves with it.
- **Review Decision, Conflict? and Resolution?** markers on every board.
- **PDF export:** a picture of each board, plus a results page. The results page lists every card by zone, the post-it text, the connections and the icons.
- **Autosave:** single-player sessions are saved in the browser, so you can carry on later.
- **Multiplayer:** players at the same table see each other's changes and pointers live.
- Subtle card and placement sounds, which you can mute.

## Ways to run it

| | What you need | Players |
|---|---|---|
| **GitHub Pages** | Nothing. This repository publishes itself (see below). | One per browser |
| **Any web host** | Upload the `public/` folder. | One per browser |
| **WordPress** | The plugin in `wordpress-plugin/` | One per browser, or shared tables with a server |
| **Multiplayer server** | Node.js 18 or newer | Many players per table, many tables |
| **GameMaker** | GameMaker 2026 | Desktop build |

### Play in the browser (GitHub Pages)

Every push to `main` publishes the game to GitHub Pages using `.github/workflows/pages.yml`. To switch this on, go to the repository's **Settings > Pages** and set **Source** to **GitHub Actions**. The game then appears at https://curetonp.github.io/Future_Environments_Lab/.

GitHub Pages only serves files, so this copy is single-player.

To try it on your own computer, run a simple web server in the `public` folder, for example `python -m http.server`, and open `http://localhost:8000`. Opening `index.html` directly from disk shows the game, but browsers block its sounds and PDF export.

### Multiplayer

```bash
npm install
npm start
```

Open the address it prints. Players type a name and a **table name**, and everyone at the same table shares the same boards live. You can run it on a laptop for a workshop, or on a cloud host so people can play from anywhere. To restrict who can join, set an **access code**.

See **[docs/MULTIPLAYER.md](docs/MULTIPLAYER.md)** for hosting options, settings and backups. A `Dockerfile` is included.

### WordPress

The plugin in `wordpress-plugin/dtnet-card-game/` adds a **DTNET+ card game** block and a `[dtnet_card_game]` shortcode. To install it:

1. Copy `public/` into the plugin folder and name the copy `game`. In this repository, `game` is a link to `public/`.
2. Zip the `dtnet-card-game` folder.
3. In WordPress, go to **Plugins > Add New Plugin > Upload Plugin** and upload the zip.

On its own the plugin is single-player. For shared tables, enter the address of a running multiplayer server under **Settings > DTNET+ card game**. The plugin's `readme.txt` has the details.

### GameMaker

Open `gamemaker/DTNET_CardGame.yyp` in GameMaker 2026. This version has cards, boards, post-its and PDF export. It doesn't yet have connectors, icons or multiplayer.

## Repository layout

```
public/                  the browser game (shared by every web version)
  index.html, game.js    page, styles and game logic
  ops.js                 board rules, shared by the browser and the server
  data.js                card text and menu pages
  cards/ ui/             card fronts and reverses, gameboard and menu art (WebP)
  sounds/ fonts/ lib/    sounds, fonts, jsPDF
server.js                multiplayer server (Node.js + ws)
wordpress-plugin/        WordPress plugin
gamemaker/               GameMaker 2026 project
docs/                    multiplayer guide and screenshots
.github/workflows/       GitHub Pages deployment
```

The web game is plain HTML, CSS and JavaScript, with no build step. Every change to a board is an "operation" that `ops.js` checks and applies. The server runs the same checks and refuses anything they don't allow, so the browser and the server always agree on the rules.

## Design files

The original design files for the card pack are on Figma Community: https://www.figma.com/community/file/1522554687083580071. You can open them or duplicate them into your own Figma account.

## Contributing

Issues and pull requests are welcome. To change the card text or the menu pages, edit `public/data.js`; card images are in `public/cards/`, named by card key (for example `b00_front.webp` and `b00_reverse.webp`). Please test a change in single-player and with two browser windows at the same multiplayer table before opening a pull request.

## Credits

The card pack's content and design are by the DTNET+ Societal Impacts of Digital Twins SIG:

- Jennifer Schooling (Lead)
- Negar Ahmadpoor
- Paul Cureton
- Chris Burr

Find out more, and contribute to the next generation of digital twins, at [dtnetplus.ac.uk](https://www.dtnetplus.ac.uk/).

## Licences

- **Code:** GNU General Public License v3.0. See [LICENSE](LICENSE).
- **WordPress plugin:** GPL-2.0-or-later, the licence WordPress plugins usually carry. It can be shared under GPL v3 along with the rest of the code.
- **Card artwork and text:** © the DTNET+ Societal Impacts SIG, and not covered by the code licence. Please ask before reusing them outside this game.
- **Fonts:** Source Sans 3 and Figtree, under the SIL Open Font License (see `public/fonts/`).
- **jsPDF 2.5.1:** MIT licence (see `public/lib/`).
