# Surfaces routières et dégradations — LIBREVILLE STORIES

## Règle de représentation

Le type de chaussée et son état sont deux informations différentes. Le jeu ne
doit pas inventer du goudron là où OSM indique de la terre, ni ajouter des
nids-de-poule à toutes les routes sans information.

- `surface=asphalt` ou `paved` : bitume normal, sauf si le tag
  `smoothness` indique explicitement un état mauvais.
- `smoothness=bad|very_bad|horrible|very_horrible|impassable` sur une
  surface goudronnée : matériau d'asphalte dégradé.
- `surface=gravel|fine_gravel|ground|dirt|earth|compacted|sand|mud` :
  route non goudronnée, rendue en gravier/terre compactée.
- `tracktype=grade2..grade5` : piste de qualité inférieure, classée non
  goudronnée pour le rendu.
- Tags absents : état inconnu. Le rapport les conserve comme inconnus ; il
  ne les transforme pas arbitrairement en routes goudronnées ou cassées.

## Textures PBR CC0 prévues

Les textures sont récupérées par `tools/download_cc0_textures.py` depuis
l'API officielle Poly Haven. La résolution recommandée pour le dépôt de jeu
est 2K ; le 4K est réservé aux plans rapprochés et aux captures haute qualité.

| Usage | Asset Poly Haven | Dossier du jeu |
|---|---|---|
| Bitume courant | asphalt_02, asphalt_03 | `assets/textures/pbr/` |
| Bitume usé/fissuré | road_damaged_2, road_damaged_clean | `assets/textures/pbr/` |
| Route en gravier/terre | gravel_road | `assets/textures/pbr/` |
| Sol terreux existant | dirt, gravel_01 | `assets/textures/pbr/` |

Les cartes couleur, normales, rugosité, AO et déplacement sont conservées
lorsqu'elles existent. Les fichiers sources sont CC0 ; les métadonnées de
l'auteur et de la source sont enregistrées avec chaque matériau.

Sources :
- https://polyhaven.com/a/road_damaged_2
- https://polyhaven.com/a/road_damaged_clean
- https://polyhaven.com/a/gravel_road
- https://polyhaven.com/a/asphalt_03

## Audit des données OSM

Exécuter depuis la racine du dépôt :

```bash
python3 tools/audit_road_surfaces.py
```

Le rapport `data/analysis/road_surface_audit.json` sépare les routes
non goudronnées, les surfaces goudronnées explicitement dégradées, les
indications de mauvaise planéité et les surfaces inconnues. Les longueurs
sont des estimations géographiques, pas un relevé topographique. L'audit
n'altère jamais les tracés ni ne raccorde automatiquement les routes.


## Contrôle de continuité du réseau

L'audit inclut également les extrémités de routes :
- extrémités différentes séparées de 1,5 m ou moins, au même niveau OSM ;
- extrémités proches de l'intérieur d'un autre segment (candidat de jonction en T, 3 m maximum) ;
- extrémités isolées à examiner ;
- petits tronçons isolés de moins de 35 m ;
- extrémités proches de la boîte englobante de l'extraction (repère indicatif, pas la limite administrative du projet).

Les correspondances entre niveaux différents (`layer`, `bridge`, `tunnel`) sont exclues. Une extrémité isolée n'est pas automatiquement une erreur : elle peut représenter une impasse, une entrée privée ou une route réellement interrompue. L'audit ne raccorde ni ne déplace aucune géométrie. Le rapport est publié comme artefact GitHub Actions pendant 30 jours.


## Réglages de rendu routier — passe du 1er décembre 2026

- Chaussée principale : textures photographiques PBR Poly Haven `asphalt_03` et `asphalt_02`, avec albedo, normales et rugosité ; les zones rapiécées et dégradées gardent leurs matériaux dédiés. Les sources de ces textures sont CC0 et leurs métadonnées sont conservées dans `assets/textures/pbr/`.
- Le maillage de route est maintenant densifié à 5 m maximum entre points pour mieux suivre le relief SRTM, avec une surélévation de 12 cm par rapport au terrain calculé. Les marquages sont à 13,5 cm pour rester presque affleurants.
- Les lignes discontinues utilisent un motif de 3 m peints / 6 m d'intervalle ; les bandes de voie sont élargies à environ 12 cm.
- Les routes nationales de classe OSM `trunk` / `motorway` reçoivent une séparation centrale et des rives jaunes ; les voies urbaines gardent des marquages clairs. Ce choix est guidé par les photographies documentées de la RN1 au Gabon, où le marquage jaune est visible, et par les passages piétons blancs documentés à Libreville.
- Les largeurs OSM fiables restent prioritaires. Quand le tag de largeur est manifestement incompatible avec le nombre de voies, le générateur utilise 3,50 m par voie plus 1,60 m de marge cumulée : une chaussée 2×2 sur un seul tracé est estimée à 15,60 m ; si les deux sens sont séparés dans OSM, chaque chaussée 2 voies est calculée séparément à 8,60 m.
- Les trottoirs et bordures restent des géométries distinctes ; la hauteur de bordure a été réglée à 10 cm au-dessus du niveau de la chaussée.

### Limite connue à contrôler en jeu

Le relief SRTM de 30 m reste dessiné et collidable sous les routes : ce choix avait été conservé pour éviter les trous de collision aux raccords et intersections. La chaussée est maintenant plus haute et mieux subdivisée, mais si des triangles de terrain continuent à ressortir au travers du bitume dans les pentes ou aux raccords, la correction complète sera de séparer le maillage visuel du terrain de sa collision, puis de découper visuellement les corridors routiers sans supprimer le support physique sous la route. Ce contrôle visuel Godot n'est pas encore certifié par un lancement runtime.
