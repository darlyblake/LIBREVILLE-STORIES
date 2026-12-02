# Schémas de circulation à établir — échangeurs de Libreville

Date de relevé documentaire : 1 décembre 2026  
Périmètre : uniquement les secteurs jouables validés de LIBREVILLE STORIES.  
Statut : dossier de préparation des graphes routiers ; aucune trajectoire non vérifiée n'est déclarée jouable.

## 1. Règles communes

Chaque site doit être construit comme plusieurs réseaux distincts, puis reliés uniquement aux endroits où une connexion réelle est confirmée :

- **Niveau supérieur** : chaussées du tablier et leurs approches.
- **Niveau inférieur** : voies transversales, voies de desserte et carrefours sous l'ouvrage.
- **Bretelles** : entrées, sorties, bifurcations et réinsertions, chacune avec son propre sens de circulation.
- **Réseau local** : rues et carrefours proches, sans les fusionner automatiquement avec l'ouvrage.
- **Piétons** : trottoirs, passerelles, escaliers et traversées séparés du graphe automobile.

Un tag OSM `layer=1` ou `bridge=yes` confirme un indice de niveau supérieur, pas la hauteur réelle. Un tronçon sans tag de pont ne prouve pas qu'il est au sol. Un tag `oneway=yes` est une indication de sens ; l'orientation réelle doit être contrôlée avant d'affecter les flèches de circulation.

## 2. Relevé par site

### A. PK5 — échangeur à branches multiples

**Références OSM**
- Emprise : `way/1435847292` — « Echangeur PK5 », polygone de viaduc.
- Chaussées supérieures : `way/95678532` et `way/514572570` — RN1, `bridge=yes`, `layer=1`, `oneway=yes`.

**Structure à représenter**
1. Liaison supérieure de la RN1.
2. Voies qui passent sous l'ouvrage.
3. Branches permettant les changements d'axe et les mouvements vers PK6 / la suite du corridor.
4. Connexions vers les rues et carrefours locaux, notamment le secteur d'Acasia lorsqu'ils sont effectivement raccordés.
5. Cheminements piétons séparés.

**À ne pas inventer :** le tracé exact, le nombre, le sens et le rayon des bretelles ne sont pas déduits des seuls objets OSM ci-dessus. Chaque mouvement doit être confirmé sur vue aérienne ou vidéo récente.

**État :** emprise et deux tronçons supérieurs identifiés ; graphe inférieur et bretelles à relever.

### B. Awendjé — pont et carrefour de surface à distinguer

**Références OSM**
- Tronçon supérieur : `way/171214591` — `bridge=viaduct`, `layer=1`, route secondaire à deux voies.
- Emprise : `way/1435825401` — « Pont Awendje », polygone avec tag inhabituel `bridge=aqueduct`.

**Structure à représenter**
1. Pont et chaussée supérieure.
2. Approches du pont.
3. Voies basses et leurs connexions.
4. Rond-point / carrefour voisin comme objet indépendant.
5. Cheminements piétons.

**À ne pas inventer :** le tag `aqueduct` n'est pas interprété comme preuve d'un aqueduc. La géométrie et le rôle du rond-point doivent être confirmés visuellement.

**État :** pont cartographié ; connexions basses et relation avec le giratoire à vérifier.

### C. IAI — axe principal supérieur et circulations basses

**Références OSM**
- `way/170924097` et `way/170924101` — deux tronçons trunk, `bridge=yes`, `layer=1`, `oneway=yes`, nommés « Echangeur IAI ».

**Structure à représenter**
1. Les deux chaussées supérieures, sans les fusionner en une seule ligne.
2. Les voies qui passent en contrebas.
3. Les approches et raccordements à chaque extrémité.
4. Les carrefours de surface voisins.
5. Les traversées piétonnes et zones sous ouvrage lorsqu'elles sont confirmées.

**État :** paire de tronçons supérieurs identifiée ; voies basses, bretelles et sens géographiques exacts à vérifier.

### D. Charbonnages — pont supérieur et réseau inférieur

**Références OSM**
- Emprise : `way/1443840888`.
- Chaussées supérieures : `way/1443840889` et `way/1443840890` — trunk, `bridge=yes`, `layer=1`, `oneway=yes`, nom « Echangeur des Charbonnages ».

**Structure à représenter**
1. Les deux flux du tablier supérieur.
2. Les voies sous le pont.
3. Les accès au réseau local.
4. Les zones piétonnes et occupations sous ouvrage uniquement si confirmées.
5. Les carrefours voisins en objets séparés.

**État :** emprise et paire supérieure identifiées ; graphe inférieur et raccordements à relever.

