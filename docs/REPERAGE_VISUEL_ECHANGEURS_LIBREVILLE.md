# Repérage visuel des ponts et échangeurs de Libreville

Date du repérage : 1 décembre 2026  
Périmètre : secteurs jouables validés du projet LIBREVILLE STORIES.  
Statut : dossier de référence documentaire ; aucune reconstruction 3D n'est déclarée terminée.

## 1. Objectif

Distinguer les carrefours au même niveau des ouvrages où les circulations se croisent à des altitudes différentes. Pour chaque ouvrage, le jeu devra pouvoir représenter séparément :
- la chaussée supérieure et son tablier ;
- la chaussée inférieure et les voies qui passent sous l'ouvrage ;
- les bretelles et voies de raccordement ;
- les piles, culées, murs de soutènement et talus ;
- les trottoirs, escaliers et cheminements piétons ;
- les zones libres sous le tablier (commerces, stationnement, traversées), uniquement lorsqu'elles sont confirmées par les références.

## 2. Terminologie de travail

- **Pont routier / passage supérieur** : une chaussée franchit un obstacle ou une autre voie en passant au-dessus.
- **Passage inférieur** : une chaussée passe sous une autre infrastructure.
- **Échangeur** : ensemble organisé de voies et de bretelles permettant des mouvements entre axes à des niveaux différents.
- **Carrefour à niveau** : voies qui se rejoignent au même niveau, même si elles sont proches d'un pont.

Un même site peut comprendre un échangeur, un rond-point à niveau et des voies de desserte. Ne pas les fusionner en un seul objet 3D.

## 3. Sites à prendre en charge

| Site | Référence cartographique OSM | Lecture provisoire | Vérification à effectuer |
|---|---|---|---|
| Échangeur de la Cité de la Démocratie | ways 448337123 et 448836549 ; repère approx. 0.4255 N, 9.4560 E | Deux axes OSM déclarés en viaduc. Le dossier de travaux décrit la circulation « sous l'échangeur ». | Confirmer l'axe supérieur, les voies inférieures et les bretelles ; ne pas confondre avec le rond-point de la Démocratie voisin. |
| Cité de la Caisse / Pont de la Caisse | way 1395147722 ; repère approx. 0.41447 N, 9.46781 E | L'emprise polygonale OSM porte explicitement le nom « Pont de la Caisse » et les tags bridge=viaduct / layer=1. L'identification cartographique du pont est confirmée ; la correspondance de toutes les voies et bretelles reste à vérifier. | Délimiter la chaussée portée, les voies inférieures et les accès sur vue aérienne ; ne pas assimiler le petit tronçon way 95678503 à l'ensemble de l'ouvrage. |
| Échangeur IAI | ways 170924097 et 170924101 ; repère approx. 0.3709 N, 9.4761 E | Deux axes routiers OSM portant bridge=yes et layer=1 ; appelé échangeur dans la presse et les documents de voirie. | Examiner la longueur réelle du tablier, les raccordements, les voies basses, les glissières et les fossés/caniveaux. Les longues géométries OSM ne sont pas la longueur certifiée du tablier. |
| Échangeur des Charbonnages | ways 1443840889 et 1443840890 ; repère approx. 0.4365 N, 9.4409 E | Deux axes OSM de type trunk, bridge=yes. Images et reportages montrent la voie supérieure et l'espace sous le pont. | Décrire le tablier, les appuis, les voies qui passent dessous, les zones piétonnes et les occupations sous ouvrage ; garder les carrefours voisins séparés. |
| Échangeur de Nzeng-Ayong | ways 169184393 et 169184394 ; repère approx. 0.4212 N, 9.4658 E | Deux axes OSM portant bridge=viaduct/yes ; sources de presse décrivent un pont/échangeur et une voie de desserte. | Relever les approches, talus, soutènements, chaussées haute et basse, et le raccordement vers PK5 / Cité de la Démocratie. Les talus et ravines exigent une référence altimétrique plus fine que le SRTM 30 m. |
| Échangeur PK5 | emprise OSM way 1435847292 ; repère approx. 0.4079 N, 9.4691 E | Emprise polygonale OSM de viaduc ; la documentation de voirie distingue des interventions sur et sous le pont. | Distinguer tablier, chaussées basses, bretelles et carrefours d'Acasia ; ne pas fusionner les candidats du rond-point ou des rues adjacentes. |
| Awendjé | emprise OSM way 1435825401 ; repère approx. 0.3864 N, 9.4747 E | Emprise polygonale OSM avec tag inhabituel bridge=aqueduct ; le nom « pont d'Awendjé » est employé dans des documents. | Vérifier le tag inhabituel ; séparer le pont, les approches et le rond-point à niveau. Ne pas interpréter le tag aqueduct comme preuve d'un aqueduc. |

