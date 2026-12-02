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

## Tri géographique prioritaire avant inspection QGIS

Le tableau sectoriel permet de hiérarchiser les zones à examiner, mais pas de dessiner à lui seul une crête ou un talweg. Le tri ci-dessous combine le 90e percentile de pente et les écarts d'altitude observés dans les statistiques SRTM.

| Priorité de contrôle | Secteur | Pente P90 (°) | Altitude médiane (m) | P90 altitude (m) | Contrôle à effectuer |
|---|---|---:|---:|---:|---|
| 1 | Sibang | 17,11 | 30,39 | 72,22 | Localiser le pixel haut de 120,28 m et vérifier s'il correspond à une forme continue ou à un pic isolé du MNT. |
| 2 | Bassin du PK5 | 15,83 | 33,60 | 55,39 | Vérifier les ruptures de pente et les replats internes ; ne pas déduire un bassin humide du seul nom. |
| 3 | Terre-Nouvelle | 15,08 | 35,38 | 57,67 | Examiner les versants et la transition vers les secteurs voisins. |
| 4 | Beau-Séjour | 13,65 | 30,74 | 52,34 | Vérifier la continuité des pentes et les lignes de crête éventuelles. |
| 5 | Cité de la Caisse | 13,53 | 20,52 | 46,69 | Vérifier le contraste entre médiane modérée et hautes valeurs locales. |
| 6 | Cité de la Démocratie | 13,41 | 35,92 | 62,38 | Contrôler les ondulations et les transitions avec les secteurs adjacents. |
| 7 | Kosmoparc | 13,29 | 37,08 | 48,82 | Examiner les pentes fortes et leur continuité spatiale. |
| 8 | RIO | 11,41 | 44,11 | 54,33 | Contrôler les pentes sur un petit échantillon de 163 cellules seulement. |
| 9 | Venez-Voir | 11,28 | 32,36 | 45,92 | Vérifier les ruptures locales et les raccords de terrain. |
| 10 | Sotega | 10,76 | 30,91 | 44,98 | Examiner les versants avant de lisser le terrain. |

### Lecture de ce tri

- **Priorité relief fort :** Sibang, Terre-Nouvelle, Bassin du PK5, Beau-Séjour, Cité de la Démocratie et Kosmoparc.
- **Priorité anomalie à confirmer :** Cité de la Caisse et Nzeng Ayong, où le maximum sectoriel est nettement supérieur à la médiane ; cela peut signaler un relief local, un artefact du MNT ou un effet de surface radar.
- **Priorité prudence statistique :** RIO, Avea et certains petits secteurs ont peu de cellules valides ; leurs percentiles sont moins robustes que ceux des secteurs couvrant plusieurs milliers de cellules.
- **Secteurs bas à préserver :** Baie des Rois, Michel Marine, Oloumi, Lalala-Droite, Lalala-Gauche, Glass et Plaine Niger ne doivent pas être remontés artificiellement pour uniformiser la ville.

**Limite importante :** cette hiérarchie est un ordre de contrôle, pas une identification géographique certifiée des crêtes, vallées ou collines. Pour nommer et tracer ces formes, il faut lire les courbes de niveau sur la carte avec les 72 polygones et le réseau routier. Aucun nom de sommet ni tracé de talweg n'est inventé ici.

## Conséquences pour la construction du terrain du jeu

