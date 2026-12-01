# Audit complémentaire des candidats de carrefours — 1er décembre 2026

**Dépôt :** `darlyblake/LIBREVILLE-STORIES`, branche `main`  
**Référentiel parent :** `docs/REFERENTIEL_CARREFOURS_PERIMETRE_JOUABLE.md`  
**Source des candidats :** `data/analysis/carrefours_jouables/intersections_candidates.csv` et GeoJSON associés.

## Méthode et limites

Recherche textuelle des noms de sites, voies et POI dans les 2 664 candidats SIG issus du traitement des routes à l'intérieur des 72 secteurs jouables. Les coordonnées ci-dessous sont celles des candidats, pas des centres d'implantation validés. La présence d'un POI proche ou d'un nom de rue ne prouve ni la signalisation, ni la forme exacte du carrefour. Les valeurs SRTM sont des altitudes raster indicatives à 30 m et ne décrivent pas précisément la chaussée.

## 1. La Peyrie : nouveaux candidats à distinguer du groupe RIO

Trois candidats supplémentaires sont associés au POI « PetroGabon Peyrie » et aux voies du secteur :

| Candidat | Latitude | Longitude | Branches estimées | Routes / POI proches |
|---|---:|---:|---:|---|
| `LS-CF-AUTO-08B95686` | 0.403711 | 9.457207 | 3 | Avenue Joseph Ngoua, Rue de la Connaissance ; SEEG, PetroGabon Peyrie |
| `LS-CF-AUTO-713BCEB9` | 0.403730 | 9.457059 | 3 | Rue de la Connaissance, Avenue Joseph Ngoua ; SEEG, PetroGabon Peyrie |
| `LS-CF-AUTO-D4B53B61` | 0.404269 | 9.457486 | 3 | Avenue Joseph Ngoua, Rue Théodore Kwaou ; SEEG, PetroGabon Peyrie |

**Décision provisoire :** conserver ces trois candidats dans le groupe d'étude La Peyrie, sans les fusionner. Le groupe antérieur RIO (candidats autour de 0.4056° N / 9.464° E) reste séparé. Il faut encore identifier sur imagerie le point exact des feux, les branches et les éventuels accès de station-service. La correspondance avec les feux de La Peyrie n'est donc pas confirmée.

## 2. Multipress / Ancien Sobraga : candidat de proximité

| Candidat | Latitude | Longitude | Branches estimées | Routes / POI proches |
|---|---:|---:|---:|---|
| `LS-CF-AUTO-B0F78F48` | 0.420970 | 9.450074 | 3 | Impasse Georges Bekale, Rue Germain Mba ; Renouveau, Multipress Gabon, Livre +, Ancien Sobraga, École Triomphale |

**Décision provisoire :** candidat utile pour localiser le secteur de la descente Multipress mentionnée dans le dossier municipal. Il ne prouve pas que ce nœud est le point exact de la descente, ni que les voies du marché public correspondent exactement à ces trois branches. À contrôler sur vue aérienne et par comparaison avec le tracé routier.

## 3. Avenue Jean-Paul-II : plusieurs nœuds, pas un seul carrefour

Le nom de voie apparaît sur une succession de candidats entre environ 0.4056° N / 9.4426° E et 0.4077° N / 9.4407° E. Exemples de candidats relevés :

| Candidat | Latitude | Longitude | Branches estimées | Indices |
|---|---:|---:|---:|---|
| `LS-CF-AUTO-D938F94D` | 0.405587 | 9.442623 | 3 | Avenue Jean-Paul II |
| `LS-CF-AUTO-BBBCF045` | 0.405982 | 9.442216 | 3 | Avenue Jean-Paul II, Rue des Cocotiers |
| `LS-CF-AUTO-490D6F2C` | 0.406376 | 9.441854 | 6 | Avenue Jean-Paul II, Rue des Cocotiers |
| `LS-CF-AUTO-56688DDC` | 0.406807 | 9.441355 | 3 | Avenue Jean-Paul II, Primature |
| `LS-CF-AUTO-6894E018` | 0.407126 | 9.441136 | 3 | Avenue Jean-Paul II |
| `LS-CF-AUTO-24060695` | 0.407251 | 9.440852 | 3 | Avenue Jean-Paul II, Place de la Fraternité |
| `LS-CF-AUTO-E2D9897F` | 0.407486 | 9.440467 | 4 | Avenue Jean-Paul II, Place de la Fraternité |
| `LS-CF-AUTO-CF7C1D4F` | 0.407673 | 9.440712 | 4 | Avenue Jean-Paul II, Place de la Fraternité |

D'autres candidats du même groupe sont `LS-CF-AUTO-A62CCE9D`, `LS-CF-AUTO-B2D0BE60` et `LS-CF-AUTO-4DBC86FA`, associés notamment à la Rue des Cocotiers.

**Décision provisoire :** traiter ceci comme un corridor comportant plusieurs jonctions candidates, et non comme un unique carrefour « Jean-Paul-II ». La proximité de la Primature ou de la Place de la Fraternité est un indice de localisation, pas une preuve que chaque POI borde directement le nœud. Les jonctions doivent être examinées séparément avant de créer des sous-fiches stables.

## 4. Sites toujours non géoréférencés de façon fiable

La recherche des libellés et variantes dans les champs de routes et POI de l'inventaire n'a pas produit de correspondance suffisamment précise pour :

- **Cité des Ailes (LS-CF-019)** : le marché public confirme le nom du rond-point, mais aucun candidat de l'inventaire ne porte ce POI. Ne pas choisir un candidat voisin uniquement parce qu'il se trouve dans le secteur nord.
- **Échangeur du Lycée d'État (LS-CF-020)** : aucun candidat n'est identifié par ce nom dans les POI. Les occurrences de « Lycée » dans le CSV renvoient à d'autres établissements et secteurs ; elles ne sont pas une correspondance.
- **Carrefour Hôtel de Ville (LS-CF-022)** : aucun POI « Hôtel de Ville » ou « Mairie de Libreville » n'est associé aux candidats. Les mairies de quartier et les autres hôtels ne sont pas des substituts valables.

