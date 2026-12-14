# Changelog

## 1.5.0

English:
- New: Auction House prices of the materials (idea from a player). Each missing material shows what it costs, with the total for the current step and for the whole shopping list.
- Prices come from your own Auction House searches, from Gold Rush when it is installed, or from Auctionator or TSM. The tooltip shows the price of one unit, its source and its age. Materials sold by a merchant are left out.
- New setting to hide the prices.
- Fix: some texts of the window could still stay empty at the first opening. The fonts are now redrawn each time the window opens.

Français :
- Nouveau : prix des composants à l'hôtel des ventes (idée d'un joueur). Chaque composant qui manque affiche son coût, avec le total pour l'étape en cours et pour toute la liste de courses.
- Les prix viennent de tes recherches à l'hôtel des ventes, de Gold Rush s'il est installé, ou d'Auctionator ou TSM. L'infobulle montre le prix d'une unité, sa source et son âge. Les composants vendus par un marchand sont laissés de côté.
- Nouveau réglage pour masquer les prix.
- Correction : certains textes de la fenêtre pouvaient encore rester vides à la première ouverture. Les polices sont maintenant redessinées à chaque ouverture de la fenêtre.

## 1.4.2

- Fix: some texts of the window still stayed empty the first time it opened after launching the game. The window now switches its texts to the game's font for an instant and back to its own font, which makes the game draw them (tested in game).
- Fix: the "Camp objects" and "Reputations" titles of the Camp tab now show.

## 1.4.1

- Fix: the first time you opened the window after logging in, some of its texts could stay empty until a /reload. The window's fonts now load as soon as you log in, and its texts are written again once the fonts are ready.

## 1.4.0

- New **Camp** tab: the camp objects of the profession, whether you know each one, where to learn it and its materials: Basic Campfire Kit (trainer), Journeyman Campfire Kit (blueprint from Lord Serpentis, Wailing Caverns, skill 90), Cookie's Feast (blueprint from Cookie, The Deadmines, skill 140), Expert Campfire Kit (blueprint from Slavecrusher Grox, skill 200) and Iron Oven (blueprint from Quartermaster Zigris, Lower Blackrock Spire, skill 300).
- Reputations in the Camp tab: every reputation your recipes ask for, your standing, how much you still need for the highest standing asked, and how to gain it (repeatable turn-ins with the items and how many, quests and zones).
- Recipes sold against a reputation now show how much reputation you still need, or "reached".
- The reputation each reputation recipe asks for (Timbermaw Hold, Argent Dawn, Thorium Brotherhood, Zandalar Tribe, Cenarion Circle, Nightclaw Druids, Earthen Ring, Kirin Tor, Barkskin Burrow) is now shown, from Wowhead's WoW Forever database.
- Shorter tab names (Step, Shopping) so the four tabs fit.

## 1.3.1

- Merchant's Favor help updated for the 8 December 2026 hotfixes: the new one-time camp quests "You're Hired!" (3 more crates: 25 Favor, 3000 reputation) and "Special Deliveries" (3 Craftsman's Writs: 30 Favor, 4000 reputation), and Craftsman's Writs, now one-time quests worth 175 / 225 / 300 reputation and up to 1g / 2g 50s / 6g (Journeyman / Expert / Artisan; Expert from level 20, Artisan from level 35).

## 1.3.0

- Merchant's Favor: the recipes sold by the Azeroth Commerce Authority and Durotar Supply and Logistics camps now show their price in Merchant's Favor and the reputation they need (Friendly or Honored), with how to earn the Favor.

## 1.2.4

- French client: the names WoW Forever added since Classic (vendors, trainers, monsters and quests) are now in French too, from Wowhead's French WoW Forever pages.

## 1.2.3

- French client: the names of vendors, trainers, monsters, quests and containers are now in French ("Naal Cours-la-Brume", "Condor redoutable"). Names WoW Forever added since Classic stay in English for now.
- French: the Artisan quest is now called by its French name, "Surprise de palourdes" from Dirge Hachillico.

## 1.2.2

- "For you" tab: the parts of a recipe line are separated by " · " (the dash was stuck to the word before it).
- Step tab: "To get: Recipe: ..." instead of "Recipe to get: Recipe: ...".
- The skill bar text now has a soft shadow instead of a thick outline: cleaner and still readable over the filled bar.
- The window now sits above the game's unit frames and other buttons, which no longer show through it.
- Shopping list: the "Hide ready" button is hidden while the profession isn't learned.

