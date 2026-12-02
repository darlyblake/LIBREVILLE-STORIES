# Recherche de modèles 3D de bâtiments — Libreville et Gabon

**Date de recherche :** 1er décembre 2026  
**Objectif :** repérer des maquettes de bâtiments, modèles de ville, projets architecturaux et sources de modèles réutilisables dans LIBREVILLE STORIES.

## Résultat synthétique

La recherche a identifié :
- une maquette 3D générable de Libreville, téléchargeable en GLB/OBJ, mais construite principalement à partir des bâtiments, routes et eaux OpenStreetMap ;
- un modèle Blender commercial intitulé « Libreville - Gabon », dont la fiche indique explicitement que les bâtiments ne sont pas texturés ;
- des reconstructions architecturales documentées à Libreville (Résidence Batterie 4) et des rendus de projets administratifs ou tertiaires ;
- des prestataires locaux capables de produire des maquettes numériques depuis plans, croquis et relevés.

**Conclusion :** il existe des bases 3D utiles et des références visuelles locales, mais la recherche n'a pas confirmé de bibliothèque publique gratuite de modèles détaillés, prêts à intégrer, des bâtiments administratifs emblématiques de Libreville (Présidence, Sénat, Assemblée nationale, Cour constitutionnelle, RTG, etc.). Les pages de rendus et de projets ne garantissent pas la disponibilité des fichiers sources.

## 1. Maquettes de Libreville déjà générables

### TerraPrinter — maquette 3D de Libreville
- Page : https://terraprinter.com/fr/maps/libreville/
- Formats annoncés : STL, 3MF, GLB et OBJ.
- La page décrit une zone d'environ 3 km de large, avec terrain, rues, eau et bâtiments issus d'OpenStreetMap.
- Les hauteurs réelles ne sont présentes que lorsqu'elles sont renseignées dans les données cartographiques.
- Usage recommandé : référence volumétrique de quartier, contrôle d'implantation et comparaison avec notre fond SIG.
- Limite : ce n'est pas une photogrammétrie des façades ni un modèle architectural détaillé bâtiment par bâtiment. Les volumes issus d'OSM peuvent être simples et génériques.
- Licence : vérifier les conditions des données OSM (ODbL) et les conditions du service avant redistribution ou intégration commerciale.

### CGTrader — « Libreville - Gabon 3D model »
- Page : https://www.cgtrader.com/3d-models/architectural/architectural-street/libreville
- Fichier annoncé : Blender (.blend), environ 22 Mo.
- Fiche publiée le 15 février 2021 ; prix affiché lors de la recherche : 15 USD.
- La description indique que le sol est texturé mais que **les bâtiments ne sont pas texturés**.
- Usage recommandé : examiner comme base de placement/volumes ou référence, après achat éventuel et inspection du fichier.
- Limite : ne pas le considérer comme un pack de bâtiments détaillés et texturés. Vérifier la licence, les coordonnées, l'échelle, les objets et la qualité avant toute intégration.

## 2. Modèles architecturaux réels ou rendus de projets à Libreville

### Résidence Batterie 4 — Orizon Interactive
- Page : https://orizoninteractive.com/residence-bat-4/
- Le projet documente une reconstruction 3D de villas duplex et triplex à Batterie 4, réalisée à partir de mesures sur site et de photographies.
- Les prestations mentionnées comprennent modélisation, textures, rendus HD et visite virtuelle.
- Intérêt : référence locale concrète pour les proportions, façades, matériaux et architecture résidentielle.
- Limite : la page présente le travail et les rendus ; elle ne propose pas de téléchargement public du modèle 3D source.

### Direction Administrative du Gabon — portfolio AUD Architectes
- PDF : https://www.architectes-pour-tous.fr/sites/cnoa/files/2024-01/field_portfolio/29219-book-ajgd.pdf
- Le portfolio contient des vues architecturales 3D d'un projet de Direction Administrative à Libreville.
- Intérêt : références visuelles de volumes administratifs, façades vitrées, organisation du site et aménagement paysager.
- Limite : rendu de projet, pas fichier 3D téléchargeable identifié ; vérifier si le projet représenté correspond à un bâtiment construit et à son état actuel.

### Immeuble de bureaux R+10 — Cabinet JBA Architecture
- Page : https://architecture-jba.com/projets/immeuble-de-bureaux-r10
- Projet présenté comme « projet vision » à Libreville, avec rendus 3D et plans/croquis.
- Intérêt : référence de typologie tertiaire et de façade contemporaine.
- Limite : ce n'est pas la preuve d'un bâtiment existant ni d'un modèle source librement téléchargeable.

