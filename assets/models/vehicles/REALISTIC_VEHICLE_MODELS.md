# Modèles détaillés et intégration

Les véhicules proches du joueur utilisent les GLB détaillés. Le trafic distant utilise un second pack très léger pour éviter de charger des dizaines de modèles à plus de 100 000 triangles.

## Modèles détaillés intégrés

| Modèle | Fichier | Profil physique |
|---|---|---|
| Berline familiale | `realistic/cars/executive-sedan.glb` | `sedan` |
| Berline sportive | `realistic/cars/sport-sedan.glb` | `sport_sedan` |
| Limousine | `realistic/cars/luxury-limousine.glb` | `limousine` |
| 4×4 tout-terrain | `realistic/cars/boxy-off-roader.glb` | `offroad_4x4` |
| SUV urbain | `realistic/cars/luxury-suv.glb` | `urban_suv` |
| Citadine | `realistic/cars/retro-city-car.glb` | `city_hatchback` |
| Compacte sportive | `realistic/cars/hot-hatchback.glb` | `city_hatchback` |
| Pickup double cabine | `realistic/pickups/crew-cab-pickup.glb` | `pickup` |
| Camion benne | `realistic/trucks/tipper-truck.glb` | `rigid_truck` |
| Tracteur routier | `realistic/trucks/tractor-unit.glb` | `tractor_trailer` |

## Modèles légers de circulation

Douze GLB sont intégrés dans `traffic/` : berline, taxi, police, SUV, citadine, sportive, pickup, fourgon, camion caisse et bus, avec variantes de carrosserie. Ils sont prévus pour le trafic et les véhicules éloignés.

## Catalogue central

`data/vehicles/vehicle_catalog.json` relie les identifiants de véhicules aux chemins des modèles et aux profils physiques. Les taxis de Libreville, d'Akanda et d'Owendo partagent un modèle taxi de circulation, mais possèdent des livrées distinctes prévues dans le catalogue :
- Libreville : rouge et blanc
- Akanda : vert et blanc
- Owendo : bleu et blanc

Les livrées doivent être appliquées aux matériaux lors de l'intégration du système de circulation.

## Licence et crédits

Modèles de vinish.dev sous CC BY 4.0. Garder les fichiers de crédits présents dans `realistic/CREDITS.txt` et `traffic/CREDITS.txt`. Les modèles sont des créations génériques originales, sans marques automobiles réelles.