## 1.2.1

- "For you" tab: the recipe lines read cleanly ("Cooking 75 needed – Recipe: ... – On the monsters: ...") instead of mixing colons and full stops.
- The note under the "For you" list is shorter and no longer runs into the border.
- French: numbers and their % sign stay on the same line.
- Zone names no longer show the English name in brackets after the French one ("Gangrebois (Felwood)"), and Thunder Bluff is written in French on a French client.
- The skill bar text is outlined, so it stays readable over the filled part of the bar.
- Shorter source line at the bottom of the window, so it no longer runs into the border.
- Counts now read "3 / 20" in French, with no more "1 objets".

## 1.2.0

- New look, "Spices": warm paprika red with a saffron-to-chili band, so the window can be recognised at a glance.
- New fonts: Fraunces for titles and Inter for text (SIL Open Font License, in Media\Fonts). If the game can't load them, it keeps its own font.

## 1.1.2

- Fix: closing the profession window no longer brings back a window it had hidden on another profession tab. Closing the profession window now closes the assistants with it, including one you had opened with the minimap button.

## 1.1.1

- Fix: a window opened with the minimap button no longer stays on screen when the profession window shows another profession, so the assistants no longer stack. It comes back on its own profession tab, and when the profession window closes.

## 1.1.0

- New "For you" tab: the best Well Fed dish for your level for each bonus that matters to your class, with its ingredients, whether you know the recipe, and where to get it (trainer, vendor, monster, quest). When the best dish is out of reach, it also shows the best one you can already make. "All bonuses" shows every bonus.
- 122 dishes of WoW Forever, with their bonus and required level, from Wowhead (November 2026). Recipes only the other faction can get are left out.
- Known recipes are now read from the Cooking window and remembered for each character.
- New command: `/cka food` (`/cuisine plats`).

## 1.0.4

- Fix: item names no longer stay on "Loading..." for items your character has never seen. The addon now also listens to the game's other item-data event and retries by itself for a few seconds.

## 1.0.3

- Fix: once you have moved the window, it now opens where you left it, also when it opens by itself with the profession window or when you switch profession tabs. `/cka reset` puts it back next to the profession window.

## 1.0.2

- Fix: when you switch profession with the tabs of the profession window, the window now follows: it opens for Cooking and closes for any other profession, so the assistants no longer stack on top of each other.
- Fix: the shopping list no longer says "Nothing left" when the profession is not learned yet.

## 1.0.1

- Fix: Cooking is now found on every client. The addon checked only the first two professions given by the game, while Cooking comes after them; it now checks every profession, then the skill list.

## 1.0.0

- First release for WoW Forever (interface 16001).
- Cooking route from 1 to 300, from Wowhead's leveling guide (November 2026).
- Current step, crafts left and ingredients with bag and bank counts.
- Where to get each recipe (vendor and zone, for your faction) and each ingredient (fishing zones, vendors, monsters).
- Next rank reminder, with the Expert book and its vendor, and the Artisan quest.
- Shopping list from your skill to 300.
- Opens automatically next to the Cooking window (can be turned off).
- Minimap button and settings page in Options > AddOns.
- English and French.

---

# Journal des modifications

## 1.2.2

- Onglet « Pour toi » : les parties d'une ligne de recette sont séparées par « · » (le tiret était collé au mot d'avant).
- Onglet Étape : « À obtenir : Recette : ... » au lieu de « Recette à obtenir : Recette : ... ».
- Le texte de la barre de compétence a maintenant une ombre légère au lieu d'un contour épais : plus net, toujours lisible sur la barre remplie.
- La fenêtre passe au-dessus des cadres de personnage du jeu et des autres boutons, qui ne s'affichent plus par-dessus.
- Liste de courses : le bouton « Masquer réunis » est caché tant que le métier n'est pas appris.

## 1.2.1

