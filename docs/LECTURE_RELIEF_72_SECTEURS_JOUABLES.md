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

### Secteurs bas — médiane inférieure à 10 m (12 secteurs)

Glass, Plaine Niger, Michel Marine, Lalala-Droite, Oloumi, Lalala-Gauche, Institut des Sports, Smag, Zone Industrielle d'Oloumi, Batavéa, Vallée Sainte-Marie et Baie des Rois.

Ces secteurs doivent conserver une lecture topographique basse dans le jeu. Les altitudes négatives isolées de certains pixels côtiers/urbains ne doivent pas être transformées automatiquement en bathymétrie ou en eau.

### Secteurs intermédiaires — médiane de 10 à moins de 25 m (39 secteurs)

Lalala-Dakar, Baraka-Mission, Mindoube 1, I.A.I-Golf, Ozangué, Montagne Sainte, Centre-Ville, Akébé Plaine, Akébé-Ville, Likouala-Moussaka, London, Nombakele, Petit Paris, Toulon, Ambilambani, Akébé Frontière_ Baraka, Belle-Vue, Derrière l'Hôpital, Awendjé, Cité Damas, Plein-ciel, Mindoubé 2, Louis, Plaine Orety, Quaben, Akémindjogoni, Batterie 4, Mont Bouet, Sorbonne, Atong-Abe, Campagne, Cité de la Caisse, Bas de Gué-Gué, Haut de Gué-Gué, Trois quartiers, Camp des Boys, Charbonnages, Nzeng Ayong et Cité des Ambassadeurs.

Cette classe est hétérogène : certains secteurs ont des pentes plus fortes ou des maxima locaux élevés. La médiane seule ne suffit donc pas à les aplatir dans la conception.

### Secteurs à médiane élevée — médiane d'au moins 25 m (21 secteurs)

Beau-Séjour, Atong Abe, Atsib-tchoss, Kosmoparc, Cocotiers, N'kembo, Sotega, Venez-Voir, Cité Mébiame, Peyrie, Ancien Sobraga, STFO, Avea, RIO, PK5, Akébé-Kinguélé, Sibang, Terre-Nouvelle, Bassin du PK5, Derrière la Prison et Cité de la Démocratie.

Cette classe contient plusieurs secteurs dont le relief doit être étudié en détail, notamment STFO, RIO, Sibang, Terre-Nouvelle et Bassin du PK5. Les seuils sont des repères statistiques de lecture, pas une classification géomorphologique officielle.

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
3. La carte d'ombrage (`hillshade_72_secteurs.png`) et les courbes de niveau (`courbes_niveau_5m.geojson`, intervalle 5 m) sont maintenant générées. La prochaine étape est leur lecture géographique détaillée pour repérer les crêtes, versants, replats et fonds de vallées.
4. Pour les routes, carrefours, ponts et bâtiments, utiliser ensuite des contrôles locaux plus fins : SRTM1 à 30 m ne permet pas de régler précisément une chaussée, un trottoir, un talus ou un petit ravin.
5. Ne pas transformer automatiquement les zones de basse altitude en marécages ou en plans d'eau : cela exige une validation cartographique distincte.

## Limites et vérifications à conserver

- Le SRTM1 utilisé est une surface radar à environ 30 m. Il ne restitue pas fidèlement les petits talus, fossés, remblais, murs et profils de chaussée.
- Les valeurs côtières négatives ou proches de zéro ne sont pas une bathymétrie.
- Le maximum de 120,28 m dans Sibang correspond au maximum du DEM à l'intérieur du masque de pixels calculé pour les secteurs jouables ; sa forme précise et sa correspondance avec un sommet nommé restent à confirmer à une échelle cartographique plus fine.
- Nkol-Ogoum et Bisségué ne figurent pas comme noms parmi les 72 secteurs. Il ne faut donc pas leur attribuer une altitude ou les intégrer au terrain jouable sans test spatial explicite de leurs coordonnées dans les polygones.
- Cette étape porte uniquement sur le relief. L'inventaire des carrefours reste en attente jusqu'à validation de la lecture du relief.

## Contrôle des visualisations générées

Le workflow GitHub Actions « Inventaire du relief des secteurs jouables » a terminé avec succès le 1er décembre 2026 (run 7, commit déclencheur `1a0b905af6a49957837098a0932446bb679c7967`). L'artefact `relief-secteurs-jouables` a été téléchargé et contrôlé :

- `hillshade_72_secteurs.png` : 668 × 743 pixels ; 56 867 pixels opaques dans le masque, le reste transparent.
- `courbes_niveau_5m.geojson` : FeatureCollection JSON valide, 891 LineStrings, 27 niveaux distincts de -10 m à 120 m, pas de 5 m.
- Les deux sorties sont calculées à partir du DEM et du masque des 72 polygones ; les courbes sont intersectées avec l'union exacte de ces polygones.

Cette vérification confirme la génération et la structure des sorties, mais ne remplace pas encore une inspection QGIS avec les limites des secteurs et les routes superposées. Les altitudes négatives côtières et les pics isolés doivent rester interprétés avec prudence.

## Sources du dépôt

- Données calculées : `data/analysis/relief_jouable/relief_secteurs.json`
- Tableau : `data/analysis/relief_jouable/relief_secteurs.csv`
- DEM : `data/terrain/libreville_dem_extended_f32.bin`
- Métadonnées : `data/terrain/libreville_dem_extended.json`
- Masque strict : `data/osm/neighbourhoods.geojson`
