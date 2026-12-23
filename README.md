# 2D TW Merc

A mercenary company for hire in a shifting, procedurally generated war. The first experiment is a touch-friendly browser campaign with simulated engagements.

Start with the [design index](docs/README.md).

## Play P1

Download [index.html](index.html) and open it in a browser with JavaScript enabled. No server or installation required. Save and Load share one local browser slot. Keep the same file and browser. Some file viewers and private sessions restrict storage.

Try New → seed 53 → Reserve & route on Take Cairn → Save → March → Fight. Load and try a different employer by releasing the job. Tap a holding to plan a route. Only the next step is taken each turn.

## Develop

Edit the files in [src](src) and run `node build.js --test` from the repository root with Node 22 or later. Commit the regenerated HTML alongside source changes. No packages required. Tune reservation scoring in [travel.js](src/travel.js) or terrain advantage in [battle.js](src/battle.js).