- Onglet « Pour toi » : les lignes de recette se lisent proprement (« Cuisine 75 requise – Recette : ... – Sur les monstres : ... ») au lieu de mélanger deux-points et points.
- La note sous la liste « Pour toi » est plus courte et ne déborde plus sur la bordure.
- Les nombres et leur signe % restent sur la même ligne.
- Les noms de zone n'affichent plus le nom anglais entre parenthèses (« Gangrebois (Felwood) »), et Thunder Bluff s'écrit Les Pitons-du-Tonnerre sur un client français.
- Le texte de la barre de compétence est entouré d'un contour : il reste lisible sur la partie remplie de la barre.
- Ligne de source plus courte en bas de la fenêtre : elle ne déborde plus sur la bordure.
- Les compteurs s'écrivent « 3 / 20 » : plus de « 1 objets ».

## 1.2.0

- Nouvelle apparence, « Épices » : rouge paprika chaud avec un bandeau du safran au piment, pour reconnaître la fenêtre au premier coup d'œil.
- Nouvelles polices : Fraunces pour les titres et Inter pour le texte (licence SIL Open Font License, dans Media\Fonts). Si le jeu ne peut pas les charger, il garde sa propre police.

## 1.1.2

- Correction : fermer la fenêtre de métier ne fait plus réapparaître une fenêtre qu'elle avait cachée sur l'onglet d'un autre métier. Fermer la fenêtre de métier ferme maintenant les assistants avec elle, même celui que tu avais ouvert avec le bouton de la minicarte.

## 1.1.1

- Correction : une fenêtre ouverte avec le bouton de la minicarte ne reste plus à l'écran quand la fenêtre de métier affiche un autre métier, les assistants ne s'empilent plus. Elle revient sur l'onglet de son métier, et quand la fenêtre de métier se ferme.

## 1.1.0

- Nouvel onglet « Pour toi » : le meilleur plat « Bien nourri » pour ton niveau pour chaque bonus utile à ta classe, avec ses ingrédients, si tu connais la recette et où la trouver (maître, vendeur, monstre, quête). Quand le meilleur plat est hors de portée, il montre aussi le meilleur que tu peux déjà faire. « Tous les bonus » affiche tous les bonus.
- Les 122 plats de WoW Forever, avec leur bonus et leur niveau requis, d'après Wowhead (novembre 2026). Les recettes réservées à l'autre faction ne sont pas proposées.
- Les recettes connues sont maintenant lues dans la fenêtre de Cuisine et retenues pour chaque personnage.
- Nouvelle commande : `/cuisine plats` (`/cka food`).

## 1.0.4

- Correction : les noms d'objets ne restent plus bloqués sur « Chargement... » pour les objets que ton personnage n'a jamais vus. L'addon écoute maintenant aussi l'autre événement du jeu qui annonce les données d'objet, et réessaie tout seul pendant quelques secondes.

## 1.0.3

- Correction : une fois que tu as déplacé la fenêtre, elle s'ouvre maintenant là où tu l'as laissée, aussi quand elle s'ouvre toute seule avec la fenêtre de métier ou quand tu changes d'onglet de métier. `/cuisine reset` la remet à côté de la fenêtre de métier.

## 1.0.2

- Correction : quand tu changes de métier avec les onglets de la fenêtre de métier, la fenêtre suit maintenant : elle s'ouvre pour la Cuisine et se ferme pour tout autre métier, les assistants ne s'empilent plus les uns sur les autres.
- Correction : la liste de courses n'affiche plus « Plus rien » quand le métier n'est pas encore appris.

## 1.0.1

- Correction : la Cuisine est maintenant trouvée sur tous les clients. L'addon ne regardait que les deux premiers métiers donnés par le jeu, alors que la Cuisine vient après ; il regarde maintenant tous les métiers, puis la liste des compétences.

## 1.0.0

- Première version pour WoW Forever (interface 16001).
- Route de Cuisine de 1 à 300, d'après le guide de montée de Wowhead (novembre 2026).
- Étape actuelle, préparations restantes et ingrédients avec le compte des sacs et de la banque.
- Où obtenir chaque recette (vendeur et zone, pour ta faction) et chaque ingrédient (zones de pêche, vendeurs, monstres).
- Rappel du rang suivant, avec le livre Expert et son vendeur, et la quête Artisan.
- Liste de courses de ta compétence jusqu'à 300.
- S'ouvre automatiquement à côté de la fenêtre de Cuisine (désactivable).
- Bouton de la minicarte et page de réglages dans Options > AddOns.
- Français et anglais.
