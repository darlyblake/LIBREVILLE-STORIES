# Fiche de relevé — Échangeur PK5

Mise à jour : 26 novembre 2026

## Identification cartographique

- Nom OSM : Echangeur PK5
- Objet : way 1435847292
- Type OSM : polygone fermé
- Tags : `man_made=bridge`, `bridge=viaduct`, `bridge:structure=beam`
- Repère géographique approximatif : 0.4079 N, 9.4691 E
- Source : couche `data/osm/extended/bridges.geojson`, © OpenStreetMap contributors, ODbL 1.0.

## Géométrie extraite

Le polygone OSM possède 8 sommets distincts et une enveloppe cartographique calculée d'environ 52,7 m × 40,5 m. Son aire planimétrique approximative est de 952,1 m² et son périmètre d'environ 137,3 m.

Ces nombres décrivent l'objet polygonal cartographié. Ils ne sont pas une fiche de dimensions d'ingénierie : le polygone peut englober une emprise simplifiée ou des surfaces qui ne sont pas le tablier lui-même. Aucune hauteur, épaisseur, pile, culée, rampe ou pente n'est déduite.

## Recoupement documentaire

Un document de suivi publié par le ministère des Travaux publics mentionne un lot intitulé « Echangeur de la caisse - echangeur du PK 5 » dans un programme de réhabilitation des voiries de Libreville et d'Owendo. Il fournit un contexte de travaux routiers et d'assainissement, mais ne suffit pas à établir les dimensions de l'ouvrage : https://infrastructures.gouv.ga/object.getObject.do?id=367&mime=file-mime&object=file

Une page cartographique indépendante situe l'Échangeur PK5 dans le secteur PK5 : https://mapcarta.com/fr/N4071487877

## Distinction importante

Le Pont de la Caisse est un autre objet OSM, way 1395147722, situé environ 700 m au nord-ouest du repère PK5 selon les coordonnées extraites. Il ne faut pas fusionner les deux ouvrages ni transférer leurs dimensions de l'un à l'autre.

## Éléments à relever avant modélisation 3D

1. Orientation et nombre de voies portées par chaque branche.
2. Profil longitudinal réel du tablier et des rampes.
3. Hauteur libre sous ouvrage et niveaux du terrain.
4. Nombre, position et section des piles et culées.
5. Garde-corps, joints, dispositifs de drainage et éclairage.
6. Emprises des bretelles et raccordements au réseau routier adjacent.

Tant que ces éléments ne sont pas vérifiés par plans, relevés ou imagerie exploitable, le projet conserve le tracé OSM comme référence de position et ne génère pas de tablier 3D arbitraire.


## 5. Archives techniques du ministère — programme 2011–2013

Le document ministériel « Synthèse des travaux de réhabilitation des voiries de Libreville et d'Owendo », daté de la situation au 1er février 2013, contient plusieurs lignes de travaux autour du PK5 :

- « Échangeur du PK 5 – Belle peinture » figure comme itinéraire de travaux, avec indicateurs d'avancement des terrassements, chaussée et assainissement.
- « Échangeur de la Caisse – échangeur du PK 5 » figure également comme itinéraire distinct, avec une date de démarrage au 10 mai 2012.
- Un sous-total « PAT Échangeur PK5 » est affiché à 1 245 319 994 FCFA TTC. Ce montant regroupe les prestations listées dans ce sous-total ; ce n'est pas le coût du seul tablier.
- Le document est un état d'avancement de travaux de voirie et d'assainissement. Il ne fournit pas de plan coté du tablier, de profil longitudinal ni de nomenclature des piles.

Source officielle : ministère des Travaux publics, situation au 1er février 2013, pages/tableaux relatifs au deuxième arrondissement : https://infrastructures.gouv.ga/object.getObject.do?id=367&mime=file-mime&object=file

## 6. Travaux récents sur les accès PK5–Nzeng-Ayong

En mai 2024, un reportage sur le programme PIAEPAL confirme la fermeture puis la réouverture partielle d'une bretelle d'accès à la Voie Express dans le sens PK5–échangeur de Nzeng-Ayong, en raison du raccordement d'une conduite DN1000 à la station de pompage du PK5. Cette information confirme l'existence d'un accès routier sensible aux travaux de réseaux enterrés, mais ne donne aucune dimension de l'échangeur PK5.

Sources :
- GabonReview, 8 mai 2024 : https://www.gabonreview.com/station-de-pompage-du-pk5-execution-a-80-et-ouverture-partielle-de-la-voie/
- L'Union, 9 juillet 2024, état d'avancement PIAEPAL : https://www.union.sonapresse.com/fr/node/18034

