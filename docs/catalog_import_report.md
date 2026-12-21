# Playroom — Shared Market Catalog Implementation & QA Audit
**20 December 2026 | Existing Flask / MySQL project**

## Import results
- 154 requested titles imported, preserving 24 existing records. 178 total catalog records and unique SKUs. Re-running the seed inserted 0 additional products.
- 141 researched listings approved for customer discovery; 13 exact-edition or series titles remain pending review and hidden.
- All 154 imported listings start at zero Playroom stock. Market listings do not establish store stock, supplier agreements or image rights. One explicitly DEMO supplier is assigned, with supplier availability disabled until confirmed.
- Research observations and source URLs live in the product rows and versioned JSON evidence. Prices where present are snapshots, not live guarantees. No claimed discounts are automatically applied twice.
- No package image is presented without verified reuse authorization. A neutral product placeholder is used; the home-page lifestyle photograph is an original illustrative asset, not an image of an actual game.

## Category assignments — imported records
Category membership overlaps; these counts must not be added to calculate product count.

| Category | Imported records |
| --- | ---: |
| Board Games | 56 |
| Card Games | 81 |
| Educational Games | 5 |
| Egyptian Games | 45 |
| Family Games | 59 |
| Kids Games | 17 |
| Party Games | 38 |
| Strategy Games | 27 |
| Trading Card Games | 9 |
| Two-Player Games | 67 |

## Metadata completeness
The count below is a count of records with a missing field, not a count of failed imports. Unverified transliterations and representative editions are separately noted in the source evidence.

| Field | Missing |
| --- | ---: |
| Arabic name | 80 |
| brand | 42 |
| price | 17 |
| minimum players | 76 |
| maximum players | 76 |
| age | 69 |
| duration | 83 |
| difficulty | 153 |
| language | 142 |
| short description | 10 |
| gameplay | 96 |
| authorized image | 154 |
| source URL | 1 |

## Pending review (not customer-visible)
- Classic Playing Cards
- Digimon Card Game
- Disney Lorcana
- Dragon Ball Card Game
- Gundam Card Game
- Magic: The Gathering
- One Piece Card Game
- Pokémon TCG
- Riftbound: League of Legends
- Skrew
- Skrew Sa7eb Sa7bo
- Skrew Second Edition
- Yu-Gi-Oh!

## Per-product sourcing and outstanding information
All imported products have unverified supplier sourcing and zero Playroom inventory. A blank/unknown source does not imply that a title is unavailable on the Egyptian market.

