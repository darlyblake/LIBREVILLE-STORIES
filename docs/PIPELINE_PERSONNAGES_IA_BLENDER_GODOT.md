# Pipeline de production des personnages IA — LIBREVILLE STORIES

Statut : architecture de production retenue, première phase personnages.
Branche cible : `main`.
Moteur : Godot 4.3 / GLB 2.0 / renderer Compatibility.
Logiciel 3D de référence de l'équipe : Blender 5.3.

## 1. Décision d'architecture

Le projet utilise deux voies complémentaires, sans remplacer les outils déjà présents :

1. **Bibliothèque de foule économique — Ara 3D Gen** : conserver le workflow GitHub Actions `.github/workflows/characters.yml` qui exporte 40 candidats GLB avec `idle`, `walk` et `run`. Il sert de lot de départ pour constituer les modèles ordinaires de PNJ.
2. **Personnages sur mesure — ChatGPT + fal.ai + Blender** : concevoir un personnage précis à partir d'une fiche d'identité visuelle, générer le mesh 3D avec fal.ai, puis le nettoyer, le retopologiser et le préparer dans Blender. Pour un mesh sans squelette, utiliser le service de rigging fal.ai Meshy Rigging ou une armature Blender contrôlée.
3. **Intégration — Godot 4.3** : importer le GLB validé, vérifier les animations, créer les LOD et relier le modèle aux données de résident et au système de vie des PNJ.

Ne pas lancer une deuxième bibliothèque de foule qui ferait doublon avec Ara 3D. Les modèles IA personnalisés servent aux personnages manquants, aux personnages récurrents et aux profils qui nécessitent un contrôle artistique précis.

## 2. Extension fal.ai dans Blender

Extension officielle : https://github.com/fal-ai/fal-blender-extension

Le dépôt officiel annonce la compatibilité Blender 4.2+ (Blender 4.x et 5.x). Blender 5.3 est donc dans la plage annoncée.

Installation sur le poste de travail :
1. Ouvrir la page Releases du dépôt officiel : https://github.com/fal-ai/fal-blender-extension/releases
2. Télécharger le dernier fichier ZIP de l'extension.
3. Dans Blender : Edit → Preferences → Add-ons → Install from Disk.
4. Sélectionner le ZIP, puis activer **fal.ai — AI Generation Suite**.
5. Dans les préférences de l'extension, saisir la clé API fal.ai personnelle.
6. Dans la vue 3D, appuyer sur N et ouvrir l'onglet fal.ai.
7. Définir un dossier de sortie local, par exemple `assets/_generated/fal/`, et activer l'import automatique si souhaité.

Sécurité : la clé API reste dans les préférences locales de Blender ou dans un gestionnaire de secrets. Ne jamais la committer dans Git, la placer dans un fichier du dépôt, ni la coller dans une conversation.

Le plugin envoie les tâches à fal.ai dans le cloud ; il ne fait pas tourner le modèle 3D génératif sur la GT 730. Le PC local sert à inspecter, corriger et exporter les modèles.

## 3. Flux de création d'un personnage personnalisé

### Étape A — Fiche d'identité visuelle

ChatGPT prépare une fiche stable comprenant :
- identifiant de production (ex. `npc_male_adult_001`) ;
- tranche d'âge et proportions corporelles réellement adaptées à cet âge ;
- morphologie, forme du visage, cheveux, barbe éventuelle et carnation ;
- tenue quotidienne ou tenue de travail, accessoires et chaussures ;
- pose de génération (A-pose neutre) ;
- vues de référence nécessaires : face, profil, dos et trois-quarts ;
- budget de géométrie et textures ;
- clips d'animation nécessaires.

L'identité visuelle est un modèle réutilisable, tandis que le nom, la famille, l'emploi, les relations et l'histoire restent dans les données du résident. Ne pas déduire la nationalité, le métier ou la personnalité d'un visage. Les vêtements de travail ne doivent pas être imposés automatiquement par le métier.

### Étape B — Génération du mesh

Choisir le flux selon les références disponibles :
- texte vers 3D pour un premier brouillon ;
- image vers 3D à partir d'une fiche de vues validée pour mieux contrôler la silhouette et les vêtements ;
- multi-vues lorsque le modèle sélectionné accepte réellement plusieurs images du même personnage.

Le catalogue fal.ai évolue. Vérifier le schéma de l'endpoint choisi avant chaque intégration. Le flux ChatGPT/fal peut sélectionner un endpoint récent ; le panneau Blender peut afficher une sélection différente selon la version de l'extension.

