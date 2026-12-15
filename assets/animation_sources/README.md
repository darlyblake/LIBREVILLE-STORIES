# Sources d'animations — LIBREVILLE STORIES

`Universal Animation Library[Standard].zip` est conservé ici comme archive source.

Le ZIP n'est pas une ressource de jeu Godot. Les clips doivent être extraits, inspectés et retargetés sur le squelette de chaque personnage avant d'être utilisés. La compatibilité doit être confirmée par les noms et la hiérarchie des os ; ne pas copier les animations d'un squelette vers un autre en supposant qu'ils sont identiques.

Les clips intégrés au GLB sont ensuite lus par `NPCModelLibrary` à l'aide des noms idle, walk et run (ou de leurs variantes reconnues).