| Product | Status | Source | Missing fields |
| --- | --- | --- | --- |
| #ABtalks | APPROVED | [Listing](https://nilco-int.com/en/products/342-abtalks-official-card-game) | Arabic name, minimum players, maximum players, duration, difficulty, language, gameplay, authorized image |
| 12 Days | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/12-days) | Arabic name, brand, minimum players, maximum players, age, duration, difficulty, language, authorized image |
| 12 Gangsters | APPROVED | [Listing](https://nilco-int.com/en/products/169-12-gangsters) | Arabic name, duration, difficulty, language, short description, gameplay, authorized image |
| 13 Clues | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/13-clues) | Arabic name, duration, difficulty, language, gameplay, authorized image |
| 2ool Ameme | APPROVED | [Listing](https://2oolameme.com/products/2ool-ameme) | difficulty, language, authorized image |
| 2ool Aw E3mel | APPROVED | [Listing](https://2oolameme.com/products/2ool-aw-e3mel) | difficulty, language, authorized image |
| 2ool Aw E3mel Extreme | APPROVED | [Listing](https://2oolameme.com/products/2ool-aw-e3mel-extreme) | difficulty, language, authorized image |
| 2ool Aw E3mel Extreme Geib | APPROVED | [Listing](https://2oolameme.com/products/2ool-aw-e3mel-extreme-geib) | minimum players, maximum players, difficulty, language, authorized image |
| 2ool Aw E3mel Geib | APPROVED | [Listing](https://2oolameme.com/products/2ool-aw-e3mel-geib) | minimum players, maximum players, difficulty, language, authorized image |
| 3am Habdo | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/3am-habdo) | brand, minimum players, maximum players, age, duration, difficulty, language, authorized image |
| 3andleb El 23da | APPROVED | [Listing](https://diwanegypt.com/product/3andleb-el-23da-card-game/) | brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| 7 Wonders | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/7-wonders-new-ed) | Arabic name, difficulty, language, gameplay, authorized image |
| 7 Wonders Duel | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/7-wonders-duel) | Arabic name, difficulty, language, gameplay, authorized image |
| 9 Lives | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/9-lives) | Arabic name, brand, minimum players, maximum players, age, duration, difficulty, language, authorized image |
| A Game of Cat & Mouth | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/a-game-of-cat-mouth) | Arabic name, difficulty, language, authorized image |
| A Message from the Stars | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/a-message-from-the-stars) | Arabic name, difficulty, language, gameplay, authorized image |
| A War of Whispers | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/a-war-of-whispers-2nd-ed) | Arabic name, age, duration, difficulty, language, gameplay, authorized image |
| Abalone | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/abalone) | Arabic name, difficulty, language, gameplay, authorized image |
| Above and Below | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/above-and-below) | Arabic name, difficulty, language, gameplay, authorized image |
| Ana Msh 3arefni | APPROVED | [Listing](https://2oolameme.com/products/ana-msh-3arefni) | difficulty, language, authorized image |
| Arabic Crosswords | APPROVED | [Listing](https://nilco-int.com/en/products/224-cross-words-arabic) | Arabic name, minimum players, maximum players, duration, difficulty, gameplay, authorized image |
| Arkham Horror | APPROVED | [Listing](https://www.fantasyflightgames.com/product/arkham-horror-third-edition/) | Arabic name, difficulty, language, gameplay, authorized image |
| Atlantis Exodus | APPROVED | [Listing](https://capstone-games.com/products/atlantis-exodus) | Arabic name, brand, age, difficulty, language, gameplay, authorized image |
| Autobees Complete | APPROVED | [Listing](https://2oolameme.com/products/autobeez-complete) | difficulty, authorized image |
| Azul | APPROVED | [Listing](https://store.asmodee.com/products/azul) | Arabic name, difficulty, language, gameplay, authorized image |
| Backgammon | APPROVED | [Listing](https://nilco-int.com/en/products/358-nilco-tawla-show-box-carton) | difficulty, language, gameplay, authorized image |
| Bank El Haz | APPROVED | [Listing](https://nilco-int.com/en/products/221-original-bank-el-hazz) | minimum players, maximum players, difficulty, language, gameplay, authorized image |
| Bedoon Kalam | APPROVED | [Listing](https://nilco-int.com/en/products/241-bedoon-kalaam-magnetic) | age, difficulty, language, authorized image |
| Bingo | APPROVED | [Listing](https://hedeya.com/products/bingo-game/) | minimum players, maximum players, duration, difficulty, language, gameplay, authorized image |
| Bubble Stories | APPROVED | [Listing](https://nilco-int.com/en/products/176-bubble-stories) | Arabic name, duration, difficulty, language, short description, gameplay, authorized image |
| Carcassonne | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/carcassonne-ar-en) | Arabic name, difficulty, gameplay, authorized image |
| Carnaval | APPROVED | [Listing](https://nilco-int.com/index.php/en/products/86-carnaval) | difficulty, language, authorized image |
| Casino Aflam | APPROVED | [Listing](https://casinoal3ab.com/products/casino-aflam) | age, duration, difficulty, language, authorized image |
| Casino Al3ab | APPROVED | [Listing](https://casinoal3ab.com/products/casino-al3ab) | minimum players, maximum players, age, duration, difficulty, language, authorized image |
| Casino Al3ab Serry | APPROVED | [Listing](https://www.games2egypt.com/Product/38535/casino-el-al3ab-serry-version-card-game) | minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Catan | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/catan-ar-en-3-4-players) | Arabic name, brand, age, difficulty, gameplay, authorized image |
| Catan Seafarers | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/catan-seafarers-ar-en-3-4-players) | Arabic name, brand, age, duration, difficulty, gameplay, authorized image |
| Checkers | APPROVED | [Listing](https://nilco-int.com/en/products/200-disney-checkers-lion-king) | Arabic name, difficulty, language, gameplay, authorized image |
| Chess | APPROVED | [Listing](https://nilco-int.com/index.php/en/products/359-nilco-chess-show-box-carton) | age, difficulty, language, gameplay, authorized image |
| Classic Playing Cards | PENDING | [Listing](https://nilco-int.com/en/products/97-playing-cards) | Arabic name, brand, price, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Codenames Arabic | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/codenames-arabic) | Arabic name, brand, minimum players, maximum players, age, duration, difficulty, gameplay, authorized image |
| Codenames English | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/codenames-english) | Arabic name, minimum players, maximum players, difficulty, gameplay, authorized image |
| Connect 4 | APPROVED | [Listing](https://hedeya.com/products/connect-4-game-5010993478811) | Arabic name, duration, difficulty, language, gameplay, authorized image |
| Cupcake Academy | APPROVED | [Listing](https://nilco-int.com/en/products/38-cupcake-academy) | difficulty, language, authorized image |
| Deal Masrawy | APPROVED | [Listing](https://nilco-int.com/index.php/en/products/245-plastic-box-deal-masrawy) | difficulty, language, authorized image |
| Deal Millionaire | APPROVED | [Listing](https://nilco-int.com/en/products/244-plastic-box-deal-millionaire) | Arabic name, brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Digimon Card Game | PENDING | [Listing](https://www.hobbycorneregypt.com/products/world-convergence-bt21-booster-pack) | Arabic name, brand, price, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Disney Lorcana | PENDING | [Listing](https://disneylorcana.com/en/product/wilds-unknown/?pubDate=20260414) | Arabic name, price, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Disney Ludo | APPROVED | [Listing](https://nilco-int.com/en/products/201-disney-ludo-mickey-and-friends) | difficulty, language, authorized image |
| Disney Memory Game | APPROVED | [Listing](https://nilco-int.com/en/products/334-disney-memory-game-stitch) | duration, difficulty, language, authorized image |
| Disney Stitch Bingo | APPROVED | [Listing](https://nilco-int.com/en/products/330-bingo-disney-stitch) | difficulty, language, authorized image |
| Disney Tic Tac Trio | APPROVED | [Listing](https://nilco-int.com/en/products/332-disney-tic-tac-trio-stitch) | difficulty, language, authorized image |
| Dixit | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/dixit-revised-ed) | Arabic name, difficulty, language, gameplay, authorized image |
| Dominoes | APPROVED | [Listing](https://www.games2egypt.com/Product/40392/ceramic-dominoes-with-metal-elegant-storage-box) | Arabic name, brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Dots and Lines | APPROVED | [Listing](https://nilco-int.com/en/products/92-dots-and-lines) | difficulty, language, gameplay, authorized image |
| Dr. Eureka | APPROVED | [Listing](https://nilco-int.com/en/products/39-dr-eureka) | difficulty, language, authorized image |
| Dragon Ball Card Game | PENDING | [Listing](https://www.hobbycorneregypt.com/products/cross-force-fb10-booster-box-24-packs) | Arabic name, brand, price, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Draw n Roll | APPROVED | [Listing](https://nilco-int.com/index.php/en/products/166-draw-n-roll) | difficulty, language, authorized image |
| E3ml Scene | APPROVED | [Listing](https://nilco-int.com/index.php/en/products/365-nilco-e3ml-scene) | difficulty, language, authorized image |
| Eb3t Location | APPROVED | [Listing](https://diwanegypt.com/product/eb3t-location-card-game/) | brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| El Cinema2i | APPROVED | [Listing](https://diwanegypt.com/product/el-cinema2i-card-game/) | brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| El De7k El Mamnoo3 | APPROVED | [Listing](https://diwanegypt.com/product/elde7k-l-mamnoo3-card-game/) | brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| El Koz | APPROVED | [Listing](https://www.noon.com/egypt-en/elkooz-card-game/Z2092B6FD7512D0F71CCDZ/p/) | minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Exploding Kittens | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/exploding-kittens-1) | Arabic name, brand, minimum players, maximum players, age, duration, difficulty, language, authorized image |
| Exploding Kittens Good vs Evil | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/exploding-kittens-good-vs-evil) | Arabic name, brand, minimum players, maximum players, age, duration, difficulty, language, authorized image |
| Fish Club | APPROVED | [Listing](https://nilco-int.com/index.php/en/products/168-fish-club) | difficulty, language, authorized image |
| Floor is Lava | APPROVED | [Listing](https://nilco-int.com/en/products/343-nilco-floor-is-lava) | difficulty, language, gameplay, authorized image |
| Fy El Markaz El Tany | APPROVED | [Listing](https://diwanegypt.com/product/fy-el-markez-el-tani-card-game/) | brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Gam3ya w Dayra | APPROVED | [Listing](https://casinoal3ab.com/products/gam3ya-w-dayra) | minimum players, maximum players, age, duration, difficulty, language, authorized image |
| Gibo Educational Cards | APPROVED | [Listing](https://nilco-int.com/en/products/180-gibo-flash-card-learn-the-arabic-alphabet) | minimum players, maximum players, duration, difficulty, gameplay, authorized image |
| Go Fish | APPROVED | [Listing](https://kassemstore.com/product/go-fish-card-game-stitch) | Arabic name, price, minimum players, maximum players, age, duration, difficulty, language, short description, gameplay, authorized image |
| Go Go Gelato | APPROVED | [Listing](https://nilco-int.com/en/products/119-go-go-gelato) | Arabic name, difficulty, language, authorized image |
| Gobblet Gobblers | APPROVED | [Listing](https://nilco-int.com/en/products/41-gobblet-gobblers) | minimum players, maximum players, difficulty, language, gameplay, authorized image |
| Gundam Card Game | PENDING | [Listing](https://www.gundam-gcg.com/en/products/st01.html) | Arabic name, brand, price, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Head to Tail | APPROVED | [Listing](https://nilco-int.com/index.php/en/products/165-head-to-tail) | difficulty, language, authorized image |
| I Am a Banana | APPROVED | [Listing](https://nilco-int.com/en/products/167-i-am-a-banana) | Arabic name, minimum players, maximum players, age, duration, difficulty, language, short description, gameplay, authorized image |
| Jackaroo | APPROVED | [Listing](https://nilco-int.com/en/products/216-jackaroo) | difficulty, language, gameplay, authorized image |
| Jackaroo Deluxe | APPROVED | [Listing](https://nilco-int.com/en/products/218-%D8%AC%D8%A7%D9%83%D8%A7%D8%B1%D9%88-%D8%AF%D9%8A%D9%84%D9%88%D9%83%D8%B3) | difficulty, language, gameplay, authorized image |
| Jackaroo LOC | APPROVED | [Listing](https://nilco-int.com/en/products/361-jackaroo-loc) | Arabic name, duration, difficulty, language, gameplay, authorized image |
| Jenga | APPROVED | [Listing](https://z4eg.com/product/hasbro-gaming-jenga-classic/) | minimum players, maximum players, duration, difficulty, language, gameplay, authorized image |
| Kalam A-deep | APPROVED | [Listing](https://2oolameme.com/products/kalam-a-deep) | duration, difficulty, authorized image |
| Kamelha Enta | APPROVED | [Listing](https://diwanegypt.com/product/kamelha-enta-card-game/) | brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Kelma 5atar | APPROVED | [Listing](https://diwanegypt.com/product/kelma-5atar-card-game/) | brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Kelma Graphic | APPROVED | [Listing](https://diwanegypt.com/product/kelma-graphic-card-game/) | brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Kelmet El Ser Mostathmer | APPROVED | [Listing](https://2oolameme.com/products/kelmet-el-ser-mostathmer) | difficulty, language, authorized image |
| Liar's UNO | APPROVED | [Listing](https://www.bingo.eg/product/mattel-liars-uno-card-game-for-adults-kids-families-parties-game-nights-trick-play-bluffing/) | Arabic name, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Ludo | APPROVED | [Listing](https://diwanegypt.com/product/nilco-ludo/) | Arabic name, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Ma3ahom Wala 3alehom | APPROVED | [Listing](https://2oolameme.com/products/ma3ahom-wala-3alehom) | difficulty, language, authorized image |
| Mafia | APPROVED | [Listing](https://nilco-int.com/en/products/94-mafia) | difficulty, language, authorized image |
| Magic: The Gathering | PENDING | [Listing](https://www.hobbycorneregypt.com/products/foundations-play-booster-pack) | Arabic name, brand, price, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Mahdsh Byl3bha Bl Sahel | APPROVED | [Listing](https://casinoal3ab.com/products/mahadsh-byl3bha-belsahel) | minimum players, maximum players, age, duration, difficulty, language, authorized image |
| Mastermind | APPROVED | [Listing](https://nilco-int.com/index.php/en/products/344-nilco-mastermind) | Arabic name, age, duration, difficulty, language, short description, gameplay, authorized image |
| Mesh Mertahlak | APPROVED | [Listing](https://2oolameme.com/products/mesh-mertahlak) | difficulty, language, authorized image |
| Mn El Alef Lel Ya2 | APPROVED | [Listing](https://diwanegypt.com/product/mn-el-alef-lel-ya2-card-game/) | brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Mn Ka2el | APPROVED | [Listing](https://diwanegypt.com/product/mn-ka2el-card-game/) | minimum players, maximum players, difficulty, language, authorized image |
| Monopoly Classic | APPROVED | [Listing](https://www.toptoyseg.com/product/monopoly-classic/) | Arabic name, brand, minimum players, maximum players, duration, difficulty, language, gameplay, authorized image |
| Monopoly Deal | APPROVED | [Listing](https://hedeya.com/products/5010993554898-monopoly-deal) | Arabic name, price, minimum players, maximum players, age, difficulty, language, authorized image |
| Monopoly Empire | APPROVED | [Listing](https://diwanegypt.com/product/monopoly-empire-game-english-sc801/) | Arabic name, brand, minimum players, maximum players, age, duration, difficulty, gameplay, authorized image |
| Monopoly for Millennials | APPROVED | [Listing](https://diwanegypt.com/product/monopoly-for-millennials-game-sc806/) | Arabic name, brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Ocean Traps | APPROVED | [Listing](https://nilco-int.com/en/products/116-ocean-traps) | Arabic name, difficulty, language, gameplay, authorized image |
| Oh My Gold | APPROVED | [Listing](https://nilco-int.com/en/products/172-oh-my-gold) | Arabic name, duration, difficulty, language, short description, gameplay, authorized image |
| One Piece Card Game | PENDING | [Listing](https://www.games2egypt.com/Product/43234/bandai-namco-card-game-anime-one-piece-two-legends-booster-random-pack-english-version) | Arabic name, price, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Othello | APPROVED | [Listing](https://www.games2egypt.com/Product/36534/nilco-othello-classic-board-game) | Arabic name, duration, difficulty, language, gameplay, authorized image |
| Pandemic | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/pandemic) | Arabic name, difficulty, language, gameplay, authorized image |
| Pengoloo | APPROVED | [Listing](https://nilco-int.com/en/products/40-pengoloo) | difficulty, language, authorized image |
| Phase 10 | APPROVED | [Listing](https://nilco-int.com/en/products/246-plastic-box-phase-10) | difficulty, language, authorized image |
| Pictionary | APPROVED | [Listing](https://shop.mattel.com/products/pictionary-dkd47) | Arabic name, price, minimum players, maximum players, duration, difficulty, language, gameplay, authorized image |
| Play With Time | APPROVED | [Listing](https://nilco-int.com/en/products/69-play-with-time) | minimum players, maximum players, difficulty, language, authorized image |
| Playlist | APPROVED | [Listing](https://2oolameme.com/products/playlist) | minimum players, maximum players, difficulty, language, authorized image |
| Pokémon TCG | PENDING | [Listing](https://www.games2egypt.com/Product/40047/pokemon-trading-card-game-medium-black-pack) | Arabic name, brand, price, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Riftbound: League of Legends | PENDING | [Listing](https://www.hobbycorneregypt.com/products/spiritforged-booster-pack) | Arabic name, brand, price, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Rings Up | APPROVED | [Listing](https://nilco-int.com/en/products/43-rings-up) | difficulty, language, authorized image |
| Rummikub | APPROVED | [Listing](https://nilco-int.com/en/products/87-rummikub) | brand, difficulty, language, gameplay, authorized image |
| Scout | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/scout) | Arabic name, brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Selselet Nogoom | APPROVED | [Listing](https://diwanegypt.com/product/selselet-nogoom-card-game/) | brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Sequence | APPROVED | [Listing](https://nilco-int.com/en/products/364-sequence-classic-local-plastic-chips-) | Arabic name, difficulty, language, gameplay, authorized image |
| Shake Me | APPROVED | [Listing](https://diwanegypt.com/product/shake-me-card-game/) | minimum players, maximum players, duration, difficulty, language, authorized image |
| Shitty Questions | APPROVED | [Listing](https://nilco-int.com/en/products/170-shitty-questions) | Arabic name, minimum players, maximum players, age, duration, difficulty, language, authorized image |
| Shut Up! | APPROVED | [Listing](https://nilco-int.com/en/products/171-shut-up) | Arabic name, brand, age, duration, difficulty, language, short description, gameplay, authorized image |
| Skrew | PENDING | [Listing](https://spikeskingdom.com/products/%D8%B3%D9%83%D8%B1%D9%88) | brand, price, minimum players, maximum players, age, duration, difficulty, language, authorized image |
| Skrew Sa7eb Sa7bo | PENDING | [Listing](https://diwanegypt.com/product/screw-sa7eb-sa7bo-travel/) | price, duration, difficulty, authorized image |
| Skrew Second Edition | PENDING | Not verified | brand, price, minimum players, maximum players, age, duration, difficulty, language, short description, gameplay, authorized image, source URL |
| Snakes and Ladders | APPROVED | [Listing](https://nilco-int.com/en/products/227-giant-snakes-and-ladders) | Arabic name, difficulty, language, gameplay, authorized image |
| Spin Circus | APPROVED | [Listing](https://nilco-int.com/en/products/173-spin-circus) | difficulty, language, authorized image |
| Splendor | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/splendor) | Arabic name, brand, difficulty, language, gameplay, authorized image |
| System | APPROVED | [Listing](https://diwanegypt.com/product/system-card-game/) | minimum players, maximum players, difficulty, language, authorized image |
| Taco 2 | APPROVED | [Listing](https://nilco-int.com/en/products/174-taco-2) | Arabic name, brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Taco Cat Goat Cheese Pizza | APPROVED | [Listing](https://nilco-int.com/en/products/31-taco) | Arabic name, minimum players, maximum players, age, duration, difficulty, language, authorized image |
| Te3rafni Wala | APPROVED | [Listing](https://2oolameme.com/products/te3rafni-wala) | difficulty, language, authorized image |
| The Playbook | APPROVED | [Listing](https://2oolameme.com/products/notebook) | minimum players, maximum players, age, duration, difficulty, language, authorized image |
| Tic Tac Toe | APPROVED | [Listing](https://www.ikea.com/eg/en/p/grejsimojs-board-game-tic-tac-toe-multicolour-50602032/) | Arabic name, minimum players, maximum players, age, duration, difficulty, language, short description, gameplay, authorized image |
| Ticket to Ride | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/ticket-to-ride-english) | Arabic name, difficulty, gameplay, authorized image |
| Trash | APPROVED | [Listing](https://nilco-int.com/en/products/350-trash-christmas-box) | Arabic name, brand, price, minimum players, maximum players, age, duration, difficulty, language, short description, gameplay, authorized image |
| Triominos | APPROVED | [Listing](https://nilco-int.com/en/products/346-nilco-triominos) | age, difficulty, language, gameplay, authorized image |
| Triple Cross | APPROVED | [Listing](https://nilco-int.com/index.php/en/products/345-triple-cross) | Arabic name, brand, difficulty, language, gameplay, authorized image |
| Twist and Turn | APPROVED | [Listing](https://nilco-int.com/en/products/240-twist-and-turn) | Arabic name, difficulty, language, gameplay, authorized image |
| Uly & Polly | APPROVED | [Listing](https://nilco-int.com/en/products/175-uly-amp-polly) | Arabic name, difficulty, language, authorized image |
| UNO All Wild | APPROVED | [Listing](https://www.bingo.eg/product/mattel-uno-all-wild-card-game-for-family-night-no-matching-colors-or-numbers-because-all-cards-are-wild/) | Arabic name, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| UNO Classic | APPROVED | [Listing](https://www.bingo.eg/product/mattel-uno-card-game-cdu24pcs/) | Arabic name, duration, difficulty, language, authorized image |
| UNO Deluxe | APPROVED | [Listing](https://www.bingo.eg/product/mattel-uno-deluxe/) | Arabic name, duration, difficulty, language, authorized image |
| UNO Express | APPROVED | [Listing](https://www.bingo.eg/product/mattel-uno-express-classic-card-game/) | Arabic name, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| UNO Flex | APPROVED | [Listing](https://www.bingo.eg/product/mattel-uno-flex-card-game-fun-games-for-family-and-game-nights/) | Arabic name, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| UNO Flip | APPROVED | [Listing](https://www.bingo.eg/product/mattel-uno-flip-card-game-with-double-sided-deck-for-families-game-nights/) | Arabic name, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| UNO Gold Edition | APPROVED | [Listing](https://www.bingo.eg/product/mattel-uno-card-game-gold-edition-for-kid-adult-family-nights-collectible-deck-with-foil-accents/) | Arabic name, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| UNO Harry Potter | APPROVED | [Listing](https://www.bingo.eg/product/mattel-uno-harry-potter-card-game-for-kids-adults-and-game-night-based-on-the-popular-series/) | Arabic name, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| UNO Junior | APPROVED | [Listing](https://www.bingo.eg/product/mattel-uno-junior-card-game-for-kids-with-simple-rules-animal-matching-for-2-4-players/) | Arabic name, age, duration, difficulty, language, gameplay, authorized image |
| UNO Show 'Em No Mercy | APPROVED | [Listing](https://www.bingo.eg/product/mattel-uno-show-em-no-mercy/) | Arabic name, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| UNO Zero | APPROVED | [Listing](https://www.bingo.eg/product/mattel-uno-zero-score-low-to-win-big/) | Arabic name, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Wala3a | APPROVED | [Listing](https://2oolameme.com/products/wala3a) | minimum players, maximum players, difficulty, language, authorized image |
| Which Belongs Where | APPROVED | [Listing](https://nilco-int.com/en/products/164-which-belongs-where) | difficulty, language, authorized image |
| Wingspan | APPROVED | [Listing](https://www.hobbycorneregypt.com/products/wingspan) | Arabic name, language, gameplay, authorized image |
| Yeegi Menno | APPROVED | [Listing](https://2oolameme.com/products/yeegi-menno) | difficulty, language, authorized image |
| Yu-Gi-Oh! | PENDING | [Listing](https://www.games2egypt.com/Product/37179/yu-gi-oh-trading-card-game) | brand, price, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |
| Zinta | APPROVED | [Listing](https://www.games2egypt.com/Product/41827/zinta-card-game-for-entertainment-102-cards) | brand, minimum players, maximum players, age, duration, difficulty, language, gameplay, authorized image |

## Files changed
- database_DDL.sql; database_DML.sql
- migrations/009_shared_market_catalog.sql
- catalog/migrate.py; catalog/seed.py; catalog/requested.json
- catalog/egypt_verified.json; catalog/international_verified.json; catalog/board_verified.json; catalog/kids_verified.json
- website/app.py
- website/templates/base.html; shop.html; macros.html; product.html; form.html; cart.html; wishlist.html
- website/templates/admin/dashboard.html; admin/table.html; supplier/portal.html
- website/static/main.css; main.js; images/game-night.jpg
- tests/catalog_integration.py; tests/catalog_restock.py
- start-updated-catalog.command; README.md; docs/catalog_import_report.md

## QA results
59 database-integrated assertions passed on a disposable schema; no test order was placed in the live database. The assertion suite includes:

- catalog landing
- catalog pagination
- English search exact source product
- Arabic search
- price range validation
- player, duration, age filter
- language and difficulty filter
- sort and availability
- active product detail
- pending detail inaccessible
- unique name and SKU
- no invented inventory
- login page customer
- sign in customer
- login page admin
- sign in admin
- login page supplier
- sign in supplier
- login page supplier
- sign in supplier
- customer cannot access admin
- supplier cannot access admin
- admin cannot use customer wishlist
- admin catalog and review filter
- admin charts
- admin brands
- admin inventory
- admin new product form
- market supplier sees assigned catalog
- other supplier cannot access imported item
- wishlist add
- wishlist persisted
- wishlist remove
- cannot buy out of stock
- cannot buy pending
- supplier stock separate
- store stock unchanged
- supplier submit product
- submission pending
- supplier duplicate rejected
- supplier cannot edit another assigned company
- admin edit submission form
- admin approve and publish
- published product visible
- admin archive
- archive removes public visibility
- existing game add to cart
- checkout page
- simulated checkout with promo
- checkout decrements real stock in test schema
- Admin requests replenishment
- Supplier sees assigned purchase order
- Other supplier cannot see request
- Unapproved receipt rejected
- Supplier approves order
- Approval does not alter store stock
- Admin receives delivery
- Receipt increments store stock exactly once
- Duplicate receipt rejected

## Live verification
- Customer home opened and rendered the 164 active approved products (141 new + 23 existing).
- Admin signed in; live dashboard showed 178 total and 13 pending review.
- Supplier signed in; demonstration supplier showed only its assigned 154 records.
- Responsive browser spot checks: all three portals showed no document-level horizontal overflow at the observed 555 px viewport; supplier also at 390, 768 and 1280 px. Full device-specific interaction regression across all screens remains outstanding.
- Live upgraded ports: Customer 5201, Admin 5202, Supplier 5203. The original 510x server processes were left untouched; use the updated launcher.

## Remaining work before commercial launch
- Verify exact edition, price, stock, supplier relationships and rights for each pending/missing data point.
- Upload licensed authentic packaging assets; administrator currently manages an authorized local image filename and fallback rather than a full media library.
- Validate all device-specific dropdown and interaction paths, plus full legacy regression, in addition to the passed catalog workflows.
- The local demo supplier must not be treated as a real trading partner. Change demo credentials and use production deployment controls before public release.
