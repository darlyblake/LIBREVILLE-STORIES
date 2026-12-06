# Audit des ressources de matériaux — Baie des Rois V01

Date : 6 décembre 2026  
Branche : `main`  
Modèle de référence : `baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb`

## 1. Périmètre vérifié

L'inventaire a été établi à partir de l'arborescence Git du dépôt. Le dossier `baie des rois/` contient 572 fichiers au total, dont un GLB principal de 63 819 016 octets. Le sous-dossier `Assets_Textures_et_Arbres/` contient 303 fichiers et le sous-dossier `textures/` 120 fichiers.

**Limite :** cet inventaire prouve la présence des ressources dans le dépôt, pas leur affectation effective aux surfaces du GLB. Sans inspection du binaire importé dans Blender ou Godot, il est impossible de dire quelle texture est utilisée par quelle façade.

## 2. Bibliothèque de matériaux présente

Dans `Assets_Textures_et_Arbres/`, les familles suivantes ont été retrouvées :

| Famille | Ressources | Usage potentiel à vérifier |
|---|---:|---|
| Asphalt | 15 fichiers | Chaussées, parkings, accès |
| CoconutTree | 18 | Palmiers et végétation tropicale |
| ConcreteWall | 9 | Béton et murs |
| Glass | 3 | Vitrages |
| Granulated | 2 | Surfaces granulées |
| Grass | 14 | Pelouses et sols végétalisés |
| Metal | 11 | Métaux et structures |
| MetalSheet | 9 | Bardage et couverture métallique |
| Sand | 18 | Sable et sols meubles |
| StoneWall | 9 | Murs et parements pierre |
| Travertine | 16 | Dallage et promenade |
| WhiteStucco | 9 | Enduits clairs |
| Wood | 14 | Menuiseries et pare-soleil |
| _Prepared_PBR | 62 | Textures préparées pour les matériaux du site |
| _Prepared_PBR_v2 | 94 | Deuxième série de textures préparées |

Les familles présentes couvrent déjà plusieurs besoins architecturaux observés sur les références de la Baie : verre, bois, béton, métal, pierre, enduit, travertin et asphalte.

## 3. Correspondances architecturales à contrôler

### Siège FGIS
- Vitrage : vérifier la ressource de verre et la transparence réelle du matériau.
- Brise-soleil : vérifier si les lames sont une géométrie séparée ; une simple texture bois ne suffit pas.
- Dalles et bandeaux : béton/enduit minéral, avec arêtes et épaisseurs réelles.
- Menuiseries : métal sombre ou aluminium, à distinguer du vitrage.
- Jardinières : géométrie et végétation séparées.

### Promenade
- Dallage : comparer les textures de travertin et les textures préparées aux photos du site.
- Bordure maritime : vérifier les volumes rocheux et leur continuité.
- Chaussée : distinguer asphalte routier, cheminements piétons et pavés.
- Végétation : contrôler les palmiers et les plantations, sans utiliser une texture de feuillage comme substitut à des volumes proches de la caméra.

### Bâtiments de la zone Nord
Ne pas attribuer automatiquement ces matériaux à un bâtiment précis : l'identité de plusieurs volumes visibles reste à confirmer par des photos et une localisation fiables.

## 4. Risques et décisions

1. **Ne pas ajouter de nouvelles textures avant le contrôle des matériaux déjà disponibles.** La bibliothèque est déjà substantielle.
2. **Ne pas confondre présence et affectation.** Le dépôt ne permet pas encore de prouver que le vitrage, le bois ou le béton sont correctement assignés au GLB.
3. **Ne pas remplacer les matériaux par des couleurs plates.** Contrôler albedo, roughness, normal et transparence ensemble.
4. **Séparer les éléments architecturaux.** Vitrage, cadres, brise-soleil, dalles, jardinières et mobilier doivent rester distinguables pour permettre les corrections.
5. **Garder V01 intacte.** Les essais de matériaux et les optimisations doivent se faire sur une copie de travail V02.

## 5. Étape technique suivante

Ouvrir une copie du GLB dans Blender 5.x et relever, pour chaque bâtiment identifiable :
- nom des objets et hiérarchie ;
- matériaux affectés et textures effectivement liées ;
- nombre de surfaces et de matériaux par objet ;
- dimensions et orientation ;
- présence de vitrage séparé, cadres, brise-soleil, dalles et éléments décoratifs.

Exporter ensuite un inventaire CSV/JSON des objets et matériaux, puis comparer les façades aux références photographiques. Aucun nouveau bâtiment ne doit être ajouté avant ce rapprochement.

## 6. État

- [x] Arborescence des ressources du dépôt inspectée.
- [x] Familles de matériaux recensées.
- [x] GLB V01 localisé et taille vérifiée dans Git.
- [ ] Matériaux effectivement affectés aux maillages identifiés.
- [ ] Dimensions, triangles et hiérarchie du GLB mesurés.
- [ ] Contrôle visuel Blender/Godot réalisé.
- [ ] V02 préparée et comparée à V01.

Aucune modification du GLB, aucun remplacement de bâtiment et aucun placement géographique n'ont été effectués dans cet audit.