**Suite requise :** géoréférencer ces trois repères à partir d'une carte/photo aérienne datée ou d'une source locale géolocalisable, puis seulement rechercher les candidats SIG dans leur voisinage et tester le point de référence dans l'union réelle des 72 polygones.

## 5. Statut de production

Aucun candidat ajouté dans cette note n'est déclaré prêt pour Blender ou Godot. Les identifiants `LS-CF-AUTO-…` restent des identifiants techniques. Les points doivent encore être comparés aux images aériennes, aux branches routières, aux niveaux d'ouvrage et aux limites des 72 secteurs. Aucun workflow n'a besoin d'être relancé pour ce complément documentaire seul.


## 6. Akébé : groupe de candidats du rond-point nommé

L'inventaire contient un groupe de six candidats dont les POI proches répètent « Rond-point d'Akébé » :

| Candidat | Latitude | Longitude | Branches estimées | Altitude SRTM (m) | Pente max. raster à 150 m (%) |
|---|---:|---:|---:|---:|---:|
| `LS-CF-AUTO-6ED045E8` | 0.398288 | 9.458854 | 3 | 31.76 | 5.86 |
| `LS-CF-AUTO-859FE999` | 0.398787 | 9.459063 | 4 | 34.50 | 8.14 |
| `LS-CF-AUTO-FFB1284A` | 0.398806 | 9.458732 | 7 | 35.88 | 7.89 |
| `LS-CF-AUTO-988B6D96` | 0.398871 | 9.459281 | 3 | 34.87 | 8.12 |
| `LS-CF-AUTO-DC67C7CA` | 0.398923 | 9.458897 | 3 | 35.68 | 7.90 |
| `LS-CF-AUTO-5FB6D48D` | 0.399318 | 9.458515 | 3 | 36.87 | 5.97 |

**Décision provisoire :** la répétition du POI et le groupe spatial resserré confirment un secteur de recherche pertinent pour le rond-point d'Akébé. Six candidats ne signifient pas six carrefours : certains peuvent être des nœuds redondants issus de la géométrie OSM. Il faut identifier le giratoire réel, ses entrées/sorties et les rues adjacentes sur imagerie avant de retenir un point stable. Les altitudes et pentes sont des lectures SRTM indicatives, pas des mesures de chaussée.

## 7. Awendjé : séparer le rond-point et le système de l'échangeur

Deux ensembles ressortent dans l'inventaire :

**Rond-point Awendjé — candidats de surface :**

| Candidat | Latitude | Longitude | Branches estimées | Indices |
|---|---:|---:|---:|---|
| `LS-CF-AUTO-6A4227DC` | 0.386457 | 9.473998 | 3 | POI de voie « Rond-point Awendjé » |
| `LS-CF-AUTO-1DAA7744` | 0.386684 | 9.473785 | 3 | POI de voie « Rond-point Awendjé » |
| `LS-CF-AUTO-E58187AA` | 0.386926 | 9.474140 | 4 | POI de voie « Rond-point Awendjé », Engen Awendje 1 et abribus proches |

**Pont / échangeur Awendjé — candidats proches de l'ouvrage :**

| Candidat | Latitude | Longitude | Branches estimées | Indices |
|---|---:|---:|---:|---|
| `LS-CF-AUTO-0FE3D8A4` | 0.386268 | 9.475049 | 5 | Pont Awendje, Echangeur Awendje, UGB |
| `LS-CF-AUTO-5D73EEEC` | 0.386292 | 9.474886 | 4 | Pont Awendje, Echangeur Awendje, UGB |
| `LS-CF-AUTO-3488D654` | 0.386401 | 9.475060 | 4 | Pont Awendje, Echangeur Awendje, UGB |
| `LS-CF-AUTO-F04F398B` | 0.386616 | 9.475056 | 3 | Pont Awendje, Echangeur Awendje, UGB |
| `LS-CF-AUTO-D22DA0E6` | 0.386894 | 9.475114 | 3 | Echangeur Awendje |
| `LS-CF-AUTO-AE5CE75C` | 0.386928 | 9.474396 | 3 | Echangeur Awendje, Engen Awendje 1 |
| `LS-CF-AUTO-D66215DA` | 0.387113 | 9.475324 | 3 | Echangeur Awendje |
| `LS-CF-AUTO-3FE1C2F7` | 0.387143 | 9.475205 | 3 | Echangeur Awendje |

**Décision provisoire :** maintenir deux objets d'étude distincts : le rond-point au sol et l'échangeur/pont avec ses raccordements. Les candidats proches de l'ouvrage ne doivent pas être fusionnés avec ceux du rond-point. Les vues aériennes doivent préciser quels points sont sur le tablier, sous le pont, sur les bretelles ou aux carrefours de surface.

## 8. Oloumi : plusieurs pôles routiers, ne pas déplacer le repère Sogatol

Autour du Marché Municipal d'Oloumi, l'inventaire fait ressortir trois candidats :

| Candidat | Latitude | Longitude | Branches estimées | Altitude SRTM (m) | Pente max. raster à 150 m (%) |
|---|---:|---:|---:|---:|---:|
| `LS-CF-AUTO-D6020196` | 0.370437 | 9.462131 | 3 | 7.46 | 2.28 |
| `LS-CF-AUTO-2E132407` | 0.370599 | 9.461835 | 3 | 6.03 | 1.47 |
| `LS-CF-AUTO-2F277E6C` | 0.370797 | 9.461529 | 3 | 5.44 | 1.97 |

Les POI « Marché Municipal d'Oloumi », « Cecado » et « TOTAL Marché Oloumi » sont associés à ce groupe. Un autre candidat, `LS-CF-AUTO-BF6D61D5` (0.370893, 9.461411), porte quatre branches et le nom de l'avenue Roi Denis Rapontchombo, près de TOTAL Marché Oloumi.