### E. Nzeng-Ayong — viaduc et desserte inférieure

**Références OSM**
- `way/169184393` et `way/169184394` — trunk, `layer=1`, `oneway=yes`, nom « Echangeur de Nzeng Ayong ».

**Structure à représenter**
1. Les deux flux du passage supérieur.
2. Le carrefour / les voies de desserte en contrebas.
3. Les raccordements vers les axes locaux.
4. Les talus, murs de soutènement et drainage comme éléments distincts du graphe routier.
5. Les traversées piétonnes séparées.

**Attention :** les petits ponts du bassin versant et les passerelles voisines ne doivent pas être automatiquement intégrés à l'échangeur principal.

**État :** tronçons supérieurs identifiés ; géométrie des voies basses et raccordements à confirmer.

### F. Cité de la Caisse — pont cartographiquement nommé

**Références OSM**
- `way/1395147722` — polygone `man_made=bridge`, `bridge=viaduct`, `layer=1`, nom « Pont de la Caisse ».
- `way/95678503` — petit tronçon routier `bridge=yes`, `layer=1`, route tertiary à deux voies, situé à proximité.

**Structure à représenter**
1. Emprise du pont.
2. Chaussée portée par le pont, à délimiter précisément.
3. Voies basses et carrefours sous-jacents.
4. Raccordements vers le réseau local.
5. Cheminements piétons.

**Précaution :** le petit tronçon `way/95678503` est un segment de pont distinct ; sa proximité ne prouve pas qu'il représente à lui seul toute la chaussée de la Cité de la Caisse.

**État :** nom du pont confirmé dans OSM ; correspondance exacte entre l'emprise, les voies supérieures et les connexions inférieures encore à vérifier sur imagerie.

### G. Cité de la Démocratie — viaduc et carrefour voisin

**Références OSM**
- `way/448337123` et `way/448836549` — deux tronçons tertiary, `bridge=viaduct`, `layer=1`, `oneway=yes`, nommés « Echangueur Cité de la démocratie ».

**Structure à représenter**
1. Les deux tronçons supérieurs et leurs approches.
2. Les voies qui passent sous l'ouvrage.
3. Les bretelles et connexions vers les rues adjacentes.
4. Le rond-point de la Démocratie voisin comme carrefour distinct.
5. Les cheminements piétons.

**État :** deux tronçons supérieurs identifiés ; voies inférieures et séparation exacte avec le rond-point à vérifier.

## 3. Contrôle des mouvements avant intégration dans le jeu

Pour chaque connexion candidate, le relevé doit contenir :

| Champ | Valeur attendue |
|---|---|
| Site | Un des sept sites ci-dessus |
| Origine | Tronçon / carrefour de départ identifié |
| Destination | Tronçon / carrefour d'arrivée identifié |
| Niveau origine / destination | Supérieur, inférieur ou surface |
| Mouvement | Tout droit, tourne-à-droite, tourne-à-gauche, entrée, sortie, réinsertion |
| Sens | Sens confirmé par imagerie / signalisation / données fiables |
| Preuve | Référence OSM, photo, vidéo, vue aérienne ou relevé |
| Confiance | Confirmé, probable ou à vérifier |
| Statut jeu | Bloqué tant que le mouvement n'est pas confirmé |

Ne pas créer de liaison automatique entre deux lignes uniquement parce qu'elles sont proches. Ne pas relier deux niveaux différents au même nœud. Les connexions au milieu d'un tronçon doivent être modélisées comme des jonctions explicites, après vérification.

## 4. Priorité de travail

1. **PK5** : relever les branches et mouvements vers PK6, puis les circulations basses.
2. **Cité de la Caisse et Cité de la Démocratie** : préciser les voies inférieures et les liens réels avec les axes voisins.
3. **Nzeng-Ayong** : séparer voies basses, desserte et petits ouvrages hydrauliques.
4. **Charbonnages et IAI** : compléter les réseaux inférieurs et les approches.
5. **Awendjé** : vérifier la relation pont / voies basses / rond-point.

## 5. Sources et limites

Les références principales sont conservées dans `docs/REPERAGE_VISUEL_ECHANGEURS_LIBREVILLE.md`. Les données OSM sont attribuées à OpenStreetMap contributors, licence ODbL 1.0.

Ce dossier est une spécification de relevé, pas une validation de toutes les trajectoires. Les axes supérieurs connus ne suffisent pas à produire un graphe de navigation complet. Les dimensions, altitudes, rayons, bretelles et états actuels nécessitent une confrontation avec vues aériennes récentes, photos, vidéos et, si possible, plans de voirie.

Aucune géométrie extérieure au périmètre jouable validé ne doit être ajoutée.
