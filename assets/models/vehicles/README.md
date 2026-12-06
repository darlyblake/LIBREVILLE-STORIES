# Catalogue des véhicules et moyens de transport

## Voitures
La flotte automobile reste gérée séparément par `data/vehicles/vehicle_catalog.json`, `VehicleFactory` et `VehicleController`. Les 12 voitures modulaires précédemment conservées dans `assets/models/vehicles/modular-city/` ne doivent pas être supprimées.

## Nouveaux modèles de transport ajoutés
43 fichiers GLB ont été téléchargés et audités le 6 décembre 2026 depuis Vinish.Dev, sous licence CC BY 4.0 (attribution obligatoire) :

- 12 motos : `motorcycles/`
- 12 vélos : `bicycles/`
- 10 vélos cargo et tricycles : `cargo-bikes/`
- 9 embarcations et engins nautiques : `boats/`

Chaque catégorie possède son fichier `CREDITS.txt`. Le catalogue de ces modèles est `data/vehicles/transport_asset_catalog.json`.

## Intégration Godot
Le chargeur `game/scripts/transport_asset_catalog.gd` permet de retrouver un modèle par identifiant, de l'instancier comme visuel Node3D et de repérer ses nœuds par noms de composants.

**Important :** ces modèles ne sont pas des voitures et ne doivent pas être instanciés avec `VehicleController` ni `VehicleFactory.create_drivable_vehicle()`. Le contrôle des motos, vélos et bateaux nécessite des contrôleurs physiques spécialisés. Les GLB et leurs nœuds ont été audités, mais leur conduite, leurs collisions, leurs animations et leur rendu en jeu restent à tester dans Godot.

## Règles de conservation
- Ne pas fusionner les meshes séparés au moment de l'import.
- Ne pas supprimer ou écraser le pack `modular-city/`.
- Conserver les fichiers de crédits CC BY 4.0.
- Ne déclarer un modèle comme conduisible qu'après validation de son contrôleur, de ses collisions, de ses pivots et de ses commandes.
