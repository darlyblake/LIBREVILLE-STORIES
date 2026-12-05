# Import GLB et galerie de personnages

## Fonctionnement

Le singleton `NPCModelLibrary` est utilisé par le système de piétons ambiants et par la galerie technique. Il attribue un gabarit visuel de façon déterministe à chaque résident à partir de son identifiant persistant.

Les dossiers scannés récursivement sont :

- `assets/models/characters/`
- `assets/characters/library/`
- `assets/characters/base/`
- `assets/characters/variants/`

Les fichiers GLB peuvent donc être placés dans ces dossiers ou dans leurs sous-dossiers. Après copie de nouveaux fichiers, laisser Godot terminer l'import des ressources puis redémarrer le jeu (la bibliothèque est analysée au démarrage).

## Validation des modèles

Un modèle est accepté s'il possède une racine `Node3D` et au moins un mesh visible (`MeshInstance3D`) ou un sprite 3D texturé.

Le squelette et les animations ne sont plus obligatoires :
- un modèle riggé avec `AnimationPlayer` peut jouer les clips idle et walk reconnus ;
- un modèle riggé sans AnimationPlayer reste visible et se déplace avec le PNJ ;
- un modèle statique reste visible et suit le déplacement du PNJ, mais ne peut pas jouer d'animation squelettique.

Les modèles sans élément visuel ou impossibles à charger sont rejetés avec un avertissement dans la sortie Godot.

## Installation des personnages téléchargés

Copier les GLB extraits dans le dépôt local, par exemple :

```text
LIBREVILLE-STORIES/
└── assets/
    └── characters/
        └── library/
            ├── civil/
            │   ├── civilian_male_01.glb
            │   └── civilian_female_01.glb
            └── workers/
                └── shopkeeper_01.glb
```

Les fichiers peuvent garder leurs sous-dossiers. Ne pas placer uniquement le ZIP : Godot doit pouvoir lire les fichiers `.glb` individuellement. Conserver les fichiers de licence et les métadonnées de la source.

**Important :** les GLB téléchargés ne sont pas automatiquement récupérés depuis un dossier de téléchargement Windows ni depuis un artefact GitHub Actions. Ils doivent être copiés dans le projet local. Les modèles ne sont pas embarqués dans GitHub tant qu'ils n'ont pas été ajoutés et poussés dans le dépôt.

## Vérification dans Godot

1. Récupérer la dernière branche contenant la correction et ouvrir le projet avec Godot 4.3 ou supérieur.
2. Attendre la fin de l'import glTF.
3. Lancer le jeu ou `game/scenes/npc_gallery.tscn`.
4. Vérifier la sortie de débogage :
   - `NPC MODEL LIBRARY | ... modèle(s) GLB détecté(s)`
   - `NPC MODEL LIBRARY | Modèle accepté : ...`
   - les avertissements indiquant les GLB rejetés.
5. Vérifier l'échelle, l'orientation, la position au sol, les matériaux et les animations.

## Limites

- Les modèles sont des gabarits visuels partagés : les identités, familles, professions et données des habitants restent dans `PopulationManager`.
- Les morphologies, vêtements, cheveux et accessoires enregistrés dans les données des habitants ne sont pas encore appliqués comme modifications du mesh GLB.
- Un modèle statique ne possède pas d'animation de marche ; il glisse donc pendant le déplacement. Pour une animation naturelle, utiliser un GLB riggé avec des clips compatibles.
- Le nombre de PNJ visibles dans le monde reste limité par le système de population ambiante ; la bibliothèque de modèles n'augmente pas à elle seule le nombre de PNJ actifs.
- Les performances et les déformations doivent être contrôlées dans Godot sur la machine cible avant d'augmenter la foule.

## Ressources de test actuellement versionnées

Le dépôt contient actuellement `UAL1_Standard.glb` et `UAL2_Standard.glb` dans `assets/models/characters/`. Ce sont les ressources Quaternius de test. Les autres personnages téléchargés doivent être copiés dans l'un des dossiers de bibliothèque indiqués ci-dessus.
