# Baie des Rois — Références photographiques V02

Branche : `main`  
Modèle source conservé sans modification : `baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb`  
Objectif : identifier chaque bâtiment du GLB à partir de sources réelles avant toute correction géométrique ou matérielle.

## 1. Références confirmées et correspondances candidates

### Siège du FGIS — référence réelle confirmée
- Source institutionnelle FMCT : https://fmct-gabon.com/
- Présentation architecturale du projet : https://www.zuo-architecture.com/projets/siege-du-fgis/
- Photographies publiées : https://fr.infosgabon.com/gabon-le-fgis-sinstalle-a-la-baie-des-rois/
- Description institutionnelle : bâtiment R+6, environ 4 000 m², livré en 2023, matériaux renouvelables et conception environnementale.
- Signature visuelle à reproduire : volume contemporain courbe, façade avec lames verticales brun bois, trame régulière de fenêtres derrière les lames, rez-de-chaussée largement vitré, espaces extérieurs et plantations.
- Correspondance GLB : le groupe `CLAUD` est un candidat à comparer visuellement (24 maillages, environ 60 × 43 m, hauteur relevée d'environ 21 m, terrasses courbes et lames verticales bois). **L'identité n'est pas encore confirmée** : le nom interne CLAUD ne prouve pas qu'il s'agit du FGIS.

### Siège COMILOG — référence architecturale du concepteur
- Page du projet de l'architecte Maissa : https://www.maissa.art/projects/comilog-libreville
- Présentation détaillée : https://archinect.com/maissaarchitectures/project/comilog-headquarters-la-baies-des-rois-libreville
- Vidéo du projet : https://vimeo.com/678537584
- Signature architecturale décrite par le concepteur : enveloppe extérieure à double peau, environ 470 cadres triangulaires en padouk, façades principales protégées du soleil, vitrage intérieur continu, volume en partie surélevé et espaces abrités au rez-de-chaussée.
- Correspondance GLB : `NW_Siege_COMILOG_Chantier` est un candidat d'après son nom, mais l'inventaire le décrit comme un volume de chantier. Il faut vérifier si sa géométrie correspond au projet architectural et distinguer le projet conçu de l'état réellement construit. Ne pas inventer une façade achevée si les photos de l'état réel ne la confirment pas.

## 2. Autres bâtiments présents dans le GLB — identité à établir

Les noms ci-dessous viennent de l'inventaire technique du GLB. Ils ne constituent pas des identifications officielles.

| Groupe / objet GLB | État de l'identification | Action avant correction |
|---|---|---|
| `Complexe_Baie_des_Rois_Nord` | Non identifié avec certitude ; maillages de béton, dalles, balcons, fenêtres et éléments de chantier | Rechercher des vues frontales et aériennes récentes ; identifier parcelle et opérateur |
| `NW_Complexe_King_Bay_Center` | Nom interne seulement | Vérifier l'appellation réelle et les façades sur photos |
| `NW_Immeuble_Courbe_Rives` | Nom interne seulement | Rechercher des vues depuis la promenade et depuis la rue |
| `Immeuble_Est_1` | Non identifié | Comparer les vitrages bleutés et brise-soleil bronze à des photos |
| `Immeuble_Est_2` | Non identifié | Comparer les bandeaux, vitrages teal et meneaux aux photos |
| `Tour_1` et `Tour_2` | Structures explicitement provisoires/hypothétiques dans le GLB | Ne pas les présenter comme bâtiments livrés ; vérifier les projets et leur état actuel |
| `Batiment_FGIS_OSM_1126664274` | Repères Empty sans géométrie dans la V01 | Ne pas compter ce groupe comme bâtiment modélisé |

## 3. Références d'état et d'évolution du site
- Présidence du Gabon, visite des chantiers du 11 mars 2025 : https://presidence.ga/2025/03/11/le-chef-de-letat-effectue-une-visite-de-chantiers-sur-la-facade-maritime-du-champ-triomphal/
- Gouvernement du Gabon, visite de chantier du 27 août 2025 : https://gouvernement.ga/2025/08/27/avancement-du-chantier-de-la-baie-des-rois-le-ministre-des-travaux-publics-reaffirme-lengagement-de-letat/
- Site officiel FMCT : https://fmct-gabon.com/

Les photographies de chantier et les rendus architecturaux ne doivent pas être confondus. Chaque bâtiment doit être documenté avec sa date et son état : projet, chantier, livré ou transformé.

## 4. Procédure de correction V02
1. Conserver le GLB V01 comme sauvegarde immuable.
2. Faire des captures séparées de chaque groupe du GLB avec son nom et son orientation.
3. Associer chaque groupe à une référence réelle seulement si plusieurs indices concordent (silhouette, nombre de niveaux, position, façade).
4. Corriger d'abord les volumes et proportions, puis les détails de façade.
5. Refaire les matériaux propres à chaque bâtiment : béton, enduit, bois/padouk, aluminium, verre et garde-corps.
6. Vérifier les UV, normales, transparences, reflets et rendu sous éclairage Godot.
7. Prévoir LOD et instancing pour les détails répétitifs afin de préserver les performances sur les PC modestes.

## 5. Limite de cette version
Ce document consigne les premières références web et les correspondances candidates. Il ne signifie pas que les maillages du GLB ont déjà été modifiés. Aucune identité incertaine ne doit être transformée en certitude et aucune modification géométrique ne doit être faite avant comparaison visuelle.