Les coordonnées sont des repères approximatifs provenant des géométries OSM, pas des points topographiques de construction. Les identifiants OSM sont des clés de rapprochement et peuvent être modifiés dans les données amont.

## 4. Sources visuelles et documentaires consultées

1. **Appel d'offres / dossier de travaux publics (PDF)** : les zones d'intervention distinguent explicitement des passages « sous le pont » et « sur le pont » pour Charbonnages, Démocratie, Nzeng-Ayong, PK5 et IAI ; le même document cite Awendjé.  
   https://www.lejmp.ga/public/file_dossier/676143ae94db7.pdf

2. **Charbonnages — reportage vidéo Dailymotion** : image de la circulation sur la voie supérieure et séparateurs routiers.  
   https://www.dailymotion.com/video/x8jxyko

3. **Charbonnages — L'Union, 11 mars 2021** : reportage et photographie de l'espace sous l'échangeur, avec passages piétons et occupations commerciales.  
   https://lunion-archives.org/web.11/dmdocuments/N13571-11-03-2021-006.pdf

4. **Nzeng-Ayong — GabonReview, 20 avril 2025** : photographie et article décrivant le pont/échangeur et un désordre sur la chaussée supérieure.  
   https://www.gabonreview.com/echangeur-de-nzeng-ayong-quand-letat-joue-a-la-roulette-russe-avec-la-vie-des-usagers/

5. **Nzeng-Ayong — Medias241, 29 avril 2022** : fermeture d'une voie de desserte entre PK5 et l'échangeur de la Cité de la Démocratie ; le reportage décrit le risque de glissement de talus lorsque des camions circulent en haut.  
   https://medias241.ga/nzeng-ayong-le-ministere-des-tp-ferme-la-circulation-sur-une-partie-de-lechangeur/

6. **Cité de la Caisse — Gabon Media Time, 22 novembre 2025** : l'échangeur de la Cité de la Caisse est cité parmi les ouvrages concernés par des travaux de voirie.  
   https://gabonmediatime.com/gabon-cure-de-jouvence-dans-le-grand-libreville/

7. **Réseau routier — L'Union, 9 juillet 2024** : mentionne les échangeurs de Nzeng-Ayong et Charbonnages et les difficultés d'évacuation des eaux autour de IAI.  
   https://www.union.sonapresse.com/fr/domaine-public-routier-libere-les-trottoirs

8. **Nzeng-Ayong — communiqué UE / EEAS, 9 novembre 2021** : décrit un bassin versant, un canal de 2,3 km depuis l'échangeur, cinq ponts et quatre passerelles piétonnes. Cette source aide à distinguer l'échangeur principal des petits ouvrages du bassin versant.  
   https://www.eeas.europa.eu/delegations/gabon/communique-de-presse-le-bassin-versant-de-nzeng-ayong-am%C3%A9nag%C3%A9-et-livr%C3%A9-aux-populations-riveraines_und_en

9. **Panneau routier photographié près du secteur** : mentionne notamment « Échangeur Démocratie », « Échangeur Charbonnages » et « Rond-point Sablières ».  
   https://pulitzercenter.org/stories/mangroves-peril-libreville-faces-increased-risk-flooding-french

## 5. Règles de production 3D

- Ne pas convertir automatiquement les lignes OSM en ponts surélevés : OSM n'apporte pas la cote du tablier ni les hauteurs libres.
- Créer des axes routiers distincts par niveau (par exemple niveau 0 et niveau +1) après vérification.
- Reconstituer séparément tablier, rampes, piliers, culées, murs de soutènement et voies basses.
- Conserver les carrefours de surface comme objets séparés, même s'ils sont sous ou à côté d'un échangeur.
- Les vues de presse sont des références visuelles partielles, parfois anciennes ; elles ne remplacent pas un relevé actuel ni des plans d'exécution.
- Ne pas reproduire des dégradations anciennes comme état actuel sans confirmation ; elles peuvent servir à comprendre la structure, pas à définir son état de jeu.

## 6. Ordre de contrôle proposé

1. Cité de la Démocratie et Cité de la Caisse : vérifier leur correspondance spatiale et les connexions avec PK5/Nzeng-Ayong.
2. Nzeng-Ayong : documenter les niveaux, talus et voies de desserte.
3. Charbonnages : documenter les circulations hautes/basses et l'espace sous ouvrage.
4. IAI : vérifier la longueur de la structure et ses accès.
5. Revenir ensuite à PK5 et Awendjé pour compléter le relevé transversal.

## 7. État

