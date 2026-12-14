# Cooking Assistant

**For World of Warcraft: Forever.** A small window that tells you what to cook next to level Cooking from 1 to 300, where to get each recipe and ingredient, and what you still need to buy or fish.

## Features

- Detects your Cooking skill and shows the current step of the route: the dish, its range, and about how many crafts are left.
- Lists the ingredients for the rest of the step, with what you have in your bags and bank (green when you have enough, red when you don't).
- Tells you where to get each recipe: already known, or the vendor who sells it and their zone (only the vendors of your faction, plus neutral ones, are shown).
- "Where to get them": for each ingredient, the zones where you can fish it, the vendors who sell it, or the monsters that drop it.
- Reminds you to train the next rank when you reach it. For Expert, it tells you which book to buy and who sells it; for Artisan, which quest to do and where.
- Reminder that your Basic Campfire spell is enough to cook anywhere.
- Shopping list from your current skill to 300, with a progress bar per ingredient and a button to hide what you already have.
- **Auction House prices**: each missing material shows what it costs at the Auction House, with the total for the current step and for the whole shopping list. Prices come from your own Auction House searches, from Gold Rush when it is installed (full scans), or from Auctionator or TSM. The tooltip shows the price of one unit, where it comes from and how old it is. Materials sold by a merchant (threads, dyes, salt, flux, vials, spices...) are left out. Can be turned off in the settings.
- "For you" tab: for each bonus that matters to your class (for example Agility, Attack Power and Stamina for a Hunter), the best Well Fed dish you can eat at your level, with its ingredients and whether you already know the recipe, can learn it now, or need more skill. It tells you where to get the recipe (trainer, vendor and zone, monster with zone and level, quest), and when the best dish is still out of reach, the best one you can already make. A button shows every bonus (Spirit, Crit, Armor, Fishing...). Recipes only the other faction can get are left out.
- Opens by itself next to the Cooking window, and closes with it. You can turn this off in the settings.
- Recipe and item names come from the game, so they appear in your client's language. The interface is in English and French.
- Hover a recipe or an ingredient to see its tooltip.
- **Merchant's Favor**: the 6 recipes sold by the Azeroth Commerce Authority (Alliance) and Durotar Supply and Logistics (Horde) camps show their price in Merchant's Favor, the reputation they need (Friendly or Honored) and how to earn the Favor (fill Waylaid Crates and hand them in at the camp).
- **Camp tab**: the camp objects of the profession (Basic Campfire Kit (trainer), Journeyman Campfire Kit (blueprint from Lord Serpentis, Wailing Caverns, skill 90), Cookie's Feast (blueprint from Cookie, The Deadmines, skill 140), Expert Campfire Kit (blueprint from Slavecrusher Grox, skill 200) and Iron Oven (blueprint from Quartermaster Zigris, Lower Blackrock Spire, skill 300)), whether you know each one, and its materials. Below, every reputation your recipes ask for: your standing, how much you still need, and how to gain it (repeatable turn-ins with the items and how many, quests and zones). Recipes sold against a reputation also show how much you still need.

## Commands

- `/cka` or `/cuisine`: show or hide the window
- `/cka list` or `/cuisine courses`: open the shopping list tab
- **Prix à l'hôtel des ventes** : chaque composant qui manque affiche son prix à l'hôtel des ventes, avec le total pour l'étape en cours et pour toute la liste de courses. Les prix viennent de tes propres recherches à l'hôtel des ventes, de Gold Rush s'il est installé (relevés complets), ou d'Auctionator ou TSM. L'infobulle montre le prix d'une unité, d'où il vient et de quand il date. Les composants vendus par un marchand (fils, teintures, sel, flux, fioles, épices…) sont laissés de côté. Se désactive dans les réglages.
- `/cka food` or `/cuisine plats`: open the "For you" tab
- `/cka reset`: move the window back to its default position
- `/cka minimap` or `/cuisine minicarte`: show or hide the minimap button
- `/cka help` or `/cuisine aide`: list the commands

## Minimap button and settings

- A button sits around the minimap: left click opens or closes the window, right click opens the settings, and you can drag it around the minimap.
- Cooking Assistant has its own page in the game menu: Options > AddOns > Cooking Assistant. It has a checkbox for the minimap button and one for opening automatically next to the Cooking window.

## Notes

- The bank is only counted after you have opened it once in the session.
- The route follows Wowhead's WoW Forever Cooking leveling guide (November 2026). Craft counts are estimates: each craft does not always give a skill point.
- Dishes, bonuses and recipe sources come from Wowhead's WoW Forever database (November 2026). Known recipes are read from the Cooking window: open it once so the "For you" tab knows them.

## License

MIT. Made by Aipickk.

## Names in French

On a French client, the names of vendors, trainers, monsters, quests and containers are shown in French. They come from the French World of Warcraft Classic database of pfQuest (github.com/shagu/pfQuest, MIT license). Names that WoW Forever added since Classic come from Wowhead's French WoW Forever pages.

## Fonts

The window uses Fraunces and Inter, under the SIL Open Font License (license files in Media/Fonts).

---

# Assistant Cuisine

**Pour World of Warcraft: Forever.** Une petite fenêtre qui te dit quoi cuisiner pour monter la Cuisine de 1 à 300, où trouver chaque recette et chaque ingrédient, et ce qu'il te reste à acheter ou à pêcher.

## Fonctions

- Détecte ta compétence de Cuisine et affiche l'étape actuelle de la route : le plat, sa tranche et environ combien de préparations il reste.
- Liste les ingrédients pour finir l'étape, avec ce que tu as dans tes sacs et ta banque (en vert quand tu en as assez, en rouge sinon).
- Indique où obtenir chaque recette : déjà connue, ou chez quel vendeur et dans quelle zone (seuls les vendeurs de ta faction et les neutres sont affichés).
- « Où les trouver » : pour chaque ingrédient, les zones où le pêcher, les vendeurs qui le vendent ou les monstres sur lesquels il tombe.
- Te rappelle d'apprendre le rang suivant au bon moment. Pour Expert, il te dit quel livre acheter et chez qui ; pour Artisan, quelle quête faire et où.
- Rappel : ton sort Feu de camp suffit pour cuisiner n'importe où.
- Liste de courses de ta compétence actuelle jusqu'à 300, avec une barre de progression par ingrédient et un bouton pour masquer ce que tu as déjà.
- Onglet « Pour toi » : pour chaque bonus utile à ta classe (par exemple Agilité, puissance d'attaque et Endurance pour un Chasseur), le meilleur plat « Bien nourri » que tu peux manger à ton niveau, avec ses ingrédients et si tu connais déjà la recette, si tu peux l'apprendre maintenant ou s'il te faut plus de compétence. Il dit où trouver la recette (maître, vendeur et zone, monstre avec zone et niveau, quête) et, quand le meilleur plat est encore hors de portée, le meilleur que tu peux déjà faire. Un bouton affiche tous les bonus (Esprit, critique, armure, Pêche...). Les recettes réservées à l'autre faction ne sont pas proposées.
- S'ouvre tout seul à côté de la fenêtre de Cuisine et se ferme avec elle. Tu peux le désactiver dans les réglages.
- Les noms des recettes et des objets viennent du jeu, dans la langue de ton client. L'interface est en français et en anglais.
- Survole une recette ou un ingrédient pour voir son infobulle.
- **Faveur marchande** : les 6 recettes vendues par les camps de l'Autorité commerciale d'Azeroth (Alliance) et des Transports logistiques Durotar (Horde) indiquent leur prix en Faveurs marchandes, la réputation demandée (Amical ou Honoré) et comment gagner la Faveur (remplir des Caisses égarées et les rapporter au camp).
- **Onglet Camp** : les objets de camp du métier (Kit de feu de camp basique (maître), Kit de feu de camp de compagnon (plan sur le Seigneur Serpentis, Cavernes des Lamentations, compétence 90), Festin de Macaron (plan sur Macaron, Les Mortemines, compétence 140), Kit de feu de camp de spécialiste (plan sur Brise-esclave Grox, compétence 200) et Four en fer (plan sur l'Intendant Zigris, bas du pic Rochenoire, compétence 300)), si tu connais chacun, et ses composants. En dessous, chaque réputation que demandent tes recettes : où tu en es, combien il te manque et comment la gagner (objets à rendre en boucle et combien, quêtes et zones). Les recettes vendues contre une réputation indiquent aussi combien il te manque.

## Commandes

- `/cuisine` ou `/cka` : afficher ou cacher la fenêtre
- `/cuisine courses` ou `/cka list` : ouvrir l'onglet Courses
- `/cuisine plats` ou `/cka food` : ouvrir l'onglet « Pour toi »
- `/cuisine reset` : replacer la fenêtre à sa position de départ
- `/cuisine minicarte` ou `/cka minimap` : afficher ou cacher le bouton de la minicarte
- `/cuisine aide` ou `/cka help` : lister les commandes

## Bouton de la minicarte et réglages

- Un bouton se trouve autour de la minicarte : clic gauche pour ouvrir ou fermer la fenêtre, clic droit pour les réglages, et tu peux le faire glisser autour de la minicarte.
- Assistant Cuisine a sa page dans le menu du jeu : Options > AddOns > Assistant Cuisine. Elle contient une case pour le bouton de la minicarte et une pour l'ouverture automatique à côté de la fenêtre de Cuisine.

## Remarques

- La banque n'est comptée qu'après l'avoir ouverte une fois dans la session.
- La route suit le guide de montée de Cuisine de Wowhead pour WoW Forever (novembre 2026). Le nombre de préparations est une estimation : chaque préparation ne donne pas toujours un point.
- Les plats, leurs bonus et les sources des recettes viennent de la base de données Wowhead WoW Forever (novembre 2026). Les recettes connues sont lues dans la fenêtre de Cuisine : ouvre-la une fois pour que l'onglet « Pour toi » les connaisse.

## Licence

MIT. Créé par Aipickk.

## Noms en français

Sur un client français, les noms des vendeurs, des maîtres, des monstres, des quêtes et des coffres sont en français. Ils viennent de la base française de World of Warcraft Classic de pfQuest (github.com/shagu/pfQuest, licence MIT). Les noms que WoW Forever a ajoutés depuis Classic viennent des pages françaises WoW Forever de Wowhead.

## Polices

La fenêtre utilise Fraunces et Inter, sous licence SIL Open Font License (fichiers de licence dans Media/Fonts).
