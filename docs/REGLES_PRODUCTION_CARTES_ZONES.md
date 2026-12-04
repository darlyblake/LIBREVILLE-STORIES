# Règles de production des cartes par zones — LIBREVILLE STORIES

Statut : règles obligatoires avant toute génération. Moteur Godot 4.3 ; outils SIG QGIS, GDAL et Osmium.

## 1. Périmètre autorisé
Le monde est reconstruit uniquement dans ces cinq secteurs :
1. Baie des Rois (zone de départ).
2. Jeanne Ébori.
3. Montée et Descente de Louis.
4. Sainte-Marie.
5. Port-Môle de Libreville.

Le port d'Owendo est exclu. Aucun secteur extérieur, pont ou échangeur ne doit être ajouté sans validation.
Les anciennes limites approximatives ne sont PAS des coordonnées de production. Chaque emprise sera enregistrée depuis les coordonnées GPS exactes fournies avec chaque carte.

## 2. Référentiel géographique unique — règle absolue
- Entrée : WGS84 / EPSG:4326.
- Calcul métrique : UTM zone 32 Sud / EPSG:32732.
- Altitude : mètres ; datum vertical et source obligatoirement documentés.
- Origine monde : une seule origine géographique globale, définie et gelée lors de la validation de la première carte.
- Axes Godot : X = Est, Y = altitude, Z = Sud.
- Échelle : 1 unité Godot = 1 mètre.

Ne jamais recentrer une carte sur son propre centre. Ne jamais utiliser une origine locale différente pour chaque morceau. La conversion GPS → UTM → monde Godot doit être une fonction unique commune à toutes les zones.
Les coordonnées inconnues restent null/PENDING dans data/zones/zone_registry.json : ne jamais les estimer ni les déduire d'une carte voisine.

## 3. Découpage et raccords
Chaque carte est un morceau du même monde, pas une île indépendante.
À la réception de chaque carte :
1. Enregistrer son ID, son nom, son polygone ou ses quatre limites exactes, CRS, résolution, datum vertical, source et date.
2. La comparer aux zones déjà validées.
3. Identifier toutes les frontières communes et routes qui traversent les limites.
4. Créer une fiche de raccord par paire de zones : coordonnées GPS des points, identifiant de route, sens, largeur, voies, altitude et type d'ouvrage.
5. Vérifier les raccords avant validation.

Une petite bande de recouvrement technique peut servir au contrôle, mais deux terrains ou chaussées visibles ne doivent jamais se superposer. Chaque surface a un propriétaire unique.
Ne jamais couper une route au bord du fichier. Conserver sa géométrie complète ou la prolonger jusqu'à un raccord documenté (carrefour, intersection ou limite partagée). Les deux extrémités doivent avoir exactement la même position monde et le même ID de raccord.
Ordre : Z01 Baie des Rois → Z02 Jeanne Ébori → Z03 Louis → Z04 Sainte-Marie → Z05 Port-Môle.
Les voies du boulevard et les accès au port doivent être suivis comme des raccords réels, pas recréés approximativement.

## 4. Terrain : éviter trous, marches et chevauchements
- Utiliser un seul MNT de référence pour toutes les zones.
- Garder le même CRS, résolution, origine de grille/pixel, unités et datum vertical.
- Aligner tous les rasters sur une grille de référence commune ; ne jamais découper chaque carte sur une grille indépendante.
- Garder une bande de pixels de contexte aux frontières.
- Les échantillons d'altitude d'une frontière commune proviennent des mêmes cellules/valeurs source ; ne pas interpoler séparément les deux côtés.
- Déclarer NoData correctement ; ne jamais transformer NoData en altitude zéro.
- Ne pas lisser indépendamment les bords des tuiles. Le filtrage s'applique au MNT commun ou avec le même voisinage de part et d'autre.
- Construire les chunks avec sommets de bord partagés, même espacement et mêmes hauteurs ; vérifier aussi les normales.
- La collision suit le terrain visuel près du joueur. Un LOD de collision plus grossier est possible au loin, mais les frontières restent compatibles.
- Falaises, remblais et talus deviennent des géométries explicites si un heightmap ne suffit pas.

## 5. Routes, carrefours, trottoirs et ouvrages
### Données et topologie
- Préserver les identifiants source (OSM way/node IDs si disponibles).
- Ne pas utiliser la stratégie Osmium « simple » pour les routes jouables : elle peut tronquer les ways aux frontières. Utiliser « complete_ways » pour garder les nœuds de chaque way ; utiliser « smart » si les relations/multipolygones doivent être complets.
- Extraire avec une marge de contexte et conserver les géométries complètes jusqu'au raccord.
- Ne fusionner deux routes que si topologie et attributs sont compatibles : layer, bridge, tunnel, sens, type et niveau.
- Un carrefour est un nœud topologique commun, pas deux rubans qui se croisent seulement visuellement.
- Ponts, tunnels et échangeurs conservent leur niveau propre ; ne pas connecter des voies en hauteur avec les voies au sol.

