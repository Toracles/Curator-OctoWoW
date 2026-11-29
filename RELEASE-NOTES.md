# Release notes

## English

### 0.6.0-alpha.6 — Collections, seasons and Vanilla interfaces

This prerelease includes all changes since published 0.5.1-alpha.3. Standalone ZIP for OctoWoW/Turtle WoW 1.18.1, WoW 1.12.1, Interface 11200, Lua 5.0; no previous installation required.

- Integrates verified official Curator 1.15.7: Paladin, Weapon and Winter Veil 1 cases, sixteen-case pallets, souvenirs, three talent trees and new interfaces. 239 Lua scripts and all 9,686 official media files, including 1,081 additions and 260 updates. Legendary/mythic entrances, corruption and Hallow’s End retained.
- Up to five parallel case openings, quick opening and accelerated 5/10/20 queues. Bonus cases no longer cause a queue to consume an extra case.
- Annual Paris-time availability: Hallow’s End displays, October 16 at 00:00 inclusive to October 29 at 05:00 exclusive; Winter Veil 1 acquisition, December 1 at 05:00 inclusive to January 2 at 05:00 exclusive. Owned stock and keys retain their usage rules. Other event schedules and card editions are unchanged.
- Fixes the minimap button in DragonflightUI-Reforged’s collector by preserving manager-owned anchors. Supports Vanilla/direct click arguments and MinimapButtonBag. Physical clicking confirmed in game.
- Separate parallel/queue control rows, accessible key purchase and close buttons, bounded/resized labels, readable native backgrounds and removal of the problematic modern winter gradient. User confirmed the corrected presentation in game. Pre-event text now matches December 1 acquisition.
- Preserves Vanilla portrait menus, 3D inspection/preview return, inn dialogue, old Octo gift codes, reward receipts, migrations and local saves. Inventory cache handles new events; progressive minimap preparation and coalesced paints remain. Deep inspection: left drag pans, right click flips, wheel zooms.

Install: exit the game and extract Curator into Interface/AddOns. Keep WTF saved variables. Optional SoftSpoken voices and bilingual gallery remain separate. Private creator admin is excluded from both repository and ZIP.

Validation: all 239 files compile in Lua 5.0; native mocked startup/UI/reward/save-migration/case/pallet/souvenir/queue scenarios; 34/34 adapted legacy blocks; targeted season, collector, label and cache tests. Packaging verifies TOC, source bytes, notices, media, CRC and integrity. Mocked tests are not FPS measurements. Not every effect or real two-client trade is verified in game.

Scope: verified 1.15.7 source, not the advertised 1.15.8 archive. Official app/site/Exchange and Battle.net infrastructure is not reproduced. Other servers’ exclusive catalogues and upstream-disabled features, including diamonds, stay disabled; OctoWoW albums remain.

### Screenshots

<table>
<tr>
<td width="50%" valign="top"><a href="https://raw.githubusercontent.com/Toracles/Curator-OctoWoW/63312b43b30a7e17b1067e3d24eb391ab06c7014/docs/release-0.6.0-alpha.6/weapon-case-classic.png"><img src="https://raw.githubusercontent.com/Toracles/Curator-OctoWoW/63312b43b30a7e17b1067e3d24eb391ab06c7014/docs/release-0.6.0-alpha.6/weapon-case-classic.png" width="960" alt="Weapon Case Classic"></a></td>
<td width="50%" valign="top"><a href="https://raw.githubusercontent.com/Toracles/Curator-OctoWoW/3a3bc6f0b0cb5d37785cdc43f3bbed4089c4f557/docs/release-0.6.0-alpha.6/winter-veil.png"><img src="https://raw.githubusercontent.com/Toracles/Curator-OctoWoW/3a3bc6f0b0cb5d37785cdc43f3bbed4089c4f557/docs/release-0.6.0-alpha.6/winter-veil.png" width="960" alt="Winter Veil"></a></td>
</tr>
</table>

