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


## 6. Vérifications complémentaires — décembre 2026

### King Bay Center — projet architectural distinct du FGIS
- Source architecte ZUO (version française) : https://www.zuo-architecture.com/projets/baie-des-rois/
- Source architecte ZUO (version anglaise, parcelle N2D) : https://www.zuo-architecture.com/en/projets/baie-des-rois/
- Le projet décrit un immeuble de bureaux et commerces d'environ 10 700 m², avec six niveaux (RDC + 5).
- Composition annoncée : socle commercial vitré, enveloppe blanche et protections solaires, étages supérieurs qui se réduisent progressivement aux angles, entrée marquée par un porche central en double hauteur, toiture équipée de panneaux photovoltaïques.
- Correspondance GLB : `NW_Complexe_King_Bay_Center` est un candidat cohérent par son nom, mais il reste à confronter à des vues du maillage et aux photographies de l'immeuble réellement construit. Ne pas attribuer automatiquement ce groupe au King Bay Center.

### État du développement immobilier — zone Nord
- Communiqué FGIS/FMCT du 11 janvier 2023 : https://www.fgis-gabon.com/news/the-fmct-continues-the-development-of-the-baie-des-rois-project-and-opens-up-new-perspectives-that-meet-environmental-requirements
- Reportage de juin 2023 sur les dix parcelles de la zone Nord : https://www.focusgroupemedia.com/la-baie-des-rois-a-libreville-emmanuel-edane-presente-le-schema-directeur-et-les-batiments-en-construction-sur-le-site/
- Reportage d'août 2023 : https://gabonactu.com/blog/2023/08/04/baie-des-rois-la-promenade-centre-bientot-ouverte-au-public/
- Visite de chantier publiée par le FGIS en mars 2026 : https://fr.linkedin.com/posts/fgis_visite-parlementaire-sur-le-site-de-la-baie-activity-7439321096279154688-QAZP
- La publication FGIS de mars 2026 indique le démarrage du chantier de l'hôtel Hilton et du centre commercial, ainsi que la progression de la tour de 52 étages jusqu'au 26e étage à cette date. Cette tour ne doit donc pas être représentée comme un immeuble achevé dans une scène située à cette période.
- Ces sources montrent que les noms de projets, les états de chantier et les volumes construits évoluent. Les références doivent être datées et chaque groupe GLB doit être associé à un état temporel explicite.

### Conséquence pour les groupes GLB
- `NW_Complexe_King_Bay_Center` : candidat King Bay Center, correspondance encore à valider.
- `CLAUD` : candidat FGIS, correspondance encore à valider par vues du mesh.
- `NW_Siege_COMILOG_Chantier` : candidat COMILOG, mais la référence Maissa reste un projet d'architecte / entrée de concours, pas une preuve de l'état as-built.
- `Tour_1` et `Tour_2` : ne pas les fusionner avec la tour de 52 étages signalée en chantier en 2026 sans preuve géométrique et géographique.
- Tous les autres groupes restent non identifiés tant que leur emplacement dans le plan masse et leur apparence ne concordent pas avec des photographies datées.

## 7. Sources principales consultées
- FMCT, fiche institutionnelle du siège FGIS : https://fmct-gabon.com/
- ZUO Architecture, siège FGIS : https://www.zuo-architecture.com/projets/siege-du-fgis/
- ZUO Architecture, Baie des Rois / King Bay Center : https://www.zuo-architecture.com/projets/baie-des-rois/
- Maissa Architectures, projet COMILOG : https://www.maissa.art/projects/comilog-libreville
- FGIS, point de situation sur les chantiers de mars 2026 : https://fr.linkedin.com/posts/fgis_visite-parlementaire-sur-le-site-de-la-baie-activity-7439321096279154688-QAZP


## 8. Références visuelles supplémentaires et état récent