**Décision provisoire :** le groupe du marché constitue un nouveau secteur de contrôle routier à étudier, mais il n'est pas automatiquement le carrefour Oloumi du repère publié plus au nord-est (0.37389, 9.46361). Conserver les deux repères séparés jusqu'à vérification des voies et des images. Les altitudes SRTM faibles du groupe ne suffisent pas à qualifier précisément le terrain ou son drainage.

## 9. Jeanne Ebori : candidats proches du CHU, intersection exacte non confirmée

Trois candidats sont regroupés près du POI « Fondation Hôpital Jeanne Ebori » :

| Candidat | Latitude | Longitude | Branches estimées | Indices |
|---|---:|---:|---:|---|
| `LS-CF-AUTO-3A0898C6` | 0.406319 | 9.433740 | 3 | Fondation Hôpital Jeanne Ebori |
| `LS-CF-AUTO-4ED58C28` | 0.406394 | 9.433969 | 3 | Fondation Hôpital Jeanne Ebori, Villeneuve |
| `LS-CF-AUTO-FC4BC03B` | 0.406439 | 9.433791 | 3 | Fondation Hôpital Jeanne Ebori, CHU Fondation Jeanne Ebori |

**Décision provisoire :** retenir ce groupe comme repère de recherche pour LS-CF-004, sans l'assimiler automatiquement à la « descente de Louis / boulevard de la Nation ». Il faut contrôler les accès hospitaliers et les voies qui se croisent réellement, puis comparer le groupe au tracé de la descente.

## 10. Sogatol : point près de Foberd, distinct des autres candidats du secteur

Un candidat supplémentaire apparaît près du POI Foberd Sogatol :

| Candidat | Latitude | Longitude | Branches estimées | Routes / POI proches |
|---|---:|---:|---:|---|
| `LS-CF-AUTO-F89ED7D8` | 0.376534 | 9.471004 | 3 | Avenue Nelson Mandela, Rue Jean Engone ; Foberd Sogatol |

Il est distinct du groupe de candidats plus au sud-est associé au boulevard des Bantu et au repère d'étude Sogatol. Il doit être traité comme une jonction candidate propre, et non fusionné sur la seule base du nom de secteur.

## 11. Mise à jour de l'ordre de contrôle

1. Examiner ensemble les vues du rond-point d'Akébé et de l'échangeur Awendjé, en conservant les niveaux de circulation séparés.
2. Vérifier les trois candidats Jeanne Ebori par rapport à la descente de Louis et au boulevard de la Nation.
3. Distinguer le groupe du Marché Municipal d'Oloumi du repère publié du carrefour Oloumi.
4. Contrôler les jonctions Foberd Sogatol et les candidats déjà associés au boulevard des Bantu.
5. Ne pas convertir les candidats automatiques en carrefours définitifs avant validation visuelle et test d'inclusion dans l'union des 72 polygones.

**Avertissement relief :** les altitudes SRTM et pentes mentionnées dans cet audit sont des attributs raster des candidats. Elles ne sont pas des profils de chaussée, ne tiennent pas compte des remblais/tunnels/tabliers et ne remplacent pas la lecture du hillshade ni un relevé plus fin.


## 12. PK0 / Géant CKdo : groupe de candidats le long du boulevard

Dix candidats ressortent autour des POI « PK0 » et « Géant CKdo », sur un axe comprenant le boulevard de l'Indépendance et le boulevard Monseigneur Jean-Rémi Bessieux :

| Candidat | Latitude | Longitude | Branches | Altitude SRTM (m) | Pente max. raster à 150 m (%) |
|---|---:|---:|---:|---:|---:|
| `LS-CF-AUTO-CB213E3C` | 0.400658 | 9.437498 | 5 | 3.55 | 3.77 |
| `LS-CF-AUTO-9CB96D6C` | 0.400768 | 9.437893 | 4 | 5.16 | 2.44 |
| `LS-CF-AUTO-F1C04015` | 0.400956 | 9.437731 | 4 | 4.28 | 3.11 |
| `LS-CF-AUTO-E738682A` | 0.400987 | 9.437871 | 3 | 4.82 | 2.86 |
| `LS-CF-AUTO-CA473160` | 0.401199 | 9.437681 | 3 | 5.02 | 3.58 |
| `LS-CF-AUTO-2D9F94A4` | 0.401304 | 9.437388 | 3 | 7.39 | 2.43 |
| `LS-CF-AUTO-E63BB7CB` | 0.401306 | 9.437582 | 3 | 6.02 | 3.69 |
| `LS-CF-AUTO-028156DF` | 0.401346 | 9.438129 | 3 | 5.93 | 1.94 |
| `LS-CF-AUTO-97BC3266` | 0.401444 | 9.437303 | 3 | 7.83 | 2.99 |
| `LS-CF-AUTO-4F9536F6` | 0.401496 | 9.438058 | 3 | 5.20 | 2.78 |

**Décision provisoire :** le groupe confirme une zone de recherche autour de PK0 / Géant CKdo, mais les dix nœuds ne représentent pas dix carrefours nommés. Plusieurs peuvent être des raccordements locaux ou des jonctions successives le long du boulevard. Il faut isoler le nœud correspondant au repère commercial et cartographier séparément les accès voisins. Les altitudes SRTM (environ 3,6 à 7,8 m dans ce groupe) sont des échantillons raster, pas des cotes de chaussée.

## 13. Rond-point de la Démocratie : candidats associés au nom OSM

Trois candidats portent explicitement le nom « Rond-Point de la Démocratie » :

| Candidat | Latitude | Longitude | Branches | Altitude SRTM (m) | Pente max. raster à 150 m (%) |
|---|---:|---:|---:|---:|---:|
| `LS-CF-AUTO-FF769F41` | 0.424792 | 9.455630 | 3 | 35.25 | 9.96 |
| `LS-CF-AUTO-DA264606` | 0.425008 | 9.455666 | 3 | 35.87 | 6.17 |
| `LS-CF-AUTO-ADE9E8A7` | 0.425050 | 9.454841 | 3 | 38.71 | 11.91 |