## 7. Conséquence pour la maquette

Le relevé doit conserver séparément :
1. le polygone OSM de l'échangeur PK5 ;
2. les voies et bretelles autour de l'axe PK5–Belle Peinture ;
3. la liaison PK5–Nzeng-Ayong ;
4. le secteur du Pont de la Caisse, qui reste un ouvrage distinct.

Les archives 2013 et 2024 aident à comprendre les phases de travaux et les connexions routières, mais ne remplacent pas un plan d'exécution coté. Aucun gabarit 3D du tablier ne sera figé sur la base de ces seuls documents.


## 8. Première extraction topologique — 1 décembre 2026

Une couche de revue dédiée a été créée : `data/analysis/carrefours_jouables/pk5_revue_topologique.geojson`. Elle contient 12 objets : l'emprise du pont, les deux tronçons supérieurs RN1 connus et neuf points de carrefours / approches issus de l'inventaire des intersections.

### Éléments supérieurs cartographiés

| Objet OSM | Rôle | Indices disponibles |
|---|---|---|
| way/1435847292 | Emprise du pont | `man_made=bridge`, `bridge=viaduct`, `layer=1`, « Echangeur PK5 » |
| way/95678532 | Tronçon supérieur RN1 | `highway=trunk`, `bridge=yes`, `layer=1`, 2 voies, sens unique déclaré |
| way/514572570 | Tronçon supérieur RN1 | `highway=trunk`, `bridge=yes`, `layer=1`, 2 voies, sens unique déclaré |

Les deux lignes RN1 sont de courts segments cartographiques qui bordent l'emprise du pont. Elles ne décrivent pas à elles seules l'ensemble des approches, des rampes ou du tablier.

### Points candidats à contrôler

Les distances ci-dessous sont des distances horizontales approximatives au centre de référence de l'emprise du pont ; elles servent à ordonner la revue, pas à établir une connexion routière.

| Référence | Secteur indicatif | Distance approx. | Lecture provisoire |
|---|---|---:|---|
| LS-CF-AUTO-BC4497DA | Échangeur PK5 | 39 m | Accès dénivelé candidat |
| LS-CF-AUTO-C770CF81 | Échangeur PK5 | 49 m | Connexion de niveau indéterminé |
| LS-CF-AUTO-C02E010E | Échangeur PK5 | 67 m | Croisement Boulevard Monseigneur Jean-Rémi Bessieux / Transgabonaise à confirmer |
| LS-CF-AUTO-8FBB85CB | Approche échangeur | 80 m | Carrefour candidat à quatre branches |
| LS-CF-AUTO-4E2CF587 | Approche échangeur | 91 m | Jonction candidate |
| LS-CF-AUTO-05C50BD9 | Acasia | 202 m | Carrefour candidat à quatre branches |
| LS-CF-AUTO-6D610862 | Acasia | 200 m | Carrefour voisin candidat |
| LS-CF-AUTO-D058C673 | Rue Maurice Ngome Obiang | 214 m | Jonction candidate |
| LS-CF-AUTO-33ED2115 | Acasia | 232 m | Carrefour voisin candidat |

### Ce que cette extraction permet — et ne permet pas

- Elle localise les éléments supérieurs déjà connus et les candidats de surface autour de l'approche PK5.
- Elle fait ressortir trois candidats proches de l'emprise (39, 49 et 67 m) qui méritent un contrôle prioritaire.
- Elle ne révèle pas la géométrie des voies inférieures, car les géométries routières détaillées de la source `roads.geojson` n'ont pas pu être extraites dans cet environnement.
- Elle ne prouve pas que les points candidats sont des rampes, des bretelles ou des jonctions au niveau du sol.
- Aucune arête de circulation n'est donc créée entre ces points. Le champ `connection_status=DO_NOT_CONNECT_UNTIL_VISUAL_REVIEW` bloque explicitement leur interprétation comme connexions jouables.

### Contrôle visuel restant

Pour fermer le relevé PK5, il faut une vue aérienne exploitable montrant simultanément le tablier, les voies sous l'ouvrage et les accès dans les deux directions. La séquence à relever sera : approche depuis le côté Acasia, entrée sur le réseau supérieur, mouvements de sortie/réinsertion vers PK6, puis continuité du réseau inférieur. Les trajectoires devront être saisies comme lignes distinctes avec niveau et sens, sans relier artificiellement les niveaux.

## 9. Extraction complémentaire du réseau routier — 1 décembre 2026

La première extraction ne pouvait pas lire directement le grand fichier `roads.geojson` par l'outil de lecture de fichiers. Cette limite a été contournée en récupérant le blob Git du fichier source, puis en extrayant les géométries routières situées dans la fenêtre PK5.