### Photographies utilisables pour l'identification visuelle
- Siège du FGIS, vue extérieure de façade : https://www.union.sonapresse.com/fr/gabon-cinq-fonds-strategiques-pour-relancer-leconomie
- Siège du FGIS, photos de livraison / installation : https://fr.infosgabon.com/gabon-le-fgis-sinstalle-a-la-baie-des-rois/
- Vue aérienne d'un grand bâtiment en chantier avec promenade et équipements publics, publication FMCT (2025) : https://www.linkedin.com/feed/update/urn:li:activity:7377356084216270849/
- Série de photographies de chantier Baie des Rois (avril 2025), à utiliser pour les volumes et l'état du gros œuvre uniquement : https://www.gettyimages.com/
- La page officielle FMCT présente actuellement le site comme un projet de 40 hectares et annonce 18 chantiers en cours ; cette donnée décrit l'ensemble du projet, pas 18 bâtiments achevés : https://fmct-gabon.com/

### Identification de volumes de chantier — prudence
- Les photos aériennes et de chantier publiées en 2025 montrent plusieurs blocs en béton armé, avec dalles, poteaux et façades encore ouvertes. Elles peuvent aider à comparer l'implantation, le nombre de niveaux et la silhouette générale des groupes `Complexe_Baie_des_Rois_Nord`, `Immeuble_Est_1` et `Immeuble_Est_2`, mais ne suffisent pas à identifier les opérateurs ou les finitions.
- Le FGIS a signalé en mars 2026 le lancement du chantier Hilton et du centre commercial ainsi que la progression de la tour de 52 étages au 26e étage. Les objets génériques `Tour_1` et `Tour_2` ne peuvent être rattachés à ces projets sans position dans le plan masse et comparaison de silhouette.
- Une communication gouvernementale d'octobre 2025 évoque également un complexe immobilier de 22 000 m² porté par FB Group (hôtel, bureaux, appartements et loisirs). Ne pas confondre ce complexe avec le King Bay Center ou le siège du FGIS : https://gouvernement.ga/2025/10/23/forum-zero-dechet-le-ministre-mays-mouissi-et-fb-group-scellent-lengagement-eco-responsable-pour-le-projet-de-la-baie-des-rois/

### Règle de production
Pour chaque groupe du GLB, la fiche de validation doit désormais contenir :
1. Capture 3D du groupe, avec vues avant, arrière et aérienne.
2. Position approximative sur le plan masse.
3. Photo réelle datée depuis un angle comparable.
4. Nom du bâtiment uniquement si la correspondance est confirmée.
5. État temporel : projet / chantier / livré / en exploitation.
6. Liste des changements de géométrie et matériaux à effectuer.


## 9. Noms de projets supplémentaires confirmés — sans attribution géométrique prématurée

Les communications relatives à la visite présidentielle de mars 2025 citent explicitement le futur siège d'Eramet, la représentation de la Comilog, Orabank, ainsi que des ensembles résidentiels et commerciaux. Elles confirment la présence de ces programmes dans le développement de la Baie des Rois, mais ne donnent pas à elles seules une correspondance entre ces noms et les groupes techniques du GLB.
- Source : https://fr.infosgabon.com/gabon-le-chef-de-letat-visite-les-chantiers-de-la-baie-des-rois/
- En conséquence, aucun des groupes `Complexe_Baie_des_Rois_Nord`, `Immeuble_Est_1` ou `Immeuble_Est_2` ne doit être renommé Eramet, COMILOG ou Orabank sans contrôle de sa position et de sa silhouette.

### Tour de Libreville et calendrier
- Le ministère des Travaux publics indiquait le 31 août 2025 que six niveaux de la tour de 52 étages étaient construits : https://infrastructures.gouv.ga/2025/08/31/le-ministre-des-travaux-publics-et-de-la-construction-sur-le-site-de-la-baie-des-rois/
- Le FGIS indiquait le 13 mars 2026 que le gros œuvre avait atteint le 26e étage : https://fr.linkedin.com/posts/fgis_visite-parlementaire-sur-le-site-de-la-baie-activity-7439321096279154688-QAZP
- Ces deux points sont des états datés successifs. Pour une scène correspondant à décembre 2026, il faut obtenir une photo ou communication datée de fin 2026 avant de fixer le nombre de niveaux visibles. Ne pas extrapoler le rythme de chantier pour inventer un état final.