1. Ne pas appliquer une élévation uniforme à toute la ville : les secteurs bas, intermédiaires et hauts doivent garder des profils distincts.
2. Préserver les ruptures de pente et les transitions entre secteurs ; ne pas lisser les collines au point de perdre le relief.
3. La carte d'ombrage PNG (`hillshade_72_secteurs.png`), le GeoTIFF géoréférencé (`hillshade_72_secteurs.tif`), les courbes de niveau (`courbes_niveau_5m.geojson`, intervalle 5 m) et l'aperçu de superposition ont été régénérés et publiés avec succès lors du run 11. L'aperçu superpose le relief, les 72 limites sectorielles, les routes découpées au masque et les courbes de niveau ; l'emprise affichée est cadrée sur le périmètre jouable. Cette vérification confirme la superposition technique, pas encore la précision des formes de terrain sur le terrain réel.
4. Pour les routes, carrefours, ponts et bâtiments, utiliser ensuite des contrôles locaux plus fins : SRTM1 à 30 m ne permet pas de régler précisément une chaussée, un trottoir, un talus ou un petit ravin.
5. Ne pas transformer automatiquement les zones de basse altitude en marécages ou en plans d'eau : cela exige une validation cartographique distincte.

## Limites et vérifications à conserver

- Le SRTM1 utilisé est une surface radar à environ 30 m. Il ne restitue pas fidèlement les petits talus, fossés, remblais, murs et profils de chaussée.
- Les valeurs côtières négatives ou proches de zéro ne sont pas une bathymétrie.
- Le maximum de 120,28 m dans Sibang correspond au maximum du DEM à l'intérieur du masque de pixels calculé pour les secteurs jouables ; sa forme précise et sa correspondance avec un sommet nommé restent à confirmer à une échelle cartographique plus fine.
- Nkol-Ogoum et Bisségué ne figurent pas comme noms parmi les 72 secteurs. Il ne faut donc pas leur attribuer une altitude ou les intégrer au terrain jouable sans test spatial explicite de leurs coordonnées dans les polygones.
- Cette étape porte uniquement sur le relief. L'inventaire des carrefours reste en attente de la validation finale de la lecture détaillée du relief.

## Contrôle des visualisations générées

Le workflow GitHub Actions « Inventaire du relief des secteurs jouables » a terminé avec succès le 1er décembre 2026 (run 11, commit déclencheur `d0f3f3ea3a845c3f5c5d1f924418f9af708787f2`). L'artefact `relief-secteurs-jouables` (4 063 755 octets) a été téléchargé et contrôlé :

- `hillshade_72_secteurs.png` : 668 × 743 pixels ; 56 867 pixels opaques dans le masque, le reste transparent.
- `hillshade_72_secteurs.tif` : fichier présent dans le dépôt et dans l'artefact du run 9 ; lecture Rasterio confirmée, dimensions 668 × 743, quatre bandes RGBA, CRS EPSG:4326, emprise longitude 9.37 à 9.5500259466 et latitude 0.2997664391 à 0.5. Il est prêt à être ajouté comme couche raster dans QGIS.
- `courbes_niveau_5m.geojson` : FeatureCollection JSON valide, 891 LineStrings, 27 niveaux distincts de -10 m à 120 m, pas de 5 m.
- Les sorties sont calculées à partir du DEM et du masque des 72 polygones ; les courbes sont intersectées avec l'union exacte de ces polygones.
- `controle_superposition_72_secteurs.png` : aperçu vérifié visuellement ; les 72 polygones sont tracés en jaune, les routes découpées en rouge et les courbes de niveau en bleu. Le fond hors périmètre jouable est neutralisé et la carte est cadrée sur l'union des secteurs avec une petite marge.
- L'aperçu confirme l'alignement général des couches et leur découpe au périmètre ; il ne certifie pas les crêtes, talwegs, pentes de chaussée ni les détails topographiques sous la résolution de 30 m.

Cette vérification confirme la génération, la structure et la superposition des sorties. Une inspection QGIS à l'échelle locale reste nécessaire pour interpréter les formes du relief. Les altitudes négatives côtières et les pics isolés doivent rester interprétés avec prudence.

## Sources du dépôt

- Données calculées : `data/analysis/relief_jouable/relief_secteurs.json`
- Tableau : `data/analysis/relief_jouable/relief_secteurs.csv`
- DEM : `data/terrain/libreville_dem_extended_f32.bin`
- Métadonnées : `data/terrain/libreville_dem_extended.json`
- Masque strict : `data/osm/neighbourhoods.geojson`