**Décision provisoire :** correspondance de nom forte avec le secteur du rond-point de la Démocratie. Le groupe de trois points reste à examiner : le troisième est décalé vers l'ouest et porte l'avenue Jean Aveno Davin. Il peut s'agir d'une approche ou d'une jonction voisine, pas nécessairement d'un troisième point du giratoire. Ne pas confondre ce rond-point de surface avec les candidats de l'échangeur / sous-pont de la Démocratie déjà consignés plus haut.

## 14. Cité de la Caisse : trois nœuds de proximité à départager

Trois candidats sont explicitement associés au POI « Cité de la Caisse » :

| Candidat | Latitude | Longitude | Branches | Altitude SRTM (m) | Pente max. raster à 150 m (%) | Routes proches |
|---|---:|---:|---:|---:|---:|---|
| `LS-CF-AUTO-394D86F1` | 0.416680 | 9.471040 | 3 | 58.24 | 17.67 | Rue Cheick Anta Diop, Rue Sylvetre Oyouomi |
| `LS-CF-AUTO-65505ABF` | 0.417294 | 9.471151 | 3 | 61.97 | 16.10 | Impasse Michel Abessolo, Rue Sylvetre Oyouomi |
| `LS-CF-AUTO-77558716` | 0.417364 | 9.471372 | 3 | 63.68 | 17.97 | Impasse Michel Abessolo |

**Décision provisoire :** ces trois candidats délimitent un secteur de recherche pertinent dans la Cité de la Caisse, mais aucune preuve ne permet encore de les assimiler au grand carrefour ou à l'échangeur de Nzeng-Ayong. Leur altitude SRTM (58 à 64 m) et les pentes raster calculées dans un rayon de 150 m signalent un relief local à vérifier sur le hillshade et les profils ; elles ne décrivent pas la pente réelle de chaque rue.

## 15. Échangeur des Charbonnages : groupe de six candidats à décomposer

Le nom OSM « Echangeur des Charbonnages » est présent sur six candidats rapprochés :

| Candidat | Latitude | Longitude | Branches | Altitude SRTM (m) | Pente max. raster à 150 m (%) |
|---|---:|---:|---:|---:|---:|
| `LS-CF-AUTO-3EE2F894` | 0.436257 | 9.441121 | 3 | 26.42 | 4.79 |
| `LS-CF-AUTO-14C8259D` | 0.436380 | 9.440881 | 4 | 23.65 | 4.34 |
| `LS-CF-AUTO-D6D70752` | 0.436429 | 9.440775 | 4 | 22.91 | 4.41 |
| `LS-CF-AUTO-ED01A92B` | 0.436606 | 9.440910 | 4 | 23.75 | 4.96 |
| `LS-CF-AUTO-26054F58` | 0.436803 | 9.440463 | 3 | 20.95 | 5.10 |
| `LS-CF-AUTO-B5C00FBD` | 0.436939 | 9.441040 | 6 | 24.97 | 3.62 |

**Décision provisoire :** le groupe confirme plusieurs nœuds OSM associés à l'échangeur, mais pas leur fonction respective. Il faut séparer tablier, voies sous le pont, bretelles et carrefours de raccordement. Le candidat à six branches ne doit pas être interprété automatiquement comme le centre unique de l'échangeur.

## 16. Conséquences pour le contrôle du relief

Les valeurs raster de ce lot montrent des contextes très différents : PK0 proche du littoral bas, Cité de la Caisse nettement plus élevée, Démocratie intermédiaire et Charbonnages autour de 21 à 26 m selon les pixels échantillonnés. Ce contraste justifie de contrôler les approches et les profils, mais il ne suffit pas à classer les routes par pente. Les pentes « max. à 150 m » sont des indicateurs calculés sur le raster autour du point, pas les pentes longitudinales des branches routières.

**À faire dans la revue visuelle :** superposer ces groupes sur le hillshade et les limites des 72 secteurs, puis inspecter chaque branche. Aucun point de ce lot n'est déclaré prêt pour la modélisation.


## 17. PK0 / Géant CKdo, Mbolo, Lalala et Pont M'pirah : compléments issus du CSV

La recherche ciblée dans les 2 664 lignes du CSV donne les résultats suivants. Les coordonnées restent celles de nœuds candidats OSM, pas des centres de carrefours confirmés.

### PK0 / Géant CKdo

Six candidats portent explicitement le POI « PK0 » et/ou « Géant CKdo » dans leur liste de proximité :

| Candidat | Latitude | Longitude | Branches | POI proches |
|---|---:|---:|---:|---|
| `LS-CF-AUTO-CA473160` | 0.4011986 | 9.4376806 | 3 | PK0, Géant CKdo, Ecobank |
| `LS-CF-AUTO-2D9F94A4` | 0.4013043 | 9.4373876 | 3 | Géant CKdo, écran LED |
| `LS-CF-AUTO-E63BB7CB` | 0.4013061 | 9.4375818 | 3 | Géant CKdo, PK0 |
| `LS-CF-AUTO-028156DF` | 0.4013458 | 9.4381291 | 3 | Géant CKdo, L'Escale Gourmet |
| `LS-CF-AUTO-97BC3266` | 0.4014435 | 9.4373034 | 3 | Géant CKdo, écran LED |
| `LS-CF-AUTO-4F9536F6` | 0.4014962 | 9.4380578 | 3 | Géant CKdo, Airtel Money |

**Décision provisoire :** retenir ce groupe comme zone de contrôle PK0 / Géant CKdo. Six nœuds rapprochés ne représentent pas six carrefours réels. Le CSV ne permet pas d'identifier lequel correspond au carrefour principal ni de déduire la géométrie des voies. La formulation « 10 candidats » utilisée dans un message de suivi précédent n'est pas confirmée par le décompte du CSV : le décompte vérifié ici est de six candidats portant ces POI.

### Géant Casino Mbolo : ne pas confondre avec CKdo

Trois autres candidats sont associés au POI « Geant Casino Mbolo » :

- `LS-CF-AUTO-6B1E6BDF` — 0.4062486, 9.4374197
- `LS-CF-AUTO-315764AB` — 0.4063443, 9.4375322
- `LS-CF-AUTO-56071587` — 0.4064498, 9.4376552