## 10. Script d'audit visuel — correction technique
Le fichier `outils/audit_visuel_batiments_baie_des_rois.py` a été remplacé par un vrai script Python exécutable dans Blender. La version précédente contenait une enveloppe Markdown et n'était donc pas exécutable telle quelle.
- Le script importe le GLB dans une scène Blender temporaire.
- Il exporte un CSV des meshes, dimensions, positions, bornes, sommets, faces et matériaux.
- Il exporte quatre vues par groupe (trois-quarts, face, arrière, dessus) et un JSON récapitulatif.
- Le GLB source n'est pas écrasé.
- Les groupes non reconnus sont isolés sous `A_VERIFIER_` plutôt que fusionnés arbitrairement.
- Le résultat reste un audit local à exécuter dans Blender ; aucune capture du GLB n'a encore été générée dans cet environnement et aucune géométrie du modèle n'a été retouchée.


## 11. Mise à jour de situation — entretien FMCT du 21 septembre 2026

Source : Financial Afrik, entretien avec Emmanuel Edane, ADG de la FMCT, publié le 21 septembre 2026 :
https://www.financialafrik.com/2026/09/21/emmanuel-edane-la-baie-des-rois-devrait-mobiliser-pres-de-800-milliards-de-fcfa-dinvestissements-immobiliers/

Éléments déclarés dans l'entretien :
- 14 chantiers en cours à la date de l'entretien ; plusieurs réalisations déjà livrées, dont le siège FGIS, les premiers VRD, une promenade, des kiosques commerciaux et des espaces publics.
- Zone Nord : viabilisation annoncée à 90 % ; Zone Centre : 30 % ; Zone Sud : prochaines phases à vocation principalement résidentielle.
- Le siège FGIS est opérationnel.
- Le siège Eramet-COMILOG est en phase de finalisation.
- Un immeuble de bureaux en construction doit notamment accueillir Bank of Africa.
- SUNU Assurances et Orabank sont annoncés comme futurs sièges, donc ne pas les représenter comme livrés sur la seule base de cette annonce.
- Tour de Libreville, Twist Tower, Tour H et hôtel Hilton font partie des programmes structurants. L'entretien décrit des tours de 56 et 32 étages en construction, et annonce le centre commercial et l'hôtel Hilton à l'horizon 2027.
- Le calendrier communiqué pour la viabilisation s'étend jusqu'en 2032 : Zone Nord 2028, Centre 2030, Sud 2032.

### Règle de temporalité pour LIBREVILLE STORIES
Ne pas mélanger les chiffres d'annonces antérieures et postérieures. La communication FGIS de mars 2026 évoquait la tour de 52 étages et son gros œuvre au 26e étage ; l'entretien FMCT de septembre 2026 évoque des tours de 56 et 32 étages. Pour une représentation au temps présent de décembre 2026, utiliser la source la plus récente comme état de programme, mais ne pas inventer le nombre d'étages effectivement construits au 8 décembre 2026 sans photo ou mise à jour datée. Le modèle doit permettre un état temporel cohérent (par exemple 2026 chantier / 2027 / futur achevé) plutôt qu'une finition arbitraire.

### Conséquence sur l'identification des objets existants
Ces informations actualisent le tableau d'identification mais ne prouvent pas encore les correspondances entre noms de projets et meshes du GLB. Les candidats `CLAUD`, `NW_Siege_COMILOG_Chantier`, `NW_Complexe_King_Bay_Center`, `Immeuble_Est_1`, `Immeuble_Est_2`, `Tour_1` et `Tour_2` restent à comparer à leurs coordonnées, empreintes au sol et vues 3D. Aucun renommage ou remodelage n'est autorisé sur la seule base de cette liste.


## 12. Compléments architecturaux — vérification croisée de décembre 2026

