# Changelog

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