**Nouvelle couche :** `data/analysis/carrefours_jouables/pk5_reseau_routier_extrait.geojson`

- 36 voies OSM extraites et découpées à la fenêtre cartographique PK5.
- 14 voies de type `trunk_link` classées comme bretelles OSM à contrôler.
- 14 axes principaux (`trunk` / `primary`) conservés comme géométries sources.
- 8 voies locales ou cheminements secondaires.
- Les deux chaussées supérieures déjà documentées restent distinctes et ne sont pas dupliquées dans cette extraction.

### Références utiles pour la reconstruction

| Référence OSM | Type cartographique | Lecture prudente |
|---|---|---|
| `way/95678523` | `trunk_link` | liaison/bretelle côté sud-ouest |
| `way/95678539` | `trunk_link` | liaison côté nord-ouest |
| `way/95678543` | `trunk_link` | raccordement courbe proche de l'ouvrage |
| `way/170924118` | `trunk_link` | grande liaison courbe à l'est |
| `way/363173745` | `trunk_link` | liaison côté est / sud-est |
| `way/448376708`, `way/448376713`, `way/448376714`, `way/448376718` | `trunk_link` | raccordements du secteur Bessieux |
| `way/1254699949`, `way/1348922584`, `way/1348922586` | `trunk_link` | raccordements de la Transgabonaise |
| `way/413901397`, `way/1348922581`, `way/1348922582`, `way/1348922585` | `trunk` | sections de la Transgabonaise |
| `way/1348922589`, `way/448376695` | `trunk` | sections du boulevard Monseigneur Jean-Rémi Bessieux |

**Limite importante :** `trunk_link` identifie une catégorie routière OSM, mais ne prouve pas à elle seule la hauteur, le sens réel de circulation ou le raccordement physique exact. La valeur `layer=0` indiquée dans les données est parfois une valeur par défaut lorsque le tag est absent ; elle ne doit pas être interprétée comme une preuve de chaussée au sol. Les géométries sont donc balisées `OSM_LEVEL_NOT_FIELD_VERIFIED` et `review_required=true`.

### Suite de la validation

1. Contrôler visuellement chaque bretelle sur une orthophoto récente.
2. Confirmer quelles voies passent sous l'ouvrage et lesquelles rejoignent le tablier.
3. Vérifier le sens de circulation sur le terrain ou à partir d'une source cartographique indépendante.
4. Seulement après ces contrôles, créer les nœuds de connexion et les niveaux de circulation jouables.

Aucune rampe manquante n'a été dessinée et aucune intersection de niveaux différents n'a été connectée automatiquement.

## 10. Nœuds topologiques candidats — 1 décembre 2026

Nouvelle couche : `data/analysis/carrefours_jouables/pk5_noeuds_topologiques.geojson`.

La comparaison exacte des extrémités de **38 voies OSM** a permis de relever **19 coordonnées partagées par plusieurs voies**. Cette méthode ne fait ni accrochage spatial approximatif, ni détection automatique des croisements au milieu des lignes.

Quatre nœuds sont signalés comme conflits potentiels de niveau, car ils associent un segment explicitement marqué `bridge=yes, layer=1` à une voie dont le niveau n'est pas explicitement renseigné :

| Coordonnée (lon, lat) | Voies concernées | Statut |
|---|---|---|
| 9.4689773, 0.4077713 | `way/95678532` + `way/1348922587` | Ne pas connecter avant vérification verticale |
| 9.4693613, 0.4079949 | `way/95678532` + `way/413901397` | Ne pas connecter avant vérification verticale |
| 9.4689313, 0.4078552 | `way/514572570` + `way/514572569` | Ne pas connecter avant vérification verticale |
| 9.4693189, 0.4080723 | `way/514572570` + `way/1348922581` | Ne pas connecter avant vérification verticale |

Ces quatre points sont particulièrement importants : une coordonnée OSM commune ne suffit pas à prouver qu'une route au sol rejoint directement le tablier. L'absence de tag `layer` n'est pas une preuve de niveau 0. Le graphe conserve donc les membres et leur statut sans créer de liaison jouable.

Les 15 autres nœuds partagés sont des candidats de raccordement cartographique. Ils restent à contrôler pour les mouvements autorisés, les sens uniques et les éventuelles restrictions de virage.

**Résultat :** la topologie est mieux documentée, mais aucun réseau de circulation jouable n'est encore déclaré validé. La prochaine validation doit porter sur les quatre conflits de niveau et sur les mouvements de circulation aux raccordements du boulevard Bessieux et de la Transgabonaise.