### King Bay Center — critères visuels de comparaison
La fiche du concepteur ZUO précise les éléments suivants pour le projet de la parcelle N2D :
- Immeuble tertiaire et commercial de 10 700 m², organisé en six niveaux (RDC + 5).
- Socle de rez-de-chaussée transparent avec vitrines ouvertes sur la rue ; les étages supérieurs forment une enveloppe blanche qui se réduit progressivement vers les angles.
- Porche d'entrée central en double hauteur, en retrait sous les volumes supérieurs.
- Brise-soleil horizontaux et verticaux adaptés à l'orientation des façades ; enveloppe en aluminium laqué ou panneaux composites.
- Panneaux photovoltaïques prévus en toiture ; stationnement en sous-sol et en surface.
- Sources du concepteur : https://www.zuo-architecture.com/projets/baie-des-rois/ et https://www.zuo-architecture.com/en/projets/baie-des-rois/

**Test pour le groupe `NW_Complexe_King_Bay_Center` :** vérifier le socle commercial, la grande découpe d'entrée, le retrait progressif des niveaux supérieurs et la peau blanche à brise-soleil. Si ces marqueurs sont absents du mesh, le groupe ne représente pas fidèlement le projet, même si son nom interne semble correspondre. Les images de projet de l'architecte sont des références de conception ; elles ne prouvent pas à elles seules l'état construit en décembre 2026.

### Siège FGIS — documentation du maître d'œuvre
La fiche de référence du Groupe Projex présente le siège comme un immeuble de bureaux de 4 000 m², livré en 2024 selon cette fiche, en R+5, avec des lames verticales en bois lamellé-collé d'essence locale. Cette nomenclature diffère du R+6 annoncé par certaines communications institutionnelles ; conserver le décompte architectural réel visible sur les photographies et ne pas trancher le nombre de niveaux à partir d'une seule source.
- Fiche Projex avec photographies : https://www.groupe-projex.fr/wp-content/uploads/2022/03/Presentation-PROJEX-AFRIQUE-DE-L-OUEST-GROUPE-PROJEX.pdf#page=30
- Fiche ZUO : https://www.zuo-architecture.com/projets/siege-du-fgis/

### COMILOG — séparer projet de concours et bâtiment réalisé
La page Maissa Architectures indique explicitement le statut « Competition Entry ». Les 470 cadres triangulaires en padouk, la double peau et le volume partiellement surélevé décrivent donc une proposition architecturale. Ne pas considérer ces caractéristiques comme une photographie contractuelle du siège construit.
- https://www.maissa.art/projects/comilog-libreville
- https://archinect.com/maissaarchitectures/project/comilog-headquarters-la-baies-des-rois-libreville

La FMCT indiquait en septembre 2026 que le siège Eramet-COMILOG était en phase de finalisation. Il faut donc obtenir des photographies récentes de l'ouvrage réel avant de corriger `NW_Siege_COMILOG_Chantier` en reprenant le rendu de concours.

### Banque, assurances et projets à ne pas confondre
L'entretien FMCT publié le 21 septembre 2026 indique :
- un immeuble de bureaux en construction destiné notamment à Bank of Africa ;
- SUNU Assurances et Orabank annoncés comme futurs sièges ;
- le siège Eramet-COMILOG en finalisation.
Source : https://www.financialafrik.com/2026/09/21/emmanuel-edane-la-baie-des-rois-devrait-mobiliser-pres-de-800-milliards-de-fcfa-dinvestissements-immobiliers/

Ces noms permettent de préparer l'identification, mais ne suffisent pas à attribuer `Immeuble_Est_1`, `Immeuble_Est_2` ou `Complexe_Baie_des_Rois_Nord`. Il faut d'abord relever leur position exacte, leur empreinte au sol, leur nombre de niveaux et les confronter à des photos datées.

