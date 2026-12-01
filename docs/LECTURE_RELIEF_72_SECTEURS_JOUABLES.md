# Lecture du relief — 72 secteurs jouables

## Périmètre et statut

Cette lecture exploite les fichiers `data/analysis/relief_jouable/relief_secteurs.json` et `.csv`, calculés depuis le SRTM1 NASA/NGA à environ 30 m. Le découpage est strictement celui des 72 polygones de `data/osm/neighbourhoods.geojson`. Ces polygones sont des secteurs de gameplay et ne constituent pas des limites administratives officielles.

Les statistiques portent sur les centres des pixels contenus dans chaque polygone (`all_touched=false`). Les altitudes sont des estimations de modèle numérique de terrain, pas des relevés de voirie. Un maximum de secteur ne prouve pas l'existence d'un sommet portant un nom.

## Résultat de couverture

- 72 secteurs sur 72 disposent de pixels SRTM valides.
- Grille utilisée : 743 lignes × 668 colonnes, environ 30 m.
- Plage de la grille régionale : -10,45 m à 120,28 m.
- Le pixel maximal calculé dans le périmètre est dans Sibang : 120,28 m.

## Lecture provisoire par niveaux de terrain

Les seuils ci-dessous sont des classes pratiques de lecture des médianes, non des classes géomorphologiques officielles.

### Secteurs bas — médiane inférieure à 10 m

Michel Marine (5,00 m), Smag (6,88 m), Plaine Niger (7,13 m), Oloumi (7,14 m), Lalala-Droite (7,47 m), Baie des Rois (7,48 m), Batavéa (7,91 m), Glass (8,00 m), Zone Industrielle d'Oloumi (8,13 m), Lalala-Gauche (8,31 m), Institut des Sports (8,34 m), Vallée Sainte-Marie (9,54 m).

Ces secteurs doivent conserver une lecture topographique basse dans le jeu. Les altitudes négatives isolées de certains pixels côtiers/urbains ne doivent pas être transformées automatiquement en bathymétrie ou en eau.

### Secteurs intermédiaires — médiane de 10 à moins de 25 m

Lalala-Dakar, Baraka-Mission, Mindoube 1, Montagne Sainte, Centre-Ville, Akébé Plaine, Akébé-Ville, Likouala-Moussaka, London, Nombakele, Petit Paris, Toulon, Ambilambani, Akébé Frontière_ Baraka, Belle-Vue, Derrière l'Hôpital, Awendjé, Cité Damas, Plein-ciel, Mindoubé 2, Louis, Plaine Orety, Quaben, Akémindjogoni, Batterie 4, Mont Bouet, Atong-Abe, Campagne, Akébé-Kinguélé, Cité de la Caisse, Bas de Gué-Gué, Haut de Gué-Gué, Trois quartiers, Camp des Boys, Charbonnages, Nzeng Ayong, Cité des Ambassadeurs.

Cette classe est hétérogène : certains secteurs ont des pentes plus fortes ou des maxima locaux élevés. La médiane seule ne suffit donc pas à les aplatir dans la conception.

### Secteurs à médiane élevée — médiane d'au moins 25 m

Atong Abe (28,21 m), Atsib-tchoss (29,31 m), Kosmoparc (37,08 m), Cocotiers (27,77 m), N'kembo (39,04 m), Sorbonne (22,73 m — à maintenir dans la classe intermédiaire selon le seuil strict), Sotega (30,91 m), Venez-Voir (32,36 m), Cité Mébiame (26,57 m), Peyrie (29,95 m), Ancien Sobraga (30,54 m), STFO (48,53 m), Avea (32,72 m), RIO (44,11 m), PK5 (33,96 m), Sibang (30,39 m), Terre-Nouvelle (35,38 m), Bassin du PK5 (33,60 m), Cité de la Démocratie (35,92 m), Beau-Séjour (30,74 m).

Cette classe contient plusieurs secteurs dont le relief doit être étudié en détail, notamment STFO, RIO, Sibang, Terre-Nouvelle et Bassin du PK5. Attention : les médianes de Sorbonne et de certains secteurs proches du seuil doivent être lues selon les valeurs exactes du CSV.

## Secteurs à relief particulièrement marqué dans le modèle

| Secteur | Médiane (m) | P90 (m) | Maximum (m) | Pente P90 (°) |
|---|---:|---:|---:|---:|
| Sibang | 30,39 | 72,22 | 120,28 | 17,11 |
| Terre-Nouvelle | 35,38 | 57,67 | 95,85 | 15,08 |
| Bassin du PK5 | 33,60 | 55,39 | 86,72 | 15,83 |
| Beau-Séjour | 30,74 | 52,34 | 81,12 | 13,65 |
| Cité de la Démocratie | 35,92 | 62,38 | 79,54 | 13,41 |
| Cité de la Caisse | 20,52 | 46,69 | 76,30 | 13,53 |
| Kosmoparc | 37,08 | 48,82 | 62,98 | 13,29 |

La pente P90 signifie que 90 % des pixels de pente du secteur sont inférieurs ou égaux à cette valeur. Les pics isolés peuvent être influencés par le bruit du modèle et les constructions/arbres présents dans la surface radar.

## Conséquences pour la construction du terrain du jeu

1. Ne pas appliquer une élévation uniforme à toute la ville : les secteurs bas, intermédiaires et hauts doivent garder des profils distincts.
2. Préserver les ruptures de pente et les transitions entre secteurs ; ne pas lisser les collines au point de perdre le relief.
3. Avant de fixer les profils de routes, produire une carte d'ombrage (hillshade), des courbes de niveau et une lecture des lignes de crête et fonds de vallées à partir du DEM.
4. Pour les routes, carrefours, ponts et bâtiments, utiliser ensuite des contrôles locaux plus fins : SRTM1 à 30 m ne permet pas de régler précisément une chaussée, un trottoir, un talus ou un petit ravin.
5. Ne pas transformer automatiquement les zones de basse altitude en marécages ou en plans d'eau : cela exige une validation cartographique distincte.

## Limites et vérifications à conserver

- Le SRTM1 utilisé est une surface radar à environ 30 m. Il ne restitue pas fidèlement les petits talus, fossés, remblais, murs et profils de chaussée.
- Les valeurs côtières négatives ou proches de zéro ne sont pas une bathymétrie.
- Le maximum de 120,28 m dans Sibang correspond au maximum de la grille régionale enregistrée ; il reste à vérifier visuellement sa position et sa forme dans le polygone.
- Nkol-Ogoum et Bisségué ne figurent pas comme noms parmi les 72 secteurs. Il ne faut donc pas leur attribuer une altitude ou les intégrer au terrain jouable sans test spatial explicite de leurs coordonnées dans les polygones.
- Cette étape porte uniquement sur le relief. L'inventaire des carrefours reste en attente jusqu'à validation de la lecture du relief.

## Sources du dépôt

- Données calculées : `data/analysis/relief_jouable/relief_secteurs.json`
- Tableau : `data/analysis/relief_jouable/relief_secteurs.csv`
- DEM : `data/terrain/libreville_dem_extended_f32.bin`
- Métadonnées : `data/terrain/libreville_dem_extended.json`
- Masque strict : `data/osm/neighbourhoods.geojson`
