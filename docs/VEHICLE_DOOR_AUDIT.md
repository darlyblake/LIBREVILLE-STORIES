# Audit des portières et préparation Blender — véhicules

## Résultat de l'inspection des GLB versionnés

Inspection des chunks JSON des GLB du dépôt `main` : les modèles détaillés ont une hiérarchie de type `Body` + roues + volant, mais aucun nœud nommé `Door_*`, `door`, `porte`, `Window` ou équivalent n'est exposé dans la hiérarchie GLTF.

**Conclusion : 0 portière indépendante nommée dans les 22 modèles de véhicules audités.** Cela ne prouve pas que la géométrie des portes est soudée topologiquement au reste de la carrosserie : chaque GLB doit passer par l'audit Blender des îlots de faces avant de décider si une séparation par éléments disjoints est possible.

| Modèle GLB | Structure exposée | Portières indépendantes exposées | Travail Blender requis |
|---|---|---:|---|
| `cars/boxy-off-roader.glb` | Body, 4 roues, roue de secours, volant | 0 | Isoler les portes de cabine ; cible provisoire 4 portes latérales |
| `cars/executive-sedan.glb` | Body, 4 roues, volant | 0 | Isoler 4 portes latérales |
| `cars/hot-hatchback.glb` | Body, 4 roues, volant | 0 | Relever 2 ou 4 portes latérales sur le modèle ; hayon séparé |
| `cars/luxury-limousine.glb` | Body, 4 roues, volant | 0 | Isoler les portes latérales ; vérifier si 4 ou 6 selon la carrosserie réelle |
| `cars/luxury-suv.glb` | Body, 4 roues, volant | 0 | Isoler 4 portes latérales ; hayon arrière séparé |
| `cars/retro-city-car.glb` | Body, 4 roues, volant | 0 | Relever le nombre de portes sur le modèle ; hayon séparé si présent |
| `cars/sport-sedan.glb` | Body, 4 roues, volant | 0 | Isoler 4 portes latérales |
| `pickups/crew-cab-pickup.glb` | Body, 4 roues, volant | 0 | Isoler 4 portes de cabine ; hayon de benne distinct |
| `trucks/tipper-truck.glb` | Body, volant, 8 roues, Bed, Tailgate | 0 | Isoler 2 portes de cabine ; conserver Tailgate comme pièce distincte |
| `trucks/tractor-unit.glb` | Body, volant, 4 roues | 0 | Isoler 2 portes de cabine |
| `traffic/box-truck-01.glb` | Body, 4 roues | 0 | Isoler 2 portes de cabine |
| `traffic/city-bus-01.glb` | Body, 4 roues | 0 | Créer les portes passagers selon le modèle ; ne pas les traiter comme portes de voiture |
| `traffic/delivery-van-01.glb` | Body, 4 roues | 0 | 2 portes cabine + porte(s) cargo coulissante(s) selon le modèle |
| `traffic/hatchback-01.glb` | Body, 4 roues | 0 | Relever 2 ou 4 portes latérales ; hayon distinct |
| `traffic/pickup-truck-01.glb` | Body, 4 roues | 0 | Relever la cabine simple/double ; isoler le hayon si présent |
| `traffic/police-car-01.glb` | Body, 4 roues | 0 | Isoler 4 portes latérales |
| `traffic/race-car-01.glb` | Body, 4 roues | 0 | Isoler 2 portes latérales si présentes |
| `traffic/rally-car-01.glb` | Body, 4 roues | 0 | Relever 2 ou 4 portes latérales |
| `traffic/sedan-01.glb` | Body, 4 roues | 0 | Isoler 4 portes latérales |
| `traffic/sports-car-01.glb` | Body, 4 roues | 0 | Isoler 2 portes latérales |
| `traffic/suv-01.glb` | Body, 4 roues | 0 | Isoler 4 portes latérales ; hayon distinct |
| `traffic/taxi-01.glb` | Body, 4 roues | 0 | Isoler 4 portes latérales |

Les variantes de dégâts de porte déjà déposées dans `vehicle-damage-changes/assets/...` sont des fichiers séparés, mais elles ne sont pas des nœuds de porte dans les modèles sources du catalogue.

## Axes et noms à respecter

Les GLB inspectés placent les roues avant à Z positif, les roues arrière à Z négatif, et les roues du côté gauche à X positif. Convention projet :

- avant : `+Z`
- arrière : `-Z`
- gauche : `+X`
- droite : `-X`
- haut : `+Y`

Après séparation, nommer les pièces `Door_FL`, `Door_FR`, `Door_RL`, `Door_RR`. Le helper crée les pivots `Pivot_FL`, `Pivot_FR`, `Pivot_RL`, `Pivot_RR`. Les hayons (`Door_Hatch` ou `Tailgate`) demandent une charnière horizontale dédiée et ne doivent pas recevoir un pivot de porte latérale.

## Scripts ajoutés

### 1. Audit sans modification des modèles

Depuis la racine du dépôt :

```bash
blender --background --python tools/blender/audit_vehicle_glbs.py
```

Le script importe chaque GLB, compte les objets, les meshes, les faces et les îlots de faces connectés des carrosseries, puis écrit `docs/reports/vehicle_glb_audit.json`. Il ne modifie ni ne réexporte les GLB.

Si le mesh Body possède plusieurs îlots de faces, ils peuvent être candidats à une séparation par éléments disjoints, mais il faut les visualiser avant de les nommer comme portes. Si les faces de porte sont connectées à la carrosserie, une sélection manuelle des faces est nécessaire.

### 2. Création des pivots après séparation

Dans Blender, importer le GLB, séparer réellement les faces des portes, renommer les objets, sélectionner les meshes de porte, puis exécuter `tools/blender/prepare_vehicle_door_pivots.py` dans l'éditeur de texte Blender. Utiliser F3 → **Prepare Vehicle Door Pivots**.

Le script ne découpe pas la carrosserie et ne devine pas les portes. Il place un pivot vertical sur le bord avant de chaque porte latérale, à l'extérieur de la carrosserie, puis conserve la position visible du mesh. Vérifier visuellement le sens de rotation et la charnière avant d'exporter.

## Ordre de travail

1. Lancer l'audit Blender complet et lire `vehicle_glb_audit.json`.
2. Ouvrir chaque carrosserie et vérifier visuellement ses îlots.
3. Séparer manuellement les panneaux de porte qui ne sont pas déjà des îlots autonomes.
4. Renommer les panneaux selon le nombre réel de portes du véhicule.
5. Créer les pivots avec le helper, tester ouverture/fermeture.
6. Réexporter chaque GLB en gardant les roues, matériaux, UV et dimensions.
7. Tester dans Godot 4.3 : entrée/sortie, ouverture côté conducteur, dégâts sur chaque porte, sauvegarde/restauration.

Ne pas créer artificiellement quatre portes sur les coupés, bus ou camions. Le nombre de composants doit correspondre aux pièces réellement séparées du modèle.
