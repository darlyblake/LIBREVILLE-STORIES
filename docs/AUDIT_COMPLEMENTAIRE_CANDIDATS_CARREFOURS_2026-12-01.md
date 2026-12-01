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