Ils forment un groupe distinct au nord du PK0, avec notamment iStore, Guess, Celio et des pharmacies dans les POI proches. Ils ne doivent pas être fusionnés avec Géant CKdo.

### Échangeur de Lalala

Deux candidats portent explicitement le POI « Lalala Echangeur » :

| Candidat | Latitude | Longitude | Branches | Indices |
|---|---:|---:|---:|---|
| `LS-CF-AUTO-41AC67B6` | 0.3616531 | 9.4700896 | 5 | Lalala Echangeur, poste de contrôle |
| `LS-CF-AUTO-980EE3C7` | 0.3618220 | 9.4700297 | 3 | Lalala Echangeur, poste de contrôle |

**Décision provisoire :** créer un groupe d'inspection « Lalala échangeur » distinct des carrefours au sol du secteur. Le CSV ne permet pas de dire si ces deux nœuds sont sur une bretelle, sous l'ouvrage ou à un raccordement de surface. Contrôle aérien requis.

### Pont M'pirah

Un seul candidat porte explicitement le POI « TotalEnergies-Pont M’pirah » :

| Candidat | Latitude | Longitude | Branches | Route / POI |
|---|---:|---:|---:|---|
| `LS-CF-AUTO-B3CCA390` | 0.3821604 | 9.4491302 | 3 | Avenue Georges Damas Aleka ; TotalEnergies-Pont M’pirah, La Croissanterie |

**Décision provisoire :** c'est un repère de proximité utile pour localiser le secteur du pont, mais le candidat ne décrit pas le pont lui-même. Ne pas l'utiliser comme centre du tablier ni comme preuve d'un croisement à niveau sans examen de l'imagerie et des niveaux routiers.

### Recherches sans correspondance assez précise

Les recherches textuelles sur les champs `road_names` et `nearby_pois` ne donnent pas de candidat explicitement associé à :

- **ACAE** ;
- **Carrefour des Marins** (les occurrences de « Marine » renvoient à la Marine nationale ou à « Michel Marine », pas à un POI nommé Carrefour des Marins) ;
- **Lycée Technique** (l'occurrence « École Normale Supérieure d'Enseignement Technique » est un établissement distinct et ne constitue pas une correspondance) ;
- **Géant CK2** (les résultats trouvés concernent Géant CKdo et Géant Casino Mbolo, qui sont deux sites distincts).

**Décision :** ces quatre repères restent non géoréférencés de façon fiable par cet inventaire. Ne pas leur attribuer de coordonnées par approximation. Il faudra une source cartographique ou une vue aérienne géoréférencée pour les positionner avant toute recherche de proximité.

## 18. Ordre de revue visuelle mis à jour

1. PK0 / Géant CKdo : six candidats, à réduire à un ou plusieurs nœuds réels après inspection.
2. Lalala : séparer les niveaux de l'échangeur et les raccordements de surface.
3. Pont M'pirah : retrouver le tablier et les voies d'approche ; le candidat POI est seulement un repère de proximité.
4. Géant Casino Mbolo : conserver ce groupe séparé de PK0 / CKdo.
5. ACAE, Carrefour des Marins, Lycée Technique et Géant CK2 : attendre un géoréférencement fiable avant d'ajouter des points.

Aucun workflow CI n'a été lancé pour cette mise à jour documentaire. Aucune validation visuelle, QGIS ou Godot n'est revendiquée.


## 19. IAI, PK5, Nzeng-Ayong, Sogatol et Cité de la Caisse

Cette passe recherche les noms de repères dans les champs `road_names` et `nearby_pois` du CSV. Les correspondances décrivent des candidats OSM à examiner, pas des carrefours confirmés.

### IAI : distinguer le marché, la station et le stade

| Candidat | Latitude | Longitude | Branches | POI proches |
|---|---:|---:|---:|---|
| `LS-CF-AUTO-C5586F73` | 0.3731393 | 9.4758989 | 4 | Marché municipal d'IAI, Cabinet de soins infirmiers NOUO Cécile I.A.I |
| `LS-CF-AUTO-6C5AA180` | 0.3718208 | 9.4764798 | 3 | OILIBYA IAI |
| `LS-CF-AUTO-DCFB00F0` | 0.3721091 | 9.4764029 | 3 | OILIBYA IAI |
| `LS-CF-AUTO-9B2901DE` | 0.3695656 | 9.4849938 | 3 | Réservation scolaire - IAI Stade |

**Décision provisoire :** ne pas fusionner ces points. Le marché d'IAI, la station OILIBYA IAI et le stade sont des repères différents. Les deux candidats de la station sont très proches et devront être départagés sur imagerie.

### PK5 : séparer le carrefour urbain et l'échangeur

Trois candidats sont associés au repère PK5 / Grande Pharmacie Acasia :

- `LS-CF-AUTO-33ED2115` — 0.4068153, 9.4673790, 3 branches ;
- `LS-CF-AUTO-6D610862` — 0.4069557, 9.4676254, 3 branches ;
- `LS-CF-AUTO-05C50BD9` — 0.4070429, 9.4675534, 4 branches.

Deux autres candidats portent le POI « Echangeur PK5 » :

- `LS-CF-AUTO-BC4497DA` — 0.4077138, 9.4688593, 3 branches ;
- `LS-CF-AUTO-C770CF81` — 0.4077510, 9.4687376, 4 branches.

**Décision provisoire :** traiter le groupe Acasia et le groupe échangeur comme deux zones distinctes. Pour l'échangeur, les données ne permettent pas de distinguer les voies en hauteur, les passages inférieurs et les bretelles. Le relief SRTM local est un indice de contexte, pas une mesure du profil de chaque chaussée.

### Nzeng-Ayong : rond-point nommé et autres nœuds du quartier

Le rond-point nommé dans les données possède cinq candidats proches :