*Weapon Case Classic (left) · Winter Veil (right).*

### 0.6.0-alpha.5 — local

Fixes the minimap button losing its anchor inside DragonflightUI-Reforged’s collector. The collector reparents the button and locks SetPoint; Curator’s delayed placement cleared its anchors without being able to restore them. Collected buttons now remain under their manager’s positioning, including MBB, with normal rim placement restored when released. Failure reproduced before the fix; native Lua 5.0 tests cover reparenting, locked SetPoint, 2/8-second timers, MBB and standalone restoration. Alpha.4 click-routing compatibility retained. Complete ZIP; saves and private admin preserved. User confirmed the click works after /reload and a ten-second wait.

### 0.6.0-alpha.4 — local

Minimap clicks accept explicit arguments and Vanilla globals. An explicit left click no longer reads a stale global right-click value. Explicitly enables the button/mouse while preserving the MinimapButtonBag wrapper. Native Lua 5.0 tests cover left/right clicks, conflicting arguments, bag forwarding and actual simulated opening/closing/reopening; five progressive-build scenarios pass. User reports /curator works while clicking has no effect; exact live-client cause is not yet confirmed. Complete ZIP; saves and private admin preserved.

### 0.6.0-alpha.3 — local

Winter Veil 1 case acquisition recurs annually from December 1 at 05:00 inclusive until January 2 at 05:00 exclusive, Paris time. Seasonal drops/natural rewards and bilingual help; other collections preserved. Existing cases, pallets, keys and trades retain their off-season use under the existing rules. Other event schedules and existing cards are unchanged. Native Lua 5.0 checks cover five seasons, year transitions and exact boundaries. Complete ZIP without private admin; in-game validation pending.

### 0.6.0-alpha.2 — local

Annual Hallow’s End display availability, October 16 at 00:00 inclusive through October 29 at 05:00 exclusive, Paris time. Reuses the quest calendar and daylight-saving rules. Shop listing, purchase and natural bonuses are gated; owned displays remain openable. Other event reward schedules and card editions are unchanged. Native Lua 5.0 checks cover six years and exact boundaries. Complete ZIP, private admin excluded; in-game validation pending.

### 0.6.0-alpha.1 — local

Three-way merge of official 1.15.7 with OctoWoW alpha.3 adaptations. Weapon and Winter Veil cases, sixteen-case pallets, souvenirs, three talent trees, new interfaces and up to five simultaneous case openings. Preserves accelerated 5/10/20 queues, minimap preparation, inventory cache, Vanilla models, optional SoftSpoken and local saves. Includes all 9,686 official media files: 1,081 added and 260 updated, including legendary/mythic entrances and seasonal appearances. Fixes inn dialogue, icons and 3D inspection. Deep inspection uses left drag to pan, right click to flip and the wheel to zoom. Private admin excluded. Official remote services are not ported; other servers’ exclusive catalogues stay disabled. Official documentation advertises 1.15.8; this integration uses the verified 1.15.7 archive. In-game verification pending; unpublished on GitHub.

### 0.5.1-alpha.3 — prerelease

Performance audit using a simulated 2,000-copy collection. Reuses the last filtered/sorted inventory with event/API invalidation; sales always recalculate. Redundant paints coalesced on the next frame, without delaying grants or trades. Cell appearance calculated once. Progressive hidden preparation after login pauses in combat. Saves, migrations, animations, EN/FR and integrity guards preserved. Private admin excluded. Simulated Lua measurements are not client latency/FPS measurements.

### 0.5.1-alpha.2 — local

First minimap construction spans multiple frames (album and inventory), with a cancellable opening notice and reuse on subsequent openings. Guild cards are created on demand. Inventory duplicates, filters and totals share one current copy list instead of three reconstructions; no persistent cache. Animations and saves preserved. Private admin excluded. Actual client improvement remains to be verified.

