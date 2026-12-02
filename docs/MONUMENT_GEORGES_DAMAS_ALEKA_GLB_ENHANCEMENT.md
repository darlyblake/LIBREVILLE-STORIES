# Amelioration du GLB — Monument Georges-Damas-Aleka

## Version source et version enrichie
- Source originale conservee a la racine : `Night at La Concorde_Meshy_AI_2026-12-02_dc927c.glb`.
- Version enrichie generee par le script : `assets/models/landmarks/monument_georges_damas_aleka_enhanced.glb`.
- La geometrie d'origine est conservee sans deformation.
- Le fichier source contient un seul maillage de 482 626 sommets, sans coordonnees UV et sans images de texture embarquees. Le passage ajoute donc un materiau PBR mineral clair et des metadonnees. Il ne pretend pas avoir ajoute une texture bitmap, car une projection correcte exige des UV ou une separation des surfaces.

## Informations historiques et programme confirme
- Georges Damas Aleka (18 novembre 1902 – 4 mai 1982) est l'auteur-compositeur de l'hymne national gabonais « La Concorde ».
- Le site se trouve sur le front de mer de Libreville, face a la tribune officielle.
- Le programme confirme un batiment central accueillant musee et bureaux, neuf pavillons (Estuaire et huit autres provinces), une esplanade et des inscriptions de l'hymne sur les piliers.
- Le script ajoute ces donnees aux metadonnees GLB.

## Drapeau gabonais anime
`game/scripts/monument_gabon_flag.gd` genere un mat et un drapeau vert-jaune-bleu avec ondulation au vent. Il est separe du maillage afin de regler son ancrage dans Godot apres comparaison avec les photos. Ne pas laisser sa position par defaut sans validation visuelle.

## Limites
- Le materiau GLB est une base PBR sobre. Le depot contient deja un shader procedural de grain mineral et des textures rocheuses dans `game/scripts/libreville_landmarks.gd`.
- Pour des textures photo/PBR par zone, le modele doit d'abord recevoir une UV map et des materiaux separes (beton, metal, vitrage, pavage).
- La reconstruction procedurale du site et le placement GPS existants restent dans `game/scripts/libreville_landmarks.gd`; comparer les deux avant de remplacer le site.

## References
- https://presidence.ga/2026/08/17/celebration-du-66e-anniversaire-de-la-fete-de-lindependance-le-president-brice-clotaire-oligui-nguema-inaugure-la-place-de-la-concorde-georges-damas-aleka/
- https://presidence.ga/2026/08/08/esplanade-georges-damas-aleka-le-president-de-la-republique-presente-sa-vision-memorielle-a-la-famille-du-defunt/
- https://agpgabon.ga/gabon-independance-an-66-oligui-nguema-inaugure-la-place-georges-damas-aleka/
- https://www.assemblee-nationale.ga/presentation/lhistorique/