### Tours : distinguer les programmes
- La Tour de Libreville est associée au programme de FB Group et à une tour mixte annoncée autour de 50 à 56 niveaux selon les communications et dates consultées. Les chiffres doivent toujours être accompagnés de leur date et de leur source.
- La Twist Tower est répertoriée comme un autre projet, distinct, autour de 33 niveaux dans les bases spécialisées ; confirmer son implantation et son architecture avec une source du promoteur ou du concepteur avant toute modélisation.
- La Tour H est un programme séparé, annoncé en forme de H, sur une emprise de 20 000 m² et avec deux ailes de 26 et 30 étages selon la Présidence. Ne pas la confondre avec la Tour de Libreville.
Sources : https://presidence.ga/2025/03/11/le-chef-de-letat-effectue-une-visite-de-chantiers-sur-la-facade-maritime-du-champ-triomphal/ ; https://www.gabonreview.com/libreville-des-nouvelles-de-la-tour-h/

### Plan masse et coordonnées — demande de référence prioritaire
L'ANAC rapporte que la FMCT devait lui transmettre le plan d'aménagement 3D avec les coordonnées précises des bâtiments. Cela confirme que le plan masse géoréférencé est la pièce déterminante pour rattacher sans erreur les objets GLB aux parcelles.
Source : https://anacgabon.org/reunion-anac-fmct-encadrer-les-constructions-autour-de-laeroport-de-libreville/

Tant que ce plan géoréférencé n'est pas disponible dans le dépôt ou auprès d'une source publique, les groupes du GLB restent des candidats. Ne pas inventer de coordonnées ni réaffecter un bâtiment en fonction du seul nom technique.


## 13. Corrections importantes après vérification des sources — décembre 2026

### COMILOG — référence du programme réel publiée par la FMCT
Le rapport annuel FMCT 2024 décrit le siège social COMILOG comme un immeuble tertiaire **R+3**, avec au rez-de-chaussée un musée ainsi que des services et commerces de proximité. Le programme vise l'autonomie énergétique, l'architecture bioclimatique, la réduction de l'empreinte carbone et la valorisation des ressources locales.
- Rapport annuel FMCT 2024, pages 30–31 : https://www.fichier-pdf.fr/2025/09/02/facade-maritime-du-champ-triomphal-2024---fmct--/
- L'entretien FMCT de septembre 2026 indique que le siège Eramet-COMILOG est en phase de finalisation.

**Conséquence pour `NW_Siege_COMILOG_Chantier` :** la référence de concours Maissa (470 cadres triangulaires en padouk) ne doit pas être utilisée comme vérité géométrique du bâtiment réalisé. Le programme FMCT R+3 est une source plus directement liée au bâtiment effectivement développé. Il reste nécessaire de comparer les photos récentes et le mesh pour connaître la façade réellement exécutée. Le volume doit prévoir un rez-de-chaussée public / musée, si la correspondance du groupe est confirmée.

### King Bay Center — plusieurs fiches de projet divergent
- La page ZUO présente un projet de 10 700 m², R+5, avec enveloppe blanche et porche central : https://www.zuo-architecture.com/projets/baie-des-rois/
- Le document de présentation AIVP 2024 identifie la parcelle N3b comme King Bay Center, un immeuble de bureaux R+5 de 6 000 m², avec commerces au rez-de-chaussée, promoteur Africa Bright Development / FMCT, architecte Quantus Group, livraison alors prévue au deuxième trimestre 2024 : https://aivp-rufenacht-prize.org/wp-content/uploads/2024/07/PAR2024_Libreville_doc1.pdf#page=31
- Une page d'ingénierie géotechnique mentionne également un projet King Bay Center R+5 avec sous-sol à la Baie des Rois : https://pyrmd-eng.com/projets-1

Ces informations peuvent correspondre à des versions différentes du projet, à des lots distincts ou à une évolution de conception. **Ne pas fusionner automatiquement les caractéristiques des deux fiches**. La parcelle N3b et le plan masse doivent être rapprochés du groupe `NW_Complexe_King_Bay_Center`, puis les photos de l'ouvrage livré doivent primer sur les rendus de faisabilité.

### Twist Tower — risque de confusion avec une tour homonyme à Anvers
Une recherche sur « Twist Tower » renvoie aussi vers un projet résidentiel situé à Anvers, en Belgique, conçu par BINST Architects et KAAN Architecten. Son site officiel décrit 23 étages et des appartements ; ce n'est pas une référence de l'immeuble de Libreville.
- Site officiel de la tour d'Anvers : https://www.twist-tower.com/fr/architecture/
- Page architecturale décrivant explicitement le projet à Anvers : https://www.architectura.be/fr/projets/twist-tower/