### 0.5.1-alpha.1 — local

Supports Vanilla player menu variants (frame/name and flat/nested visibility). Defers options without a client registry and offscreen case tile creation. Preserves animations and reward handling. In-game and real two-player trade verification pending.

### 0.5.0

Curator OctoWoW v0.5.0 bundles the addon, artwork, sounds and all fixes through alpha.38 in one ZIP. Use it for a fresh installation or an update on OctoWoW 1.18.1 with the WoW 1.12.1 client.

- Vanilla collection and 20 OctoWoW albums with 1,269 additional cards.
- Animated boosters with a free preview, an adjustable progress bar, card inspection with available 3D models, and case batches of 1, 5, 10 or 20.
- Mythic entrances, animated contracts, reduced prices, and catch-up rewards with confirmation and saved receipts that prevent duplicate credit.
- Card trades with portrait invitations and shared offer previews, native innkeeper menus, and panel rendering fixes.
- English and French interface. The optional bilingual illustrated gallery and SoftSpoken Mythic voice pack are separate downloads.

With the game closed, extract `Curator-OctoWoW-v0.5.0.zip` into `Interface/AddOns`. When updating, replace the `Curator` folder and keep `WTF` for your saves. Future releases, including alphas, will also ship a full ZIP with their fixes included.

[English README and requirements](https://github.com/Toracles/Curator-OctoWoW/blob/v0.5.0/README.md)

## Français

### 0.6.0-alpha.6 — Collections, saisons et interface Vanilla

Cette préversion rassemble les changements depuis la publication 0.5.1-alpha.3. ZIP autonome pour OctoWoW/Turtle WoW 1.18.1, client WoW 1.12.1, Interface 11200, Lua 5.0 : aucune ancienne installation requise.

- Intégration de la source officielle Curator 1.15.7 : caisses Paladin, Armes et Voile d’hiver 1, palettes de 16 caisses, souvenirs, trois arbres de talents et nouvelles interfaces. 239 scripts Lua et 9 686 médias officiels, dont 1 081 nouveaux et 260 actualisés ; entrées légendaires/mythiques, corruption et Sanssaint conservées.
- Ouvertures parallèles jusqu’à cinq caisses, option rapide et lots accélérés 5/10/20 préservés. Compteur de lots corrigé lorsqu’une ouverture attribue une caisse bonus : cinq ouvertures restent cinq ouvertures.
- Disponibilité annuelle du display Sanssaint : 16 octobre à 0 h inclus -> 29 octobre à 5 h exclu, heure de Paris. Obtention annuelle de Voile d’hiver 1 : 1er décembre à 5 h inclus -> 2 janvier à 5 h exclu. Stocks déjà possédés et clés conservent leurs règles d’usage. Les autres calendriers et éditions des cartes ne changent pas.
- Correctif du bouton minimap avec DragonflightUI-Reforged : Curator ne détruit plus les ancrages du collecteur lors des repositionnements différés. Compatibilité de clics Vanilla/directs et MinimapButtonBag conservée. Clic physique confirmé en jeu.
- Interface : commandes parallèles et lots sur deux lignes distinctes, achat de clés et fermeture accessibles ; libellés contenus dans les boutons et taille adaptée ; fonds natifs plus lisibles, retrait du dégradé moderne produisant un rectangle sombre dans le panneau hiver. Affichage confirmé corrigé en jeu. Texte avant l’événement aligné sur les drops à partir du 1er décembre.
- Menus portrait Vanilla, inspection 3D/retour des aperçus, dialogues d’auberge, anciens codes cadeaux Octo, reçus, migrations et sauvegardes locales préservés. Cache inventaire adapté aux nouvelles notifications ; préparation progressive de la minimap et rafraîchissements regroupés conservés. En inspection approfondie : gauche déplace, droite retourne, molette zoome.

Installation : quitter le jeu, extraire le dossier Curator du ZIP complet dans Interface/AddOns. Conserver les sauvegardes WTF. Le pack de voix SoftSpoken et la galerie bilingue restent facultatifs et séparés. Aucun module admin privé dans le dépôt ou le ZIP.

Vérifications : 239/239 compilations Lua 5.0 ; scénarios natifs simulés de démarrage, interfaces, récompenses, migration synthétique, caisses/palettes/souvenirs et lots ; 34/34 blocs de régression adaptés ; tests ciblés des saisons, du collecteur, des libellés et du cache. ZIP : TOC, sources, notices, médias, CRC et intégrité contrôlés. Les tests simulés ne mesurent pas les FPS du client. Tous les effets et les échanges réels à deux clients restent à vérifier.

Périmètre : base 1.15.7 vérifiée, pas l’archive 1.15.8 annoncée sur le site. Services officiels app/site/Exchange et Battle.net non reproduits ; catalogues exclusifs d’autres serveurs et fonctions désactivées par la source, notamment les diamants, restent désactivés. Albums OctoWoW conservés.

Captures ci-dessus : caisse d’armes classique à gauche, Voile d’hiver à droite.

### 0.6.0-alpha.5 — locale

Corrige la perte d’ancrage du bouton minimap dans le collecteur DragonflightUI-Reforged. Ce collecteur change le parent du bouton et verrouille SetPoint ; les repositionnements différés de Curator vidaient ses ancrages sans pouvoir en remettre. Curator laisse désormais les boutons collectés à leur gestionnaire, y compris MBB ; le placement habituel reprend si le bouton revient sur la minimap. Régression reproduite avant correction et testée en Lua 5.0 après : parent différent, SetPoint verrouillé, délais 2/8 secondes, MBB et retour au placement autonome. Correctif de routage alpha.4 conservé. ZIP complet, sauvegardes et admin privé préservés ; clic confirmé par l’utilisateur après /reload et dix secondes d’attente.

### 0.6.0-alpha.4 — locale

Routage du clic minimap compatible avec arguments directs et variables Vanilla. Un clic gauche explicite ne peut plus être remplacé par une ancienne valeur globale de clic droit. Activation explicite du bouton et de la souris ; wrapper MinimapButtonBag conservé. Tests natifs Lua 5.0 : clics gauche/droit, arguments contradictoires, wrapper et ouverture/fermeture/réouverture de l’interface ; cinq scénarios de préparation minimap réussis. Rapport utilisateur : /curator fonctionne mais clic sans effet ; cause exacte dans le client non confirmée à ce stade. ZIP complet, sauvegardes et admin privé préservés.

### 0.6.0-alpha.3 — locale

Obtention de la caisse Voile d’hiver 1 récurrente chaque année du 1er décembre à 5 h inclus au 2 janvier à 5 h exclu, heure de Paris. Drops et récompenses naturelles saisonniers, aide bilingue, autres collections préservées. Caisses, palettes, clés et échanges déjà possédés restent utilisables hors saison selon leurs règles existantes. Le calendrier du reste de l’événement et les cartes existantes ne changent pas. Tests Lua 5.0 sur cinq saisons, passage d’année et bornes exactes. ZIP complet, aucun admin privé ; validation en jeu restante.

### 0.6.0-alpha.2 — locale

Disponibilité annuelle du display de la Sanssaint, du 16 octobre à 0 h inclus au 29 octobre à 5 h exclu, heure de Paris. Réutilise le calendrier des quêtes et ses changements d’heure. Contrôle appliqué à la boutique, à l’achat et aux bonus naturels ; les displays déjà possédés restent ouvrables. Le calendrier des autres récompenses de l’événement et l’édition des cartes ne changent pas. Test natif Lua 5.0 sur six années et les bornes exactes. ZIP complet, admin privé exclu ; validation en jeu restante.

### 0.6.0-alpha.1 — locale

Fusion de la source officielle 1.15.7 avec les adaptations OctoWoW alpha.3. Caisses Armes et Voile d’hiver, palettes de 16 caisses, souvenirs, trois arbres de talents, nouvelles interfaces et ouvertures simultanées jusqu’à cinq caisses. Lots accélérés 5/10/20, préparation minimap, cache inventaire, modèles Vanilla, SoftSpoken facultatif et sauvegardes locales conservés. Les 9 686 médias officiels sont inclus, dont 1 081 nouveaux et 260 modifiés ; entrées légendaires/mythiques et apparences saisonnières incluses. Correctifs du dialogue d’auberge, des icônes et de l’inspection 3D. En inspection approfondie, clic gauche pour déplacer, clic droit pour retourner, molette pour zoomer. Admin privé exclu. Services officiels distants non portés ; catalogues exclusifs à d’autres serveurs non activés. La documentation officielle annonce 1.15.8, mais cette intégration utilise l’archive vérifiée 1.15.7. Validation en jeu restante ; aucune publication GitHub.

### 0.5.1-alpha.3 — préversion

Audit de performance avec collection simulée de 2 000 exemplaires. Réutilisation du dernier inventaire filtré/trié avec invalidation sur les événements et fonctions de mutation ; recomptage systématique conservé pour les ventes. Rafraîchissements visuels redondants regroupés à l’image suivante, sans différer les attributions ni échanges. Apparence d’une cellule calculée une fois. Préparation progressive cachée après connexion, en pause en combat. Sauvegardes, migrations, animations, EN/FR et contrôles d’intégrité conservés. Admin privé exclu. Les mesures Lua simulées ne sont pas des mesures de latence/FPS du client.

### 0.5.1-alpha.2 — locale

Première construction via minimap répartie sur plusieurs images (album et inventaire), indication d’ouverture annulable, réutilisation à la réouverture. Les cartes de guilde sont construites à la demande. Les doublons, filtres et totaux d’inventaire partagent une seule liste courante des exemplaires au lieu de trois reconstructions ; aucun cache persistant. Animations et sauvegardes conservées. Module admin privé exclu. Gain réel à confirmer dans le client.

### 0.5.1-alpha.1 — locale

Corrige les variantes de menus joueur Vanilla (objet/nom et visibilité plate/imbriquée). Diffère les options sans registre client et la création des vignettes de caisses hors écran. Animations et attribution des récompenses conservées. Validation en jeu et échange réel à deux joueurs à effectuer.

### 0.5.0

Curator OctoWoW v0.5.0 réunit l’addon, ses illustrations, ses sons et tous les correctifs jusqu’à alpha.38 dans un seul ZIP. Il sert à la fois pour une première installation et pour une mise à jour sur OctoWoW 1.18.1 avec le client WoW 1.12.1.

- Collection Vanilla et 20 albums OctoWoW avec 1 269 cartes supplémentaires.
- Boosters animés avec aperçu gratuit, barre ajustable, inspection avec modèles 3D disponibles et caisses ouvrables par lots de 1, 5, 10 ou 20.
- Entrées Mythic, contrats animés, prix réduits, récompenses rétroactives avec confirmation et registre anti-doublons.
- Échange de cartes avec invitation depuis le portrait et aperçu des offres, dialogue natif de l’aubergiste et correctifs d’affichage des panneaux.
- Interface en anglais et en français. Galerie illustrée bilingue et pack SoftSpoken pour les entrées Mythic disponibles séparément.

Jeu fermé, extrais `Curator-OctoWoW-v0.5.0.zip` dans `Interface/AddOns`. Pour une mise à jour, remplace le dossier `Curator` et conserve le dossier `WTF` pour tes sauvegardes. Les prochaines versions, y compris les alphas, fourniront également un ZIP complet avec leurs correctifs intégrés.

[README français et prérequis](https://github.com/Toracles/Curator-OctoWoW/blob/v0.5.0/README.fr.md)