## 11. Mouvements de circulation candidats et sens OSM — 1 décembre 2026

Nouvelle couche de travail : `data/analysis/carrefours_jouables/pk5_mouvements_circulation_candidats.json`.

Cette analyse reprend les **38 géométries routières linéaires** et les **19 nœuds d'extrémité partagés**. Pour chaque voie, elle conserve la géométrie source, le type OSM, le nom éventuel, le nombre de voies renseigné et le tag `oneway`. Le sens nominal est lu dans le sens de dessin de la géométrie lorsque `oneway=yes`, dans les deux sens lorsque le tag est absent ou vaut `no`, et à l'inverse de la géométrie lorsque `oneway=-1`.

### Résultat topologique provisoire

- 38 voies linéaires documentées.
- 19 nœuds partagés analysés.
- 4 nœuds de conflit potentiel de niveau exclus des propositions de mouvements.
- 37 paires de mouvements candidats générées aux autres nœuds, uniquement pour organiser la revue des virages.

**Ces 37 paires ne sont pas des virages autorisés.** Elles sont des combinaisons entrées/sorties déduites des extrémités et des sens OSM. Elles ne prennent pas en compte les relations OSM de restriction de virage, les marquages au sol, les feux, les séparateurs physiques ou les règles locales. Aucune paire ne doit être injectée telle quelle dans le graphe de navigation du jeu.

### Parcours décrit par le relevé utilisateur

Le parcours de référence à confronter aux voies OSM est désormais enregistré dans la couche :

1. En venant d'Awendjé vers le PK5, la chaussée est séparée du sens opposé par un terre-plein central végétalisé.
2. La première montée permet de rejoindre la direction des PK.
3. Pour aller vers Rio / l'autre côté du PK5, le conducteur dépasse cette première montée, continue puis emprunte une seconde bretelle courbe qui le ramène vers l'échangeur.
4. Le nombre exact de voies sur la partie supérieure reste à confirmer ; les deux segments OSM supérieurs déjà repérés portent chacun un tag `lanes=2`, mais cela ne suffit pas à confirmer le nombre de voies de toutes les branches du tablier.

Le parcours est un relevé descriptif fourni par l'utilisateur. Les IDs OSM correspondant à la première et à la seconde montée ne sont pas encore identifiés de manière fiable. Il faut les associer après contrôle visuel, sans déduire leur identité uniquement de leur forme ou de leur proximité.

### Aménagement du terre-plein central

Pour la maquette, le séparateur entre les deux chaussées doit être traité comme un **terre-plein central paysager** : emprise de sol distincte, terre/terre végétale, herbe et végétation adaptée, bordures éventuelles. Ce n'est pas un trottoir piéton. Sa largeur et ses détails restent à mesurer sur imagerie récente.

### Limites et prochaine vérification

La source routière utilisée ne contient pas les identifiants des nœuds OSM ni les relations de restriction de virage. Les nœuds partagés sont donc établis par égalité exacte des coordonnées des extrémités. Les croisements au milieu des lignes et les connexions non cartographiées ne sont pas détectés.

La prochaine étape est de confronter les bretelles `trunk_link` à une vue aérienne récente et à des séquences vidéo exploitables, puis d'associer séparément les deux parcours décrits. Tant que cette correspondance n'est pas vérifiée, les voies restent des géométries sources et les mouvements restent des candidats.


## 11. Recoupement documentaire récent — 1 décembre 2026

Cette mise à jour distingue la circulation existante autour du PK5, les travaux qui modifient les accès et les projets futurs. Les articles de presse ne remplacent pas un relevé géométrique, mais ils aident à ne pas confondre les carrefours voisins.

### Corridor PK0–PK5 et carrefour Rio

Un article de Pyramid Medias Gabon du 26 novembre 2026 décrit le corridor PK0–PK5 comme passant par le rond-point du PK0, le lycée Immaculée Conception, la Cité Émeraude, l'ancienne gare routière, le carrefour Rio, les feux de Bessieux, puis le PK5. Il indique que le chantier au carrefour Rio perturbe encore la circulation. Pour le jeu, Rio doit donc rester un carrefour distinct, raccordé au corridor inférieur vers Bessieux et PK5 ; il ne doit pas être fusionné avec une bretelle de l'échangeur.

Source : https://pyramidmediasgabon.com/2026/11/gabon-a-rio-le-roi-des-chantiers-joue-sa-credibilite-sur-un-carrefour-qui-nen-finit-pas/

### Élargissement de l'axe PK0–PK5