### Géométrie
- Construire séparément chaussée, bordures, trottoirs, accotements, caniveaux, marquages et collisions.
- Les largeurs viennent des données ou de mesures documentées ; toute estimation doit être étiquetée.
- Les intersections sont des surfaces de raccord dédiées ; éviter pointes, trous, triangles dégénérés et doubles chaussées.
- Les trottoirs rejoignent passages piétons et accès sans recouvrir la chaussée.
- La chaussée suit le profil routier et reçoit un très faible décalage vertical contrôlé contre le z-fighting ; valeur commune, jamais réglée à la main par tuile.
- Le terrain visuel peut être évidé sous la chaussée, mais la collision reste continue.
- Les routes ne flottent pas et ne sont pas enterrées dans le relief.

## 6. Eau, littoral et drainage — contrôle prioritaire
- Distinguer océan, estuaire, rivière, bassin, zone humide et zone inondable.
- Le littoral est une géométrie géoréférencée ; ne jamais dessiner la limite d'eau à l'œil.
- Le niveau de mer utilise un datum vertical documenté. Ne jamais supposer que Y=0 est le niveau moyen de la mer.
- L'eau est distincte du terrain : aucun immense plan d'eau ne doit recouvrir plages, routes, quais ou terrains.
- Découper l'eau selon les polygones réels et le rivage ; conserver criques, chenaux et bassins.
- Le terrain rejoint le rivage sans marche, trou ou bande grise. Plage, enrochement, quai et digue sont des géométries distinctes.
- Quais et routes portuaires sont au-dessus de l'eau et ont leurs propres collisions.
- Sans bathymétrie, ne pas inventer le fond marin ni créer une fausse collision terrestre.
- Contrôler tri des transparences, depth pre-pass et reflets ; aucune surface d'eau coplanaire ou doublée.

## 7. Bâtiments et objets urbains
- Géoréférencer et valider les empreintes avant extrusion.
- Éliminer polygones invalides, auto-intersections, anneaux ouverts et doublons.
- Les fondations suivent le terrain local.
- Murs, toitures, fondations et collisions partagent la même référence.
- Aucun bâtiment ne traverse route, trottoir ou cours d'eau sans raison réelle.
- Un bâtiment à cheval sur deux zones a un propriétaire unique ; ne pas dupliquer sa géométrie.

## 8. Organisation
- data/zones/zone_registry.json : registre maître des emprises, CRS, résolution, altitude et statut.
- data/zones/<zone_id>/source/ : originaux reçus, jamais modifiés.
- data/zones/<zone_id>/processed/ : données traitées.
- data/zones/<zone_id>/reports/ : contrôles et captures.
- data/zones/junctions/ : raccords entre zones.
- game/scenes/zones/ : scènes par zone.
- game/scripts/zone_world_root.gd : racine du monde et conversion commune.

Toute conversion produit un nouveau fichier et garde la référence à sa source.

## 9. Contrôles obligatoires
- [ ] Emprise GPS vérifiée et inscrite.
- [ ] CRS, origine, unité et datum vertical identiques.
- [ ] Résolution et grille pixel alignées.
- [ ] Aucun NoData transformé en zéro.
- [ ] Aucun trou, marche ou couture visible.
- [ ] Altitudes comparées sur toutes les frontières communes.
- [ ] Routes traversantes identifiées et raccordées.
- [ ] Carrefours et niveaux pont/tunnel vérifiés.
- [ ] Chaussées, trottoirs et collisions sans chevauchement.
- [ ] Bâtiments sans intersection involontaire avec la voirie.
- [ ] Rivage, mer, plage, quais et routes portuaires vérifiés.
- [ ] Aucun mesh d'eau ne recouvre la terre.
- [ ] Test de conduite dans les deux sens à chaque raccord.
- [ ] Test à pied et test de collision.
- [ ] Captures QGIS et Godot archivées.

## 10. Références techniques
- Godot 4.3 — Z-fighting et transparence : https://docs.godotengine.org/en/4.3/tutorials/3d/3d_rendering_limitations.html
- Godot — HeightMapShape3D : https://docs.godotengine.org/en/stable/classes/class_heightmapshape3d.html
- Godot — Mesh LOD : https://docs.godotengine.org/en/latest/tutorials/3d/mesh_lod.html
- GDAL — mosaïques raster et alignement : https://gdal.org/en/stable/programs/gdal_raster_mosaic.html
- GDAL — reprojection et NoData : https://gdal.org/en/stable/programs/gdal_raster_reproject.html
- QGIS 4.4 — extraction raster : https://docs.qgis.org/4.4/en/docs/user_manual/processing_algs/gdal/rasterextraction.html
- Osmium — stratégies d'extraction : https://docs.osmcode.org/osmium/latest/osmium-extract.html

Ces règles sont obligatoires. Toute exception doit être documentée et validée avant de générer les zones suivantes.