Endpoint actuellement recommandé par la sélection fal pour un mesh texte vers 3D : `tripo3d/h3.5/text-to-3d`. Il produit un mesh GLB, mais **ne garantit pas à lui seul un squelette humanoïde ni des animations**.

### Étape C — Rigging et animation

Si le GLB généré n'a pas de squelette :
- option automatisée : fal.ai `fal-ai/meshy/rigging`, qui prend une URL de modèle GLB accessible et retourne un modèle humanoïde riggé ; contrôler le squelette et les clips retournés ;
- option Blender : armature humanoïde, poids vérifiés, pose de repos et retargeting des animations sur le squelette de référence du projet.

Le rigging automatique n'est pas accepté sans contrôle. Vérifier les épaules, coudes, genoux, hanches, doigts, vêtements, pieds au sol et déformations en marche/course. Ne pas supposer que les rigs Ara 3D et Meshy sont identiques : retargeter les animations si nécessaire.

Pour la foule standard, conserver en priorité les exports Ara 3D déjà prévus avec `idle`, `walk` et `run`. Pour les personnages personnalisés, obtenir au minimum ces trois clips sur un squelette cohérent. Les bébés et jeunes enfants demandent des proportions, rigs et animations spécifiques ; ne pas réduire simplement un adulte. Le rampement doit être un clip distinct et validé.

### Étape D — Préparation Blender

Avant export :
- appliquer les transformations et vérifier une hauteur réaliste en mètres ;
- orienter le personnage selon la convention projet : +Y vers le haut, +Z vers l'avant ;
- vérifier les normales, les UV, les matériaux et les textures ;
- réduire les détails invisibles à distance et nettoyer la géométrie interne inutile ;
- créer une version proche du joueur (LOD moyen) et une version de foule (LOD bas) ;
- conserver les textures du jeu en 1K par défaut ; réserver 2K aux personnages importants si le budget mémoire le permet ;
- garder le fichier source `.blend` hors du dossier des exports finaux.

Export : glTF 2.0 / GLB, matériaux et textures inclus, armature et animations nécessaires incluses. Conserver le nom de l'armature et des clips de manière stable.

### Étape E — Intégration Godot 4.3

Placer les modèles retenus dans :
- `assets/characters/base/` pour les modèles de base validés ;
- `assets/characters/variants/` pour les variantes visuelles ;
- `assets/characters/animations/` uniquement si les animations sont séparées du GLB principal.

Vérifier dans Godot :
- import du GLB sans erreur ;
- squelette présent et animations visibles dans AnimationPlayer ;
- clips `idle`, `walk`, `run` lisibles et cycliques ;
- pieds qui touchent le sol, absence de glissement excessif ;
- échelle, orientation, collision capsule et point d'origine ;
- LOD et matériaux sur le renderer Compatibility.

Le modèle ne doit être déclaré `exported` ou `integrated` dans `data/characters/character_library.json` qu'après présence du fichier et contrôle du GLB. Le script `tools/validate_character_library.py` contrôle le manifeste et l'en-tête GLB 2.0 ; il ne prouve pas à lui seul que le squelette ou les animations sont corrects. Les contrôles visuels et Godot restent obligatoires.

## 4. Production des 40 modèles de base

Workflow existant : `.github/workflows/characters.yml`.

Depuis GitHub :
1. Ouvrir Actions.
2. Lancer **Build Ara 3D PNJ library (40 base candidates)**.
3. Télécharger les artefacts `libreville-stories-pnj-base-40` et `libreville-stories-pnj-base-40-metadata`.
4. Inspecter les 40 GLB et remplir le roster avec les âges réellement observés.
5. Ne sélectionner que les modèles ayant mesh, squelette, clips et proportions conformes.

Le manifeste actuel contient déjà deux recettes de départ (civilian_male_01 et civilian_female_01), un objectif de 40 modèles et une grille de profils pilotes. Les 40 exports aléatoires ne garantissent pas à eux seuls les âges recherchés. La tranche 0–3 ans et le rampement restent des besoins spécifiques à produire et valider.

Ne pas committer les 40 candidats non triés dans le dépôt. Garder les gros artefacts dans GitHub Actions pendant la sélection, puis versionner seulement les GLB retenus et leurs métadonnées/licences. Vérifier les licences des fichiers livrés avec chaque génération avant redistribution.

## 5. Règles de performance et de population