Pour la Baie des Rois, l'entretien FMCT de septembre 2026 cite bien un programme nommé Twist Tower parmi les projets du site, mais les sources consultées ne permettent pas encore de confirmer son architecture ni son nombre exact d'étages. **Ne pas réutiliser les images, la géométrie ou les matériaux de la Twist Tower d'Anvers.** La fiche spécialisée L2B évoque un chantier à Libreville et des coordonnées GPS, mais ses informations de hauteur ne sont pas cohérentes avec d'autres fiches ; considérer ces coordonnées comme un indice à vérifier, pas comme un relevé cadastral : https://nxt.l2b.co.za/projects/la-baie-des-rois-gabon-twist-tower/37053

### Bank of Africa — nouvel indice sur l'état du bâtiment
Un intervenant se présentant comme responsable technique et maître d'ouvrage a publié sur LinkedIn une annonce de remise officielle des clés aux représentants de Bank of Africa à la Baie des Rois, marquant le début des aménagements intérieurs et extérieurs. Cette publication est un indice récent de livraison du bâtiment-support, mais ce n'est pas une source architecturale officielle ni une preuve d'ouverture de l'agence.
- Publication LinkedIn relayée dans les résultats de recherche : https://ga.linkedin.com/in/leon-linares-nama-801864212
- La FMCT indiquait encore en septembre 2026 qu'un immeuble de bureaux en construction devait accueillir Bank of Africa.

Pour le modèle, distinguer la coque architecturale (façades, niveaux, structure) des aménagements intérieurs de la banque. Ne pas inventer le logo, les enseignes, l'entrée ou le plan intérieur sans photographie vérifiable.

### Priorité de validation mise à jour
1. Obtenir ou reconstituer le plan masse avec parcelles et coordonnées officielles ; l'ANAC indique que la FMCT devait transmettre un plan 3D géoréférencé.
2. Associer les groupes GLB aux parcelles, et non aux noms techniques.
3. Comparer les volumes aux photographies datées de l'état construit.
4. Pour COMILOG, utiliser le programme FMCT R+3 comme base fonctionnelle, et non le rendu de concours Maissa.
5. Pour King Bay Center, résoudre l'écart entre les fiches ZUO (10 700 m²) et AIVP (6 000 m²) avant de figer les proportions.
6. Exclure totalement les images et le modèle de la Twist Tower d'Anvers.


## 14. Repérage géographique et contrôle du plan masse — complément décembre 2026

