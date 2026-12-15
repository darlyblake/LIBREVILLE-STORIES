# OldMan Ernest — personnage senior

- Modèle : OldMan Ernest
- Créateur : grs
- Source : https://sketchfab.com/3d-models/oldman-ernest-68e22cd993f044e491864ede8416a816
- Licence indiquée sur la fiche Sketchfab : CC BY-SA
- Usage dans LIBREVILLE STORIES : gabarit visuel de PNJ masculin senior (65 ans et plus).

Conserver cette attribution dans les crédits du jeu et respecter les conditions
de partage à l'identique applicables aux adaptations selon la version de CC BY-SA
indiquée sur la fiche d'origine.

Le rig et les clips doivent être vérifiés dans Godot 4.3 après import. La présence
du fichier GLB ne prouve pas à elle seule que les animations UAL sont retargetées.


## Ajouter des variantes seniors

Déposer les modèles masculins dans `elderly/male/` et les modèles féminins dans
`elderly/female/`. La bibliothèque les sélectionne de façon déterministe pour les
résidents de 65 ans et plus. Chaque GLB doit avoir un squelette compatible et être
vérifié dans Godot 4.3.

Pour les expressions faciales, exporter des blend shapes nommés clairement
(`Smile`, `Sad`, `Angry`, `Surprised`, `Blink`, selon les capacités du rig).
Pour les tenues interchangeables, garder chemises, pantalons, robes, vestes et
accessoires comme objets séparés, avec des noms explicites. Éviter de fusionner
les vêtements avec le corps.