Un article publié le 13 août 2026 rapporte le lancement de travaux d'élargissement entre le rond-point du PK0 et les feux de Bessieux, avec une progression annoncée vers l'ancienne gare routière et le carrefour Rio. La largeur des chaussées et les emprises observées pendant les travaux peuvent donc différer de la configuration finale. Ne pas figer des largeurs de voies à partir d'une seule image ou d'une ancienne orthophoto.

Source : https://gabonofficiel.com/laxe-pk0-pk5-selargit-pour-fluidifier-la-circulation-a-libreville/

### Accès Awendjé–PK5

Une vidéo publiée par Gabon 1ère le 10 septembre 2026 traite d'un accident sur l'axe Awendjé–échangeur du PK5. Elle constitue une piste audiovisuelle récente pour l'approche Awendjé, mais les métadonnées disponibles ne permettent pas de confirmer les trajectoires précises des deux bretelles décrites dans les observations du projet.

Source : https://www.youtube.com/watch?v=T54H3Blr0z4

### Projet futur à ne pas confondre avec l'ouvrage existant

Un communiqué du Gouvernement du 20 novembre 2026 évoque, dans le cadre de la transformation du Grand Libreville, des projets de voies de contournement, d'échangeurs modernes et de routes à deux fois deux ou deux fois trois voies. Ces annonces décrivent des aménagements projetés à l'échelle du Grand Libreville ; elles ne constituent pas une preuve que l'échangeur PK5 existant possède déjà cette configuration. La maquette du PK5 doit représenter l'ouvrage existant observé, sauf décision explicite de créer ultérieurement une variante prospective.

Source : https://gouvernement.ga/2026/11/20/grand-libreville-707-milliards-de-fcfa-dindemnisations-verses-et-quatre-nouveaux-axes-concernes-par-les-deguerpissements/

### Conséquences pour la reconstruction

1. Conserver l'approche Awendjé, le réseau supérieur du PK5, les chaussées inférieures et le corridor vers Bessieux/Rio comme objets distincts.
2. Traiter le terre-plein central végétalisé comme une emprise séparatrice propre, avec sol, herbe et éventuellement équipements/réseaux ; ne pas le modéliser comme un trottoir.
3. Garder les deux mouvements décrits par l'utilisateur comme scénarios à retrouver dans les géométries : première montée vers les PK ; seconde bretelle après dépassement de la première, courbe et retour vers l'échangeur en direction de Rio.
4. Ne pas attribuer encore ces deux mouvements à des identifiants OSM précis : les sources consultées ne montrent pas assez clairement les raccordements complets.
5. Relever séparément les largeurs et marquages actuels et les travaux temporaires, car le corridor PK0–PK5 est en transformation.

**Statut :** recoupement documentaire effectué ; géométrie exacte des deux montées, nombre de voies sur le tablier et connexions de niveau restent à confirmer par vues aériennes/vidéos lisibles ou relevé terrain.


## 12. Précision du relevé utilisateur — deux sens de la Voie Express

L'observation complémentaire distingue explicitement les deux chaussées opposées. Le PK5 ne doit pas être modélisé comme un ensemble de bretelles indifférenciées : chaque rampe appartient à un sens d'approche précis.

### A. Chaussée Awendjé / PK6 vers PK5, puis aéroport ou Charbonnages

Sur cette même chaussée, l'utilisateur décrit trois mouvements distincts :

1. Une première montée qui conduit vers la direction des PK.
2. Après avoir dépassé cette première montée, une deuxième montée, également sur cette chaussée, dont le tracé tourne et rejoint l'échangeur.
3. Une descente venant du côté PK6 qui ramène directement sur la Voie Express.

### B. Chaussée opposée : Charbonnages vers Awendjé

Sur le sens inverse, l'utilisateur décrit deux mouvements :

1. Une montée qui conduit vers Rio.
2. Une descente depuis le côté Rio qui permet de retrouver la Voie Express.

### C. Règle de construction

- Représenter deux chaussées séparées, chacune avec son sens de circulation.
- Associer les trois mouvements du groupe A uniquement à la chaussée Awendjé/PK6 vers PK5.
- Associer les deux mouvements du groupe B uniquement à la chaussée Charbonnages vers Awendjé.
- Conserver le terre-plein central végétalisé entre les deux chaussées.
- Construire les rampes comme des voies distinctes, avec leurs propres profils en long et niveaux ; ne pas les fusionner en un carrefour plan unique.

Cette description utilisateur précise le schéma fonctionnel à reproduire, mais ne permet pas encore d'attribuer les mouvements à des identifiants OSM ni de fixer leurs altitudes, rayons de courbure ou nombres de voies. Ces paramètres restent à vérifier par imagerie récente ou relevé terrain.