Ce document constitue un inventaire de repérage et de sources. Les ouvrages ne sont pas encore reconstruits en 3D et les cotes ne sont pas validées. La couche géographique de référence reste `data/analysis/carrefours_jouables/ouvrages_dedeniveles.geojson`.

## 8. Précision de conception issue de la revue utilisateur (1 décembre 2026)

Ne pas appliquer un modèle générique identique à tous les échangeurs. La distinction fonctionnelle suivante guide désormais le relevé :

### Famille A — passage supérieur de l'axe principal avec circulations basses
**IAI, Charbonnages et Nzeng-Ayong** sont à étudier comme des ouvrages où le trafic principal peut franchir le carrefour par le haut, tandis que des véhicules circulent également en contrebas sur les voies transversales ou de desserte. Le modèle doit comporter un tablier supérieur, les voies basses, les accès et les zones sous ouvrage. Il faut relever les différences propres à chaque site : ne pas dupliquer une même maquette.

- IAI : vidéo de reportage où le journaliste mentionne explicitement les usagers « sur le pont ou en contrebas » : https://www.dailymotion.com/video/x9vwg44
- Charbonnages : vidéo de fin de travaux de la Voie express et de l'échangeur de la Démocratie : https://www.youtube.com/watch?v=PjT61Nd-kFQ ; reportage photographique sur les espaces sous l'ouvrage : https://lunion-archives.org/web.11/dmdocuments/N13571-11-03-2021-006.pdf
- Nzeng-Ayong : vidéo sur l'axe rond-point/échangeur : https://www.dailymotion.com/video/x8wp4jo ; article historique décrivant le principe du pont supérieur pour la voie principale et du giratoire inférieur pour les entrées/sorties : https://www.bdpmodwoam.org/articles/2010/01/16/gabon-un-echangeur-en-2012-pour-remplacer-les-feux-tricolores-de-nzeng-ayong/

### Famille B — échangeur PK5, géométrie plus complexe
PK5 ne doit pas être modélisé comme un simple tablier droit. La description utilisateur indique une liaison surélevée entre les deux côtés, avec des véhicules qui passent sous la structure et des mouvements de bifurcation/raccordement permettant notamment de quitter l'axe PK5 vers la suite de la Voie express (PK6 et au-delà). Il faut donc relever les branches de liaison, les voies basses, les bretelles de sortie et de réinsertion et les mouvements possibles dans chaque sens. Les documents de travaux distinguent les interventions « sur le pont » et « sous le pont », mais ne suffisent pas à eux seuls à fixer la géométrie de toutes les bretelles.
Référence visuelle d'archive : photographie de la Voie express vue depuis l'échangeur du PK5, 27 novembre 2012 (image proposée dans le catalogue Afrikimages) : https://afrikimages.com/recherche/afriqu?locale=fr

### Famille C — Awendjé
Awendjé est bien désigné comme échangeur du pont d'Awendjé dans les sources publiques. Le relevé doit néanmoins distinguer le franchissement de la Voie express, les voies basses et le rond-point voisin. La vidéo disponible sur l'axe Awendjé–Cité Damas montre le contexte de circulation et les difficultés de l'axe, mais ne constitue pas à elle seule un plan complet de l'ouvrage : https://www.dailymotion.com/video/x8l39ay
Une source complémentaire signale les travaux de rénovation de l'échangeur en janvier 2025 : https://www.journaldugabon.com/tag/travaux-publics/

### Conséquence technique
Le contrôle des objets OSM a confirmé deux tronçons supérieurs distincts pour IAI, Charbonnages et Nzeng-Ayong ; deux tronçons de viaduc pour la Cité de la Démocratie ; l'emprise PK5 et deux tronçons RN1 ; et le nom « Pont de la Caisse » pour l'emprise 1395147722. Ces références identifient des éléments supérieurs, mais ne décrivent pas les réseaux inférieurs ni toutes les bretelles. Le relevé opérationnel site par site est détaillé dans `docs/SCHEMAS_CIRCULATION_ECHANGEURS.md`.

Avant la modélisation, produire pour chaque site un schéma de circulation à niveaux séparés :
1. axe supérieur et sens de circulation ;
2. voies au niveau inférieur et sens de circulation ;
3. bretelles d'entrée/sortie et bifurcations ;
4. connexions avec les carrefours de surface proches ;
5. cheminements piétons et passerelles séparés des voies automobiles.

Les sources textuelles et vidéos permettent de confirmer le principe général, mais pas toutes les trajectoires, altitudes, rayons de courbure ou dimensions. Les tracés finaux devront être contrôlés sur vues aériennes récentes et relevés géographiques. Toute connexion non visible ou non documentée restera marquée « à vérifier ».
