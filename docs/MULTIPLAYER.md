# Running the multiplayer server

The multiplayer edition is a small Node.js server (`server.js`) that serves the game from `public/` and keeps every player at a table in sync over WebSockets. Tables are saved to a JSON file, so groups can come back later. It needs no database, accounts or third-party services.

## How it works for players

1. Open the game's address in a browser (Chrome, Edge, Firefox or Safari).
2. Type **your name** and a **table name**, such as `group-a`, then press **Join table**.
3. Everyone who types the same table name shares the same gameboards live:
   - Cards, post-its, connectors, icons, typing, Project and Iteration, the Review Decision, Conflict? and Resolution? all update for everyone within a moment.
   - Each player's pointer shows on the board in their own colour, with their name.
   - Everyone at the table is listed in the top bar.
4. Several groups can play at once by using different table names.
5. Tables are saved on the server, so groups can come back later and carry on. Anyone at the table can export the PDF.

From the menu, **Copy link** gives an invite link that opens the game with the table name filled in. **New session for this table** clears the table for everyone; it asks you to confirm first.

If two people move the same card at the same moment, the last move wins.

## Running the server

You need **Node.js 18 or newer** (https://nodejs.org).

```
npm install
npm start
```

The server prints the addresses to use:

```
DTNET+ card game is running.
  On this computer:      http://localhost:8080
  Others on the network: http://192.168.1.23:8080
```

### Option 1: a laptop at a workshop
Run the server on one laptop. Everyone on the **same Wi-Fi** opens the "Others on the network" address. If others can't connect, allow Node.js through the laptop's firewall when it asks. Some guest or eduroam networks block connections between devices; a phone hotspot or a small travel router avoids that.

### Option 2: a cloud host (play from anywhere)
Any host that runs Node.js apps works. For example, on **Render**:
1. Use this repository (or a fork of it).
2. On render.com, choose **New > Web Service** and pick the repository.
3. Set the build command to `npm install` and the start command to `npm start`.
4. Add a **persistent disk** mounted at `/data` and set the environment variable `DATA_FILE=/data/tables.json`. Without a disk, tables are wiped when the service restarts.

Railway, Fly.io, a university server or a virtual machine work the same way. A `Dockerfile` is included for hosts that use containers.

### Settings
Set these as environment variables:

| Variable | What it does | Default |
|---|---|---|
| `PORT` | Port to listen on (cloud hosts set this for you) | `8080` |
| `ACCESS_CODE` | If set, players must type this code to join. Use it on a public server. | none |
| `DATA_FILE` | Where tables are saved | `./data/tables.json` |

Example: `ACCESS_CODE=dtnet2026 npm start` (on Windows PowerShell: `$env:ACCESS_CODE="dtnet2026"; npm start`).

## Notes
- **Security:** anyone who knows the address and a table name (and the access code, if set) can join that table. Use an access code and unguessable table names for anything sensitive. Serve it over HTTPS on a public host; cloud hosts like Render do this automatically.
- **Single-player still works:** if the `public` folder is put on ordinary web hosting without this server, the game runs single-player and saves in the browser.
- **Backups:** to back up every table, copy `data/tables.json`.

## Files
- `server.js`: the server. It serves the game and keeps tables in sync.
- `public/ops.js`: the shared game rules. The browser and the server both use them, and the server rejects anything they don't allow.
- `public/game.js`, `public/index.html`, `public/data.js`: the game itself. `data.js` holds the card text and menu pages.
- `public/cards`, `public/ui`, `public/sounds`, `public/fonts`, `public/lib`: artwork, sounds, fonts (SIL Open Font License) and jsPDF (MIT licence).

## Using the server with WordPress

Enter the server's address under **Settings > DTNET+ card game** in WordPress. The game on your WordPress pages then joins tables on this server, and invite links point back to the WordPress page. If WordPress is on https, the server must be on https too.
