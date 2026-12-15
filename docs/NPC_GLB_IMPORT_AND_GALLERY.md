# Import GLB et galerie de personnages

## Fonctionnement

Le singleton `NPCModelLibrary` est utilisé par la population ambiante et la galerie technique. Il attribue un modèle de façon déterministe à chaque résident à partir de son identifiant persistant.

Les dossiers scannés récursivement sont :

- `assets/models/characters/`
- `assets/characters/library/`
- `assets/characters/base/`
- `assets/characters/variants/`

## Attribution selon le genre du résident

- Les GLB placés dans un sous-dossier `female/` (ou dont le nom commence par `female_` ou `woman-`) sont réservés aux résidentes.
- Les GLB placés dans un sous-dossier `male/` (ou dont le nom commence par `male_` ou `man-`) sont réservés aux résidents masculins.
- Les modèles sans marqueur de genre sont considérés comme neutres et ne servent qu'en repli.
- Le choix est déterministe : un même identifiant de résident conserve le même modèle.
- Des variations discrètes d'échelle et de matériaux nommés (cheveux, peau, vêtements) sont appliquées à partir de l'identifiant. Elles ne remplacent pas une vraie bibliothèque de morphologies et de tenues.

## Base féminine ajoutée

Le modèle `woman-base-character-rigged.glb` est rangé dans :

```text
assets/models/characters/female/woman-base-character-rigged.glb
```

Il devient le premier gabarit réservé aux résidentes. Les prochaines bases féminines pourront être ajoutées dans ce même dossier ; la bibliothèque les détectera automatiquement.

## Animations : état et précaution

L'archive `assets/animation_sources/Universal Animation Library[Standard].zip` est conservée comme source. Godot ne lit pas directement les animations contenues dans un ZIP et ne les applique pas automatiquement au squelette féminin.

Les animations ne sont réellement jouées que si elles sont présentes dans le GLB sous forme de clips reconnus par `NPCModelLibrary` (idle, walk, run et variantes de noms). Si le GLB féminin ne contient pas encore de clips, le journal Godot affiche un avertissement : les animations de l'archive doivent d'abord être extraites puis retargetées sur le squelette féminin. Il ne faut pas supposer que les os des deux squelettes sont compatibles sans comparaison.

Le diagnostic `tools/inspect_character_animations.gd` affiche les os et les clips du modèle féminin et des deux bibliothèques UAL.

## Validation des modèles

Un modèle est accepté s'il possède une racine `Node3D` et au moins un mesh visible (`MeshInstance3D`) ou un sprite 3D texturé.

- Un modèle riggé avec `AnimationPlayer` et des clips compatibles peut jouer les mouvements reconnus.
- Un modèle riggé sans clips reste visible, mais ne doit pas être considéré comme animé.
- Un modèle statique reste visible, mais glisse pendant le déplacement ; il n'est pas une base finale de PNJ animé.

## Galerie et performances

Les modèles sont des gabarits visuels partagés : identité, famille, profession et données sociales restent dans `PopulationManager`. Les morphologies, cheveux, vêtements et accessoires ne sont pas automatiquement reconstruits à partir des données du résident sur un GLB dont les matériaux ne sont pas nommés.

Les GLB sont chargés à la demande et mis en cache. Contrôler l'échelle, l'orientation, les pieds au sol, les matériaux, les clips et les performances dans Godot 4.3 avant d'augmenter le nombre de PNJ visibles.


## Modèle senior : OldMan Ernest

Le modèle Sketchfab **OldMan Ernest** est rangé dans
`assets/models/characters/elderly/oldman_ernest.glb`. Attribution à conserver
dans les crédits du jeu : **grs — OldMan Ernest**, Sketchfab,
https://sketchfab.com/3d-models/oldman-ernest-68e22cd993f044e491864ede8416a816
(licence indiquée sur la fiche : CC BY-SA).

La bibliothèque réserve les modèles du dossier `elderly/` aux résidents
masculins de 65 ans et plus. Ernest sert de premier gabarit senior ; les
identités, âges, familles et métiers restent dans `PopulationManager`.

