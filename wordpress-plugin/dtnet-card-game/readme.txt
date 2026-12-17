=== DTNET+ Card Game ===
Contributors: dtnet
Tags: game, education, digital twins, workshop
Requires at least: 6.3
Tested up to: 7.2
Requires PHP: 7.4
Stable tag: 1.1.0
License: GPLv2 or later

The DTNET+ Societal Impacts of Digital Twins card game, on any page or post.

== Description ==

Players draw benefit and harm cards, arrange them on gameboards, add post-its, connectors and icons, and export the results as a PDF.

* Block editor: add the "DTNET+ card game" block (in the Embeds group).
* Classic editor, widgets or page builders: use the shortcode `[dtnet_card_game]`.
* Shortcode options: `align="full"` spans the whole screen width (the default, `wide`, uses your theme's wide layout; `none` keeps it to the text column), `height="720"` sets a fixed height, and `fullscreen="no"` hides the full-screen button.

The game runs in a frame so your theme's styles and the game's styles can't clash. It needs no account and sends nothing anywhere: in single-player mode each visitor's boards are saved in their own browser.

== Multiplayer ==

Shared tables need the DTNET+ multiplayer server, a small Node.js program (in the multiplayer download). Ordinary WordPress hosting can't run it, so host it elsewhere (for example a small VPS, Render, Railway or Fly.io) and enter its address under Settings > DTNET+ card game. If your WordPress site uses https, the game server needs https too. If the server can't be reached the game falls back to single-player.

Invite links point at the WordPress page the game is on, with the table name after a # sign.

== Installation ==

1. Plugins > Add New Plugin > Upload Plugin, choose dtnet-card-game.zip, then Install Now and Activate.
2. Edit a page, add the "DTNET+ card game" block (or the shortcode), and publish.

== Licences ==

Plugin code: GPLv2 or later. Card artwork and text: DTNET+ Societal Impacts SIG. Fonts: Source Sans 3 and Figtree (SIL Open Font License, see game/fonts). jsPDF 2.5.1: MIT (see game/lib).

== Changelog ==

= 1.1.0 =
* A "Back to <your site name>" button at the bottom left of the game's menu, linking to the site's home page. Developers can change or hide it with the dtnet_card_game_back_link filter.

= 1.0.0 =
* First release: block, shortcode, settings page, optional multiplayer server.