### Plan directeur 3D : pièce officielle identifiée, mais non récupérée publiquement
L'article de l'ANAC consacré à sa réunion avec la FMCT confirme explicitement que la FMCT devait mettre à disposition de l'ANAC le plan d'aménagement 3D avec les coordonnées précises des bâtiments. Le même article décrit trois zones : résidentielle (3 à 20 étages), business (10 à 25 étages) et mixte (35 parcelles, dont 12 attribuées à la date de l'article).
- Source ANAC : https://anacgabon.org/reunion-anac-fmct-encadrer-les-constructions-autour-de-laeroport-de-libreville/

**État de récupération :** le plan 3D géoréférencé n'a pas été retrouvé en téléchargement public pendant cette vérification. L'article prouve son existence comme document de coordination annoncé, mais ne donne pas le fichier ni les coordonnées des lots. Ne pas reconstruire un faux plan masse à partir de la seule carte web.

### King Bay Center : point cartographique indicatif
OpenStreetMap / Mapcarta répertorie un objet nommé King Bay Center à environ **0.40460° N, 9.43204° E**, identifié comme immeuble de bureaux de six niveaux. Ce point est utile pour vérifier le secteur général et le voisinage, mais il ne remplace pas un relevé cadastral ni le plan parcellaire officiel.
- Source cartographique : https://mapcarta.com/W1221771460
- Identifiant OSM indiqué : way 1221771460
- Coordonnées à traiter comme **indicatives**, à ne pas utiliser seules pour déplacer le mesh ou implanter les fondations du bâtiment dans le jeu.

La fiche ZUO décrit le King Bay Center comme le projet de la parcelle N2D de la Zone Nord, mitoyen du futur siège FGIS et de ses filiales. Le document AIVP 2024 désigne pour sa part la parcelle N3b comme King Bay Center et attribue le projet à Africa Bright Development / FMCT et Quantus Group, avec 6 000 m² et une livraison prévue au T2 2024. Cette divergence de désignation de parcelle doit être résolue avec le plan FMCT : ne pas choisir arbitrairement N2D ou N3b.
- ZUO : https://www.zuo-architecture.com/projets/baie-des-rois/
- AIVP : https://aivp-rufenacht-prize.org/wp-content/uploads/2024/07/PAR2024_Libreville_doc1.pdf#page=31

### État des bâtiments et travaux : chiffres à dater
L'entretien FMCT du 21 septembre 2026 indique 14 chantiers en cours au total, et distingue dans sa réponse sur les bâtiments 10 bâtiments actuellement en construction sur les 40 hectares. Il mentionne aussi deux tours de 56 et 32 étages en construction, le FGIS opérationnel, le siège Eramet-COMILOG en finalisation, un immeuble de bureaux destiné notamment à Bank of Africa, et les projets de sièges SUNU et Orabank.
- Source : https://www.financialafrik.com/2026/09/21/emmanuel-edane-la-baie-des-rois-devrait-mobiliser-pres-de-800-milliards-de-fcfa-dinvestissements-immobiliers/

Les chiffres « 14 chantiers » et « 10 bâtiments » ne sont pas nécessairement contradictoires : ils peuvent compter des catégories de travaux différentes. Pour le modèle, ne pas traduire 14 chantiers en 14 immeubles.

### Correction de superficie
Le périmètre du projet est de **40 hectares**, confirmé par l'entretien FMCT de septembre 2026 et les communications du FGIS. Une page gouvernementale du 27 août 2025 affiche « 400 hectares », chiffre incohérent avec les autres sources institutionnelles et les 40 hectares répétés par la FMCT. Traiter « 400 hectares » comme une probable erreur de publication et ne pas l'utiliser dans les dimensions du monde de jeu.
- FMCT / entretien Financial Afrik : https://www.financialafrik.com/2026/09/21/emmanuel-edane-la-baie-des-rois-devrait-mobiliser-pres-de-800-milliards-de-fcfa-dinvestissements-immobiliers/
- Page gouvernementale affichant 400 hectares : https://gouvernement.ga/2025/08/27/avancement-du-chantier-de-la-baie-des-rois-le-ministre-des-travaux-publics-reaffirme-lengagement-de-letat/

### COMILOG : ne pas confondre les sièges de Moanda et Libreville
Les résultats récents du site officiel COMILOG incluent un « projet de construction du siège social d'Eramet Comilog à Moanda ». Cette référence concerne Moanda, pas le siège de la Baie des Rois à Libreville. Ne pas utiliser ses rendus ou photographies pour texturer le bâtiment de Libreville.
- Site officiel COMILOG : https://comilog.eramet.com/comilog/medias/actualites/
- État du siège de Libreville : entretien FMCT du 21 septembre 2026, qui le décrit en phase de finalisation.

### Règles d'implantation dans le jeu
1. Utiliser le plan FMCT géoréférencé comme référence prioritaire dès qu'il est obtenu.
2. Jusqu'à réception de ce plan, conserver les positions du GLB source et annoter les coordonnées OSM uniquement comme indices externes.
3. Ne pas ajuster l'échelle du quartier en se basant sur le chiffre isolé de 400 hectares ; la surface de référence du projet est 40 hectares.
4. Pour chaque bâtiment, enregistrer séparément le nom du projet, le promoteur, l'architecte, le numéro de parcelle, les coordonnées WGS84, la date de la photographie et l'état temporel.