### Cité Administrative — maquette de projet
- Article : https://depeches241.com/?p=17754
- Article du 8 avril 2024 montrant la présentation d'une maquette de la future Cité Administrative.
- Intérêt : piste de documentation architecturale et institutionnelle à rechercher plus en détail.
- Limite : maquette photographiée dans un article ; aucun fichier Blender/FBX/OBJ/GLB public n'a été identifié dans cette recherche.

## 3. Pistes de modélisation et de données ouvertes

### OpenStreetMap — Simple 3D Buildings
- Documentation : https://wiki.openstreetmap.org/wiki/Simple3DBuildingsV1
- OSM permet de décrire les hauteurs, niveaux, formes de toitures, matériaux et couleurs par balises ; les moteurs reconstruisent ensuite des volumes 3D à partir des empreintes.
- Intérêt : enrichir nos bâtiments procéduraux avec des données structurées plutôt que conserver uniquement des extrusions génériques.
- Limite : ce schéma ne fournit pas automatiquement les façades photoréalistes ou les modèles architecturaux détaillés.

### map2stl — génération de maquettes de lieux
- Dépôt : https://github.com/albertomors/map2stl
- Outil libre qui produit des maquettes à partir de données OSM et de données de terrain ; export annoncé en GLB/glTF, STL et 3MF.
- Intérêt : autre moyen de fabriquer une maquette de contrôle à partir d'une zone précise.
- Limite : les modèles détaillés officiels ne sont disponibles que pour certaines villes disposant de données publiées ; ne pas confondre cette fonctionnalité avec une reconstruction automatique fidèle de Libreville.

### Éditeur OSM Simple 3D
- Dépôt : https://github.com/FelisPimeja/osm-simple3d-editor
- Éditeur web des bâtiments OSM selon le schéma Simple 3D Buildings, avec niveaux, toitures, couleurs et parties de bâtiment.
- Intérêt : améliorer progressivement les attributs de certains bâtiments OSM qui servent de base à notre ville.
- Limite : édition de volumes paramétriques, pas acquisition de façades réelles.

## 4. Prestataires locaux et sources de références

### SABMA Digital — Libreville
- Page : https://sabmadigital.com/ga/services/visualisation-3d/modelisation-3d/
- Présente des services de maquettes numériques de bâtiments depuis plans DWG, Revit, PDF, croquis ou relevés, avec exports OBJ, FBX et glTF annoncés.
- Intérêt : contact local possible si nous devons faire produire une maquette précise à partir de plans ou de photos.
- Limite : prestation sur devis, ce n'est pas une bibliothèque gratuite de modèles.

### B.E.G Bureau d'Étude Gabonais
- Page : https://beg-inge.com/
- Portfolio présentant notamment des rendus de villas et de bâtiments au Gabon.
- Intérêt : références architecturales locales et éventuel contact pour des maquettes sur commande.
- Limite : les pages de portfolio ne démontrent pas que les fichiers sources sont publics ou réutilisables.

## 5. Règles d'intégration dans LIBREVILLE STORIES

Ne pas importer directement un modèle trouvé sur Internet sans contrôle. Pour chaque ressource, enregistrer :
1. URL source, auteur et date de consultation ;
2. licence exacte et preuve d'autorisation d'utilisation dans un jeu ;
3. format réel du fichier (GLB/glTF, FBX, OBJ, BLEND, IFC, etc.) ;
4. dimensions, unités, orientation et géoréférencement ;
5. qualité des matériaux et textures, présence des UV ;
6. niveau de détail, nombre de polygones, collisions et possibilités de LOD ;
7. correspondance avec des photos récentes du bâtiment réel.

**Priorité d'intégration :**
- niveau A : modèle réel détaillé, géolocalisable et licence compatible ;
- niveau B : modèle architectural réel mais non géoréférencé, à recaler et vérifier ;
- niveau C : rendu de projet ou maquette photographiée, utilisable comme référence visuelle seulement ;
- niveau D : volume OSM/automatique, utile pour le remplissage urbain mais pas pour les monuments.

## 6. Prochaine vague de recherche

Chercher séparément les fichiers sources ou les détenteurs de maquettes pour :
- Palais de la Rénovation / Présidence ;
- Sénat et Assemblée nationale ;
- Cour constitutionnelle ;
- RTG ;
- Primature et ministères ;
- CHU et bâtiments hospitaliers ;
- Baie des Rois et grands ensembles récents ;
- bâtiments historiques du centre-ville.

Pour les bâtiments administratifs, privilégier les plans publics, appels d'offres, dossiers d'architectes, portfolios, visites virtuelles et photographies de terrain. Une image de rendu n'est jamais considérée comme un modèle 3D récupérable.

## Sources consultées

Les fiches et descriptions ci-dessus sont issues des pages liées dans chaque section. Les disponibilités, prix et licences peuvent évoluer ; les vérifier au moment du téléchargement ou de l'achat.