| Candidat | Latitude | Longitude | Branches | Indices |
|---|---:|---:|---:|---|
| `LS-CF-AUTO-B961AB55` | 0.4214348 | 9.4786304 | 3 | Rond-point de Nzeng Ayong, monument |
| `LS-CF-AUTO-E6A852AC` | 0.4219284 | 9.4783518 | 5 | Rond-point, PetroGabon, UGB, monument |
| `LS-CF-AUTO-F816E449` | 0.4221353 | 9.4788736 | 3 | Rond-point, banc, monument |
| `LS-CF-AUTO-C1359A44` | 0.4221721 | 9.4787407 | 3 | Rond-point, monument |
| `LS-CF-AUTO-5133110A` | 0.4222335 | 9.4783634 | 3 | Rond-point, UGB, PetroGabon |

Un autre candidat nommé « Nzeng Ayong Roundabout » apparaît plus à l'ouest : `LS-CF-AUTO-98AF165D` (0.4197852, 9.4639550). Il ne doit pas être fusionné avec le groupe du monument sans contrôle cartographique. Le reste des 35 occurrences « Nzeng-Ayong » renvoie à divers axes, commerces et équipements du quartier ; elles ne sont pas toutes des carrefours de référence.

**Décision provisoire :** conserver un groupe principal autour du monument et du POI « Rond-point de Nzeng Ayong », avec une inspection des cinq candidats. Le point occidental reste une référence distincte à vérifier.

### Sogatol : trois candidats, deux sous-zones

| Candidat | Latitude | Longitude | Branches | POI proches |
|---|---:|---:|---:|---|
| `LS-CF-AUTO-F89ED7D8` | 0.3765337 | 9.4710041 | 3 | Foberd Sogatol |
| `LS-CF-AUTO-54AD6750` | 0.3776776 | 9.4729182 | 3 | Commissariat de police de Sogatol |
| `LS-CF-AUTO-9123D9A7` | 0.3777979 | 9.4723224 | 3 | Commissariat de police de Sogatol |

**Décision provisoire :** le candidat Foberd Sogatol est distinct des deux candidats proches du commissariat. Ne pas regrouper automatiquement les trois sous une seule intersection.

### Cité de la Caisse et Pont de la Caisse : ne pas confondre les niveaux

Trois candidats sont associés au POI « Pont de la Caisse » :

- `LS-CF-AUTO-9E183960` — 0.4141201, 9.4678089, 3 branches, boulevard des Bantu ;
- `LS-CF-AUTO-601EFD56` — 0.4144376, 9.4682457, 4 branches, rues Gaspard Abaga Ollomo / Gaubert François Xavier Obiang Ndong / Rufin Ekang Ntoutoume.

Le premier et le second ne doivent pas être considérés comme deux intersections à niveau : la proximité du pont impose de vérifier si les géométries correspondent à des voies de niveaux différents.

Trois autres candidats sont associés directement au POI « Cité de la Caisse » :

- `LS-CF-AUTO-394D86F1` — 0.4166802, 9.4710396, 3 branches, rues Cheick Anta Diop / Sylvetre Oyouomi ;
- `LS-CF-AUTO-65505ABF` — 0.4172944, 9.4711509, 3 branches, impasse Michel Abessolo / rue Sylvetre Oyouomi ;
- `LS-CF-AUTO-77558716` — 0.4173641, 9.4713722, 3 branches, impasse Michel Abessolo.

**Décision provisoire :** séparer le groupe Pont de la Caisse du groupe intérieur Cité de la Caisse. Les altitudes SRTM rapportées pour les trois candidats du quartier (environ 58 à 64 m) sont des échantillons raster et non des altitudes de chaussée validées.

### Autres repères non résolus

La recherche textuelle ne fournit pas de correspondance suffisamment précise pour le « Carrefour des Marins » ou ACAE. Les résultats IAI ne désignent pas un carrefour unique. Aucun candidat ne doit être ajouté au référentiel manuel sous ces noms sans source de localisation indépendante.

## 20. Priorités de vérification visuelle — mise à jour

1. PK5 : vérifier les deux niveaux de l'échangeur et le groupe Acasia séparément.
2. Pont de la Caisse : vérifier le tablier, les approches et les rues au sol.
3. Nzeng-Ayong : identifier le rond-point réel parmi les cinq candidats proches du monument.
4. IAI : contrôler séparément le marché, la station et le stade.
5. Sogatol : distinguer Foberd du groupe près du commissariat.
6. Cité de la Caisse : examiner les trois nœuds intérieurs et les pentes apparentes sans extrapoler les valeurs SRTM.

Aucune validation visuelle, QGIS ou Godot n'est revendiquée dans cette mise à jour. Aucun workflow CI n'a été lancé.


## 21. Vérification ciblée des ponts RTG et Akébé

Cette vérification porte sur les chaînes exactes présentes dans `road_names` et `nearby_pois`. Une occurrence du nom d'un quartier ou d'un établissement proche ne suffit pas à identifier un pont.

### Pont RTG : aucune correspondance textuelle dans l'inventaire

Aucun des 2 664 candidats ne porte « RTG » dans ses champs de nom de voie ou de POI proche. Le CSV ne permet donc pas de positionner le Pont RTG ni ses raccordements. Cela ne prouve pas que le pont est absent du réseau : le nom peut manquer dans OSM ou être porté par un objet non repris dans ces champs.

**Décision :** conserver la référence manuelle LS-CF-023 comme non vérifiée par cet inventaire automatique. Ne pas lui attribuer de candidat voisin par simple proximité.

### Akébé : le groupe du rond-point est confirmé comme zone de recherche, pas comme pont

La recherche « Akébé » renvoie 19 candidats, mais la plupart concernent des POI de quartier (centre médical, station TotalEnergies, CES Mabignath, etc.). Le sous-groupe explicitement associé au POI « Rond-point d'Akébé » est celui déjà recensé dans la section consacrée à Akébé :