Les profils de locomotion ralentissent progressivement avec l'âge : cadence et
foulée réduites, balancement des bras plus discret, inclinaison du torse et
vitesse de rotation diminuées. Les résidents de 70 ans et plus ne sprintent
pas et ne sautent pas. La vitesse de marche du profil est appliquée une seule
fois dans la navigation.

**Contrôle restant obligatoire dans Godot 4.3 :** le dépôt contient également
l'archive UAL, mais elle ne peut pas être jouée directement depuis le ZIP.
Avant de déclarer Ernest entièrement animé, vérifier dans l'import GLB qu'il
possède un `Skeleton3D`, un `AnimationPlayer`, et des clips idle/walk dont
les pistes ciblent bien son squelette. Si ses clips sont absents ou incompatibles,
extraire et retargeter les animations UAL dans Blender ; ne pas supposer que le
rig Rigify est automatiquement compatible avec le rig UAL.


### Contrôle des clips natifs d'OldMan Ernest

Le contrôle du GLB brut dans GitHub Actions a confirmé un squelette glTF de
405 articulations et trois clips : `Action`, `Rest Pose` et `Shuffle`.
La bibliothèque NPC associe désormais `Rest Pose` à l'état `idle` et
`Shuffle` à l'état `walk`. Le profil d'âge ralentit la navigation et la
cadence de lecture ; les hommes de 65 ans et plus sont prioritaires pour ce
modèle. Le diagnostic Godot après import complet compare aussi les noms d'os
d'Ernest avec ceux de UAL1 afin de déterminer si un retarget UAL supplémentaire
est utile. Le contrôle du GLB brut ne remplace pas un essai visuel dans Godot.


## Expressions faciales et vêtements modulaires

`NPCModelLibrary.set_facial_expression(actor, expression, intensity)` expose les expressions
`neutral`, `smile`, `sad`, `angry`, `surprised` et `blink`. La fonction cherche
des blend shapes/morph targets dont les noms correspondent aux alias documentés dans
le script. Elle renvoie `false` si le GLB ne possède pas de morph targets compatibles :
elle ne fabrique pas artificiellement des expressions sur un visage statique.

Exemple depuis un script de personnage :

```gdscript
NPCModelLibrary.set_facial_expression(character_model, "smile", 0.8)
NPCModelLibrary.set_facial_expression(character_model, "neutral")
```

Pour retirer des vêtements modélisés comme meshes séparés :

```gdscript
NPCModelLibrary.set_clothing_visible(character_model, false, "all")
NPCModelLibrary.set_clothing_visible(character_model, true, "top")
```

Catégories reconnues : `top`, `bottom`, `outerwear`, `accessory`, `all`.
La détection s'appuie sur les noms des nœuds, meshes et matériaux (shirt, dress,
pants, jacket, shoes, etc.). Un vêtement fusionné dans le mesh du corps ne peut pas
être masqué proprement par cette API : il faut le séparer dans Blender ou préparer
des surfaces/matériaux dédiés.

## Variantes de personnes âgées gabonaises

Les modèles du dossier `assets/models/characters/elderly/` sont maintenant prioritaires
pour les résidents de 65 ans et plus, hommes comme femmes, à condition que le chemin
indique aussi le genre (`elderly/male/` ou `elderly/female/`). Les modèles du genre
opposé ne sont jamais attribués. Si aucune variante senior correspondante n'existe,
la bibliothèque utilise le modèle adulte compatible en repli.

Pour enrichir réellement la diversité, ajouter plusieurs GLB distincts et riggés dans
ces deux sous-dossiers : visages et morphologies variés, cheveux gris/crépus/courts,
rides, corpulences et silhouettes distinctes. Les textures de peau doivent rester
réalistes et optimisées (1K suffit pour les PNJ éloignés). Une simple teinte aléatoire
ou un changement d'échelle n'est pas une véritable variante de visage.

**État actuel :** OldMan Ernest reste l'unique modèle senior masculin dédié. Le système
accepte désormais des modèles seniors féminins et plusieurs variantes masculines ou
féminines, mais ces nouveaux GLB doivent encore être fournis et contrôlés dans Blender
et Godot 4.3. Les expressions faciales ne seront visibles que sur les modèles contenant
les blend shapes correspondants.
