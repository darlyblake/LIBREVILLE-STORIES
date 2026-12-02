# Inventaire des modèles 3D et données géospatiales de Libreville

Date de vérification : 1er décembre 2026

## Conclusion

Il existe déjà des ressources publiques et institutionnelles décrivant Libreville en 3D ou permettant de produire une représentation 3D. En revanche, aucune source consultée ne prouve à ce stade qu'un modèle complet, récent, détaillé, téléchargeable et librement réutilisable de toute la commune administrative de Libreville soit disponible directement en GLB/FBX/OBJ avec les bâtiments, routes, ponts et relief prêts pour Godot.

Il faut distinguer :
- **MNT/MNS** : surface d'altitude du sol ou de la surface observée ; utile pour le relief, pas une ville 3D complète.
- **BD TOPO 3D** : objets géographiques vectoriels structurés avec attributs 3D ; ce n'est pas nécessairement un maillage de ville prêt à importer dans Godot.
- **Maquette imprimable** : représentation simplifiée de bâtiments, rues et eau sur une zone limitée ; utile comme référence, pas forcément adaptée à un jeu.
- **Jumeau numérique Cesium/3D Tiles** : visualisation web potentielle ; il faut vérifier disponibilité réelle des tuiles, couverture, licence et possibilité d'extraction/intégration.

## Ressources trouvées

### 1. TerraPrinter — maquette 3D de Libreville

Page : https://terraprinter.com/fr/maps/libreville/

La page annonce une maquette de Libreville construite à partir de :
- bâtiments, rues et eau issus d'OpenStreetMap ;
- hauteurs de bâtiments réelles lorsque renseignées dans OSM ;
- Copernicus GLO-30 pour l'altitude, avec Mapzen Terrain Tiles en secours ;
- exports annoncés : STL, 3MF, GLB et OBJ.

Limite importante : la page indique une zone modélisée d'environ 3 km de large. Ce n'est donc pas une preuve de couverture de toute la commune de Libreville ni de notre périmètre complet. La page présente aussi le modèle comme une maquette imprimable sur socle ; il faut tester le GLB/OBJ, sa géoréférence, son niveau de détail, ses matériaux, ses séparations de couches et sa licence avant toute intégration.

**Décision :** candidat pour un essai local sur une petite zone témoin, pas une base de remplacement de la carte du jeu.

### 2. Institut National de Cartographie du Gabon — BD TOPO et référentiels

Pages :
- https://incgabon.ga/108-expertises/241-nos-prestations/246-base-de-donnees-topographique/
- https://www.incgabon.ga/pourquoi-nous-choisir
- https://www.incgabon.ga/nos-produits
- https://www.incgabon.ga/projets

L'INC décrit une BD TOPO en objets vectoriels 3D structurés, avec notamment routes, hydrographie, bâtiments, végétation, orographie, structure administrative, points d'intérêt et toponymes. L'INC indique aussi détenir des courbes de niveau et une base topographique nationale ; ses pages mentionnent une migration vers une précision de 50 cm pour certaines données/cartographies urbaines. Il ne faut pas interpréter cette précision comme une garantie uniforme de chaque objet ou de l'altitude de chaque route : demander les métadonnées du jeu de données précis.

Le catalogue de l'INC annonce également des orthophotoplans urbains, des plans de villes à différentes échelles, des cartes topographiques et des points géodésiques. Un projet de carte d'occupation des sols du Grand Libreville au 1:5 000 est mentionné comme en cours ; son emprise comprend Libreville, Owendo, Akanda et Ntoum, donc il faudra isoler notre commune.

Contact publié : infos@incgabon.gouv.ga ; +241 61 00 39 04 ; +241 11 73 19 30.

**Décision :** priorité numéro un pour demander les données sources et leurs conditions de réutilisation dans un jeu vidéo commercial ou non commercial.

À demander précisément :
1. limite administrative officielle de la commune de Libreville et limites d'arrondissements ;
2. BD TOPO 3D et schéma des attributs/hauteurs ;
3. MNT et, si disponible, modèle numérique de surface (MNS) ;
4. courbes de niveau, points cotés et référentiel altimétrique ;
5. orthophotoplan le plus récent ;
6. axes routiers, ouvrages d'art, ponts, murs de soutènement et hydrographie ;
7. année, résolution, précision planimétrique et altimétrique, CRS, datum vertical, licence, tarifs et autorisation d'intégration dans un jeu.

### 3. UGEO / Université — visualisation urbaine Cesium

Page : https://ugeo.univga.com/urbanisme/

La page décrit un « Digital Twin — Libreville 3D », avec une modélisation LOD2 des bâtiments via CesiumJS + 3D Tiles, un DEM SRTM 30 m et plus de 132 000 empreintes de bâtiments OSM. Elle précise toutefois que l'intégration Cesium est « en cours » et mentionne un jeton Cesium Ion à activer pour la vue 3D complète.

**Décision :** piste de visualisation et de partenariat/recherche, mais pas un modèle téléchargeable confirmé. Ne pas supposer que les tuiles sont accessibles ou que les données sont exportables. Contacter l'équipe pour demander la couverture, les sources, l'état de disponibilité et les droits d'utilisation.

### 4. ICG — entreprise locale de géomatique et modélisation 3D

Page : https://icg-sa.com/

L'entreprise indique produire des modélisations 3D et des données géospatiales à partir de drones, d'équipements terrestres et de sources satellitaires. Elle se situe à Libreville.

**Décision :** prestataire potentiel pour obtenir des relevés ciblés ou un devis, notamment pour des carrefours, échangeurs et bâtiments emblématiques. Cela ne prouve pas qu'elle possède déjà un modèle 3D de toute Libreville.

## Stratégie retenue pour LIBREVILLE STORIES

Ne pas remplacer le monde actuel par une maquette imprimable ou un jumeau web sans contrôle. Conserver :
- le DEM SRTM étendu actuel comme base provisoire de relief ;
- le réseau routier OSM et les bâtiments déjà présents comme base de couverture ;
- les systèmes de streaming et de collisions Godot existants.

Procéder par comparaison et import sélectif :
1. tester un export TerraPrinter GLB/OBJ sur une petite zone témoin, si l'export est réellement disponible ;
2. comparer son relief avec notre DEM et les sources Copernicus/ALOS ;
3. demander à l'INC les données 3D et altimétriques de référence ;
4. vérifier la couverture stricte de la commune administrative et exclure Akanda/Owendo hors de notre périmètre ;
5. intégrer seulement les éléments vérifiés : terrain, bâtiments avec hauteur, ouvrages d'art, hydrographie et orthophotos de référence ;
6. convertir les données en tuiles/chunks adaptés à Godot, avec LOD, collisions simplifiées et streaming.

## Règles de prudence

- Une empreinte de bâtiment OSM n'est pas un bâtiment 3D détaillé.
- Une hauteur OSM absente ne doit pas être inventée.
- Un MNT de 30 m ne fournit ni la hauteur du tablier d'un pont, ni le profil exact d'une chaussée.
- Un modèle 3D web ou imprimable n'est pas automatiquement libre de réutilisation dans un jeu.
- Ne jamais confondre Grand Libreville et commune administrative de Libreville.
- Toute donnée importée doit conserver sa source, date, licence, système de coordonnées et précision.