- `LS-CF-AUTO-6ED045E8` — 0.3982880, 9.4588542 ;
- `LS-CF-AUTO-859FE999` — 0.3987873, 9.4590632 ;
- `LS-CF-AUTO-FFB1284A` — 0.3988057, 9.4587321 ;
- `LS-CF-AUTO-988B6D96` — 0.3988707, 9.4592808 ;
- `LS-CF-AUTO-DC67C7CA` — 0.3989234, 9.4588971 ;
- `LS-CF-AUTO-5FB6D48D` — 0.3993183, 9.4585153.

Ces six candidats définissent une zone à examiner autour du rond-point nommé. Ils ne constituent pas six carrefours confirmés et ne localisent pas un pont d'Akébé. Les autres occurrences d'Akébé ne doivent pas être rattachées à ce groupe sans preuve spatiale et routière.

**Décision :** garder le rond-point d'Akébé et la référence manuelle LS-CF-024 « Pont Akébé » comme deux objets distincts tant que leur relation n'est pas établie par une carte ou une imagerie géoréférencée.

### Pont M'pirah : rappel de la limite du candidat de proximité

Le candidat `LS-CF-AUTO-B3CCA390` (0.3821604, 9.4491302) est associé à TotalEnergies-Pont M'pirah et à l'Avenue Georges Damas Aleka. Il reste un repère de proximité, pas une géométrie de tablier ni une preuve du raccordement exact. La référence manuelle LS-CF-025 ne doit pas être déplacée sur ce point sans vérification visuelle.

### Conséquence pour la revue

| Référence manuelle | État de l'audit CSV | Action nécessaire |
|---|---|---|
| LS-CF-023 — Pont RTG | Aucun candidat nommé RTG | Géoréférencer depuis une source cartographique indépendante |
| LS-CF-024 — Pont Akébé | Groupe du rond-point trouvé, pont non identifié | Distinguer pont, voies au sol et rond-point sur imagerie |
| LS-CF-025 — Pont M'pirah | Un POI de proximité, pas le tablier | Vérifier tablier et approches avant placement |

Aucun candidat de ces trois références n'est déclaré validé pour la modélisation. Aucun workflow CI, contrôle QGIS ou test Godot n'a été lancé dans cette passe.


## 22. Carrefour des 9 étages : cinq nœuds candidats dans un même secteur

La recherche ciblée du libellé « 9 étages » dans les champs de voies et de POI retourne cinq candidats :

| Candidat | Latitude | Longitude | Branches | Voies indiquées |
|---|---:|---:|---:|---|
| `LS-CF-AUTO-FB4803B6` | 0.3938906 | 9.4464235 | 4 | Avenue Félix Eboué / Place des 9 étages |
| `LS-CF-AUTO-3CD8728F` | 0.3940539 | 9.4468722 | 3 | Place des 9 étages / Rue Fall Ndiaye Azizet |
| `LS-CF-AUTO-2D974D71` | 0.3942326 | 9.4463883 | 3 | Avenue Félix Eboué |
| `LS-CF-AUTO-B9C054DD` | 0.3944083 | 9.4464552 | 3 | Avenue Félix Eboué / Rue Fall Ndiaye Azizet |
| `LS-CF-AUTO-F5F5B4B6` | 0.3945205 | 9.4464791 | 3 | Avenue Félix Eboué / Avenue Louis Edouard Bouet Willaumez / Avenue Savorgnan de Brazza |

Les cinq points sont proches les uns des autres, mais le CSV seul ne permet pas de savoir si chaque point correspond à un carrefour distinct, à un raccordement d'accès, ou à un découpage artificiel de géométries routières. Les POI Agence 9 étages, Libertis et Ecobank servent à situer le secteur, pas à certifier la topologie.

**Décision provisoire :** créer un seul groupe de contrôle visuel « secteur des 9 étages », conserver les cinq identifiants comme candidats distincts et ne pas les fusionner ni les convertir en cinq carrefours modélisés avant inspection aérienne. Le candidat `F5F5B4B6` mérite une attention particulière parce que trois axes nommés apparaissent dans ses attributs, sans que cela prouve la configuration réelle des branches.

## 23. Repères sans correspondance dans le CSV : résultat négatif à conserver

La recherche exacte dans les noms de voies et POI ne retourne aucune ligne pour :
- Cité des Ailes ;
- Hôtel de Ville ;
- Lycée d'État ;
- Carrefour des Marins ;
- ACAE.

Ce résultat signifie uniquement que les libellés ne sont pas présents dans les champs indexés du CSV. Il ne prouve ni l'absence de routes ni l'absence d'un carrefour à ces endroits. Ces références doivent rester **à géoréférencer**, sans création de coordonnées estimées.

## 24. Charbonnages : distinguer le rond-point et l'échangeur

La recherche « Charbonnages » fait apparaître deux zones de candidats différentes dans l'inventaire :

- **Rond-point Charbonnages / Carnaval :** candidats déjà suivis dans le référentiel, notamment `LS-CF-AUTO-7ECF5746`, `D5541F7A`, `3B50CA16` et `9E349578`.
- **Echangeur des Charbonnages :** six candidats portant explicitement ce POI : `LS-CF-AUTO-3EE2F894`, `14C8259D`, `D6D70752`, `ED01A92B`, `26054F58` et `B5C00FBD`, entre 0.4362569–0.4369389°N et 9.4404633–9.4411215°E.

Ces deux groupes ne doivent pas être fusionnés : ils correspondent à des repères nommés différents et sont séparés dans le réseau candidat. Pour l'échangeur, le nombre de branches et les points géométriques ne renseignent pas sur les niveaux de circulation. Il faut vérifier le périmètre jouable exact et l'imagerie avant toute intégration : aucun candidat n'est déclaré accepté dans la carte jouable par cette seule recherche textuelle.

## 25. Ordre de contrôle visuel actualisé

1. Échangeur des Charbonnages : confirmer d'abord que les géométries sont dans le périmètre validé, puis identifier tablier et bretelles.
2. Secteur des 9 étages : départager les cinq candidats et repérer les vrais raccordements.
3. PK5 et Pont de la Caisse : vérifier les niveaux superposés.
4. Ponts RTG, Akébé et M'pirah : obtenir un géoréférencement indépendant.
5. Cité des Ailes, Hôtel de Ville, Lycée d'État, Carrefour des Marins et ACAE : géoréférencer depuis une source indépendante.