- Conserver la politique du manifeste : partager meshes et matériaux, n'instancier que près du joueur, LOD moyen près du joueur et bas pour la foule.
- Ne pas charger 10 000 modèles haute définition simultanément. Le nombre de résidents simulés, le nombre d'instances visibles et le nombre de squelettes animés doivent rester des budgets séparés.
- Garder l'objectif de 40 modèles de base comme bibliothèque de diversité ; générer des variantes de vêtements, couleurs et accessoires sans dupliquer inutilement la géométrie.
- Limiter les textures à 1K par défaut et réduire le nombre de matériaux par personnage.
- Tester sur le matériel de référence faible et sur le PC de développement. La génération cloud ne dispense pas d'optimiser les modèles pour le jeu.

## 6. Premier personnage pilote

Ordre proposé :
1. `civilian_male_01` : adulte de 32 ans, proportions adultes moyennes, carnation brun foncé, coupe afro courte dégradée, polo bleu discret, pantalon sombre et chaussures quotidiennes ; A-pose.
2. `civilian_female_01` : adulte de 29 ans, proportions adultes moyennes, tresses ou afro naturel, tenue quotidienne contemporaine et sobre ; A-pose.

Créer et valider d'abord le premier personnage avant de produire des dizaines de variantes. Le deuxième personnage sert ensuite à vérifier que le pipeline gère correctement une morphologie et une silhouette différentes.

## 7. Liens de référence

- Extension officielle fal.ai Blender : https://github.com/fal-ai/fal-blender-extension
- Releases de l'extension : https://github.com/fal-ai/fal-blender-extension/releases
- Catalogue 3D fal.ai : https://fal.ai/3d-models
- Meshy Rigging : https://fal.ai/models/meshy/rigging
- Bibliothèque Ara 3D existante : https://github.com/olatunde85/3d-gen
- Manifeste du projet : `data/characters/character_library.json`
- Workflow de foule existant : `.github/workflows/characters.yml`
- Validateur existant : `tools/validate_character_library.py`


## 8. Préparer un personnage existant pour les tenues et expressions

Un premier outil non destructif est disponible :
`tools/blender/prepare_npc_modular.py`.

### Utilisation dans Blender 5.3

1. Faire une copie du fichier `.blend` du personnage ; ne jamais travailler sur l'unique source.
2. Ouvrir cette copie dans Blender.
3. Sélectionner les meshes du personnage et son armature (si elle existe).
4. Passer dans l'espace Scripting, ouvrir `tools/blender/prepare_npc_modular.py`, puis cliquer Run Script.
5. Lire le rapport `npc_modular_audit.txt` créé à côté du fichier Blender.
6. Vérifier les collections `NPC_PREP_BODY`, `NPC_PREP_TOP`, `NPC_PREP_BOTTOM`,
   `NPC_PREP_OUTERWEAR`, `NPC_PREP_ACCESSORIES`, `NPC_PREP_HAIR` et `NPC_PREP_RIG`.

Le script classe les objets à partir des noms d'objets, meshes et matériaux. Il ne
découpe pas automatiquement un vêtement fusionné avec le corps. Si un même objet
contient corps et vêtements, ouvrir ce mesh en Edit Mode, sélectionner les faces
du vêtement et utiliser `P > Selection` pour créer un objet distinct. Renommer
les objets explicitement, par exemple `BODY_Skin`, `CLOTH_Top_Shirt`,
`CLOTH_Bottom_Trousers`, `CLOTH_Outerwear_Jacket`, `HAIR_Braids` et
`ACCESSORY_Glasses`. Garder le modificateur Armature, les groupes de sommets
et les poids corrects sur chaque partie ; tester les déformations en pose.

L'option `SPLIT_MESHES_BY_MATERIAL` est désactivée par défaut. Sur une copie
uniquement, elle peut séparer un mesh par matériau lorsque les vêtements possèdent
déjà des matériaux distincts. Elle ne sait pas reconnaître une chemise si celle-ci
partage le matériau de peau ; contrôler et renommer chaque morceau après séparation.

### Expressions faciales

Le rapport liste les shape keys réellement présentes et les associe aux catégories
neutre, sourire, tristesse, colère, surprise et clignement. Si les clés sont absentes,
il faut les sculpter/créer dans Blender (ou utiliser un rig facial), les nommer de
façon explicite, puis tester les transitions. Une texture de visage seule ne permet
pas d'animer la bouche ou les paupières.

### Export et contrôle

Exporter le personnage en GLB après vérification des vêtements séparés, du rig,
des poids, des shape keys, des matériaux et des animations. Ne remplacer Ernest dans
le dépôt qu'après un essai d'import dans Godot 4.3. Garder la source Blender et
respecter la licence CC BY-SA du modèle original lors de toute adaptation.