Cette passe reste un audit attributaire du CSV OSM/SRTM. Pas de validation d'imagerie, de QGIS ou de Godot revendiquée ; aucun workflow CI n'a été lancé.


## 26. Approche du PK5 — corridor élargi à contrôler

Un balayage complémentaire du CSV a été fait dans une fenêtre géographique exploratoire autour de l'approche du PK5 (latitude 0.387–0.408, longitude 9.465–9.480). Cette fenêtre contient **99 candidats géométriques** : ce nombre ne représente pas 99 carrefours réels et ne permet pas, à lui seul, d'identifier le lieu-dit « Deux Poteaux ».

Candidats à examiner en priorité, sans leur attribuer une forme de carrefour avant contrôle visuel :

| Référence | Latitude | Longitude | Indices du CSV | Lecture prudente |
|---|---:|---:|---|---|
| `LS-CF-AUTO-B301A28F` | 0.4055956 | 9.4658311 | 6 branches, boulevard Monseigneur Jean-Rémi Bessieux, deux abribus | Nœud géométrique complexe à vérifier ; possible regroupement de voies ou géométrie imparfaite |
| `LS-CF-AUTO-040D1828` | 0.4051832 | 9.4651220 | 3 branches, deux abribus | Candidat sans nom de voie exploitable |
| `LS-CF-AUTO-96849E25` | 0.4064453 | 9.4758815 | 3 branches, Transgabonaise | Candidat sur l'axe nommé, nature du raccordement inconnue |
| `LS-CF-AUTO-2D4EB9EF` | 0.4065596 | 9.4754314 | 3 branches, Transgabonaise | À distinguer du précédent ; ne pas fusionner automatiquement |
| `LS-CF-AUTO-33ED2115` | 0.4068153 | 9.4673790 | 3 branches, boulevard Monseigneur Jean-Rémi Bessieux, Acasia / PK5 | Groupe Acasia déjà recensé dans l'audit |
| `LS-CF-AUTO-6D610862` | 0.4069557 | 9.4676254 | 3 branches, même axe et POI | Même secteur général ; vérifier si nœud distinct ou artefact |
| `LS-CF-AUTO-05C50BD9` | 0.4070429 | 9.4675534 | 4 branches, même axe et POI | Même secteur général ; vérifier la topologie |
| `LS-CF-AUTO-BC4497DA` | 0.4077138 | 9.4688593 | 3 branches, boulevard Bessieux / Transgabonaise, « Échangeur PK5 » | Candidat lié à l'échangeur ; ne décrit pas à lui seul les bretelles et niveaux |
| `LS-CF-AUTO-C770CF81` | 0.4077510 | 9.4687376 | 4 branches, Transgabonaise, « Échangeur PK5 » | Candidat voisin distinct ; contrôler les voies superposées et rampes |

Les champs SRTM de ces lignes sont des indications issues du modèle numérique de terrain à environ 30 m. Ils ne décrivent ni le profil exact de la chaussée, ni la profondeur d'un ravin, ni la hauteur d'un talus. Les valeurs de pente locale ne doivent pas être interprétées comme une mesure topographique de précision.

**Décision :** ajouter ce corridor à la liste de contrôle aérien/topologique avant de figer les carrefours du PK5. Le nom « Deux Poteaux » n'apparaît pas dans les attributs de ces candidats ; son rattachement à l'une de ces références reste donc **non établi**. Il faudra confirmer le point exact sur une carte ou une capture géoréférencée, puis contrôler séparément les intersections, bretelles, passages dénivelés et reliefs latéraux.

## 26. Limite technique identifiée dans le générateur : échangeurs et croisements dénivelés

La lecture du générateur `tools/gis/build_carrefour_reference.py` révèle une limite importante pour les secteurs Awendjé, PK5 et Charbonnages : les segments routiers portant `bridge=yes`, `bridge=viaduct`, `tunnel=yes` ou `tunnel=culvert` sont écartés avant le calcul des intersections. Le script écarte aussi les croisements dont les valeurs `layer` diffèrent.

Cette règle réduit les faux carrefours au sol, mais elle signifie également que l'inventaire actuel **ne décrit pas les ouvrages dénivelés eux-mêmes** : tablier, voies inférieures, bretelles et points de raccordement ne sont pas recensés dans une couche dédiée. Les candidats proches des POI « Pont Awendje » ou « Echangeur PK5 » ne suffisent donc pas à reconstruire l'échangeur.

### Décision de méthode

- Conserver le CSV actuel comme inventaire des jonctions géométriques à niveau égal, avec validation visuelle obligatoire.
- Ne pas réintroduire les ponts et tunnels dans le même calcul : cela recréerait des faux croisements.
- Créer une couche SIG séparée pour les ouvrages et leurs approches, en conservant les attributs OSM `bridge`, `tunnel`, `layer`, `name`, `ref` et les géométries de chaque segment.
- Pour chaque échangeur, distinguer explicitement : tablier, voie sous ouvrage, bretelles, carrefours de surface et raccordements.
- À Awendjé et PK5, ne pas placer de nœud jouable définitif tant que les niveaux et les raccordements n'ont pas été contrôlés sur imagerie ou dans QGIS.

### Conséquence pour « Deux Poteaux »

Le nom « Deux Poteaux » n'est pas présent comme attribut de l'inventaire consulté. Aucun des candidats PK5/Awendjé ne peut donc être déclaré comme étant ce carrefour sur la seule base du CSV. Il faut d'abord géoréférencer le repère exact, puis le comparer aux axes routiers et à la couche distincte des ouvrages. Les ravines et talus de part et d'autre de la voie express relèvent en plus du contrôle du relief à une résolution supérieure au SRTM 30 m ; ils ne doivent pas être déduits des seuls points de carrefour.

**Statut :** limite du générateur identifiée et documentée ; la couche SIG séparée des ouvrages reste à développer. Aucun carrefour ni échangeur n'est déclaré validé par cette note.

