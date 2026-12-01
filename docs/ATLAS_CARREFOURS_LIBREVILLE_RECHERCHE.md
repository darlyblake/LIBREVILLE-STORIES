# Atlas documentaire des carrefours de Libreville — LIBREVILLE STORIES

**Version :** 0.1 — état de recherche au 1er décembre 2026  
**Objet :** inventaire préalable à la modélisation 3D individualisée des carrefours.  
**Périmètre de référence :** emprise de jeu documentée dans le projet, environ 0.355–0.445° N et 9.400–9.495° E. Les secteurs hors de cette emprise ne sont pas intégrés à la première vague de modélisation.

> **Règle de vérité :** ce document sépare (A) les faits lisibles dans les sources, (B) les éléments cartographiques OSM, (C) les hypothèses de reconstruction et (D) les éléments qui exigent encore des photos/vidéos ou un relevé terrain. Une photo de 2023 ne prouve pas l'état en décembre 2026. Les revêtements, nids-de-poule, bordures, marquages, nombre exact de feux, statues et mobilier ne sont jamais inventés lorsqu'aucune source ne les montre.

## 1. Ce que contient réellement la carte du jeu

L'extraction de référence du dépôt est issue du PBF Geofabrik Gabon / OpenStreetMap, datée du 26 novembre 2026. Le rapport d'extraction indique une emprise régionale 0.300–0.500 N / 9.370–9.550 E, puis une emprise de jeu plus restreinte. Dans `data/osm/extended/roads.geojson`, le rapport dénombre **8 327 tronçons** : 105 trunk, 194 primary, 392 secondary, 305 tertiary, 4 030 residential, 2 265 service, ainsi que des raccordements et voies piétonnes. Les géométries routières permettent de retrouver les connexions et les axes, mais ne décrivent pas à elles seules l'apparence réelle des carrefours.

La couche OSM contient également 3 302 POI et 108 objets explicitement balisés comme ponts/viaducs dans l'emprise élargie. Les couches bâtiments, environnement et ponts aident à replacer les carrefours dans leur environnement. Le rapport ponts avertit que les tracés OSM ne donnent ni hauteur ni structure 3D.

**Conséquence pour la production :** la carte constitue le squelette spatial. Elle ne constitue pas un relevé photographique. Les photos/vidéos datées sont nécessaires pour reconstruire les détails visuels et l'état de la chaussée.

Sources internes :
- `data/osm/extended/extraction-report.json`
- `data/osm/extended/roads.geojson`
- `data/osm/extended/pois.geojson`
- `data/osm/extended/bridges.geojson`
- `docs/INVENTAIRE_SIG_PONTS_EMPRISE_JOUABLE.md`
- `data/osm/README_LIMITES_GAMEPLAY.md`

## 2. Inventaire prioritaire des carrefours et nœuds routiers

### Fiche C01 — Carrefour des Affaires étrangères / Bord de mer

**Repère :** ancien ministère des Affaires étrangères, boulevard du Bord de mer, proche de Batterie 4 et de la Baie des Rois.  
**Type à confirmer :** carrefour à feux sur boulevard urbain côtier.

**Éléments confirmés par sources :**
- L'AGP décrit en mai 2023 de nouveaux feux tricolores sur le Bord de mer, notamment à hauteur de l'ancien ministère des Affaires étrangères.
- Le reportage indique que ces feux possédaient un compte à rebours numérique et une forte luminosité nocturne.
- L'article de Gabonreview sur les feux modernes rapporte des pylônes intégralement lumineux et des dispositifs de compte à rebours sur le secteur des Affaires étrangères.

**À reproduire après vérification visuelle :**
- forme exacte des supports et nombre de têtes de feux par approche ;
- présence et position des compte-à-rebours, consoles horizontales et mâts lumineux ;
- géométrie des îlots, lignes d'arrêt, passages piétons, bordures et voies de tourne ;
- façades visibles, clôtures, mobilier urbain, éclairage côtier et perspective vers le front de mer.

**Non établi :** état actuel du revêtement, nids-de-poule, dimensions exactes, signalisation directionnelle et configuration de chaque branche.

**Sources :** AGP, 08/05/2023, https://agpgabon.ga/libreville-aux-couleurs-des-feux-tricolores-modernes/ ; Gabonreview, https://www.gabonreview.com/libreville-des-feux-rouges-en-mode-las-vegas-aux-affaires-etrangeres/

### Fiche C02 — Carrefour Batterie 4

**Repère :** secteur Batterie 4, sur l'axe du Bord de mer / centre-ville.  
**Type à confirmer :** carrefour urbain à feux.

**Éléments confirmés :**
- L'AGP cite explicitement les feux tricolores de Batterie 4 parmi les équipements modernisés en mai 2023.
- Le reportage les rattache à la même opération de remplacement des anciens feux dans le Grand Libreville.

**À documenter :** géométrie des approches, nombre de voies, traversées piétonnes, implantation des poteaux, mobilier, bâtiments d'angle et état actuel de l'enrobé. Ne pas supposer que le matériel est identique à celui des Affaires étrangères.

**Source :** AGP, 08/05/2023, https://agpgabon.ga/libreville-aux-couleurs-des-feux-tricolores-modernes/

### Fiche C03 — Carrefour Géant CK2 / PK 0

**Repère :** secteur du magasin Géant CK2, PK 0.  
**Type à confirmer :** carrefour urbain à feux, probablement à traiter comme nœud central important.

**Éléments confirmés :**
- L'AGP identifie les carrefours du magasin Géant CK2 (PK 0) comme faisant partie des sites où de nouveaux feux modernes étaient visibles en mai 2023.
- L'article signale l'existence de compte-à-rebours sur les équipements de l'opération.

**À documenter :** enseigne et volumes commerciaux visibles, voies de desserte et accès parking, îlots, arrêts de taxis/clandos, traversées piétonnes, signalisation et feux actuels. L'article ne décrit pas précisément les bâtiments ou le nombre de branches.

**Source :** AGP, 08/05/2023, https://agpgabon.ga/libreville-aux-couleurs-des-feux-tricolores-modernes/

### Fiche C04 — Intersection Jeanne Ebori / descente de Louis / boulevard de la Nation

**Repère :** intersection de la descente de Louis et du boulevard de la Nation, à proximité du CHU Mère-Enfant Fondation Jeanne Ebori et de la Baie des Rois.  
**Type :** intersection à feux sur axe structurant.

**Éléments confirmés :**
- Gabonreview rapporte en décembre 2024 qu'un feu avait été renversé et restait couché au sol, avec une photo créditée à une publication Facebook de Thierry.Valay.
- Gabon Media Time rapporte le 28 mai 2026 que les feux devant le CHU Mère-Enfant étaient hors service depuis plusieurs semaines et que la police régulait manuellement la circulation aux heures de pointe.
- Ces deux articles démontrent que l'état des équipements peut évoluer et que le site est un point de congestion.

**À reproduire :**
- intersection, descente de Louis, boulevard de la Nation, accès au CHU et environnement de la Baie des Rois ;
- feux et mâts uniquement selon l'état retenu pour la période du jeu ;
- possibilité d'une scène de régulation manuelle par policiers comme événement dynamique, pas comme élément permanent.

**Non établi :** si le feu couché a été remplacé, état au 1er décembre 2026, nombre exact de voies et géométrie des îlots.

**Sources :** Gabonreview, 12/12/2024, https://www.gabonreview.com/securite-routiere-a-libreville-lenigme-du-feu-tricolore-qui-regule-le-ciel/ ; Gabon Media Time, 28/05/2026, https://gabonmediatime.com/libreville-des-feux-tricolores-hors-service-depuis-un-mois-devant-le-chu-mere-enfant-lincroyable-passivite-des-autorites/

### Fiche C05 — Carrefour STFO

**Repère :** STFO, 2e arrondissement selon L'Union.  
**Type :** carrefour à feux, trafic important, présence d'établissements scolaires dans l'environnement proche.

**Éléments confirmés :**
- L'Union rapporte le 8 juillet 2024 que les feux avaient disparu ou étaient hors service après un incident en février de la même année.
- L'article décrit des véhicules s'entrecroisant et des piétons traversant difficilement la chaussée.
- L'article indique la présence d'environ une demi-douzaine d'établissements d'enseignement dans les environs et décrit le carrefour comme accidentogène.

**À reproduire :**
- carrefour très fréquenté, circulation mêlée et traversées piétonnes ;
- commerces de proximité et établissements scolaires seulement après identification sur les couches POI/bâtiments et vérification par images ;
- feux à modéliser selon la période retenue, avec état dégradé possible si le scénario le demande.

**Non établi :** état actuel des feux, revêtement, trous, marquage au sol, nombre de branches et noms des écoles citées.

**Source :** L'Union, 08/07/2024, https://union.sonapresse.com/fr/feux-tricolores-de-stfo-un-carrefour-de-tous-les-dangers

### Fiche C06 — Carrefour Rio / feux rouges de La Peyrie

**Repère :** carrefour Rio, liaison avec les feux rouges de La Peyrie et l'axe vers Petit Paris.  
**Type :** carrefour urbain à feux, axe en travaux/réhabilitation en 2026.

**Éléments confirmés :**
- Le ministère des Travaux publics indique le 6 juillet 2026 une inspection des travaux au « Carrefour Rio — feux rouges de la Peyrie » et sur l'axe Gouvernorat de l'Estuaire–Petit Paris.
- L'objectif déclaré est notamment de sécuriser et fluidifier l'accès au centre de santé nouvellement érigé sur l'axe La Peyrie–Carrefour Rio.

**À reproduire :**
- géométrie des rues et branchement vers Petit Paris ;
- feux rouges identifiés par la source ;
- présence du centre de santé dans l'environnement, après positionnement précis ;
- travaux, chaussée provisoire ou revêtement final selon la date de référence choisie.

**Non établi :** état final après travaux, nombre de voies, présence de terre-plein, marquage, état des nids-de-poule et mobilier.

**Source :** Ministère des Travaux publics, 06/07/2026, https://infrastructures.gouv.ga/9-actualites/1436-le-ministre-des-travaux-publics-et-de-la-construction-constate-lavancee-de-certains-axes-critiques-du-3eme-arrondissement-de-libreville/

### Fiche C07 — Carrefour ACAE

**Repère :** ACAE, 5e arrondissement.  
**Type :** carrefour majeur réaménagé, sur un axe dense.

**Éléments confirmés :**
- L'Union rapporte le 26 août 2024 la poursuite des travaux de rénovation du carrefour ACAE et qualifie la circulation de dense.
- L'article indique que des feux tricolores étaient annoncés dans le projet.
- Les riverains interrogés réclamaient une ou deux passerelles pour les piétons, jugeant des passages piétons au niveau d'une voie express inadaptés.

**À reproduire :**
- aménagement révisé et emprises du carrefour ;
- signalisation et feux si leur installation est confirmée par des images récentes ;
- étude de passerelle : ne pas en construire une dans le jeu sans preuve de réalisation ;
- commerces, arrêts et cheminements piétons à vérifier.

**Non établi :** état final des travaux, présence effective des feux, présence effective d'une passerelle, revêtement et géométrie métrique.

**Source :** L'Union, 26/08/2024, https://www.union.sonapresse.com/fr/node/18553

### Fiche C08 — Échangeur des Charbonnages et carrefours adjacents

**Repère :** échangeur Charbonnages, 1er arrondissement, secteur Lycée français / terminus clandos Derrière la Prison / Petit Marché de Bel Air.  
**Type :** échangeur dénivelé avec voies latérales et carrefours de raccordement.

**Éléments cartographiques :**
- Inventaire SIG du dépôt : deux ways OSM nommés « Échangeur Charbonnages » (IDs 1443840889 et 1443840890), balisés trunk/bridge, structure beam.
- La couche de ponts est un tracé cartographique ; elle ne fournit pas les hauteurs, piles, tablier ni rampes.

**Éléments confirmés par actualité 2026 :**
- L'Union, 28 août 2026, indique un chantier d'environ neuf mois pour aménager les abords, élargir les voies, sécuriser les abords par des murs et réduire les arrêts anarchiques des transporteurs informels.
- Le même article cite des difficultés de stationnement/embarquement et des occupations commerciales des abords.
- L'Union décrit des trottoirs en cours de pose et des massifs de sécurisation sur les abords.
- Un article du 21 août 2026 sur les chantiers de voirie décrit le dégagement des commerces, le réaménagement de canalisations obstruées et le secteur du Petit Marché de Bel Air.

**À reproduire :**
- échangeur et ses rampes selon la géométrie OSM et images aériennes ;
- voies sous et sur l'ouvrage, murs de soutènement / massifs et trottoirs ;
- points de chargement/déchargement informels des clandos et taxis, mais organisés selon la période ;
- commerces et petit marché comme éléments urbains de proximité ;
- caniveaux et drainage, avec attention aux traces d'eau/boue en saison des pluies.

**Important :** chantier annoncé sur neuf mois en août 2026 ; ne pas figer l'apparence chantier comme état permanent. Choisir une date de référence et rechercher des images prises après livraison.

**Sources :** L'Union, 28/08/2026, https://union.sonapresse.com/index.php/fr/node/27547 ; L'Union, 2026, https://www.union.sonapresse.com/node/27498 ; inventaire OSM du dépôt `docs/INVENTAIRE_SIG_PONTS_EMPRISE_JOUABLE.md`.

### Fiche C09 — Échangeur Cité de la Démocratie

**Repère :** échangeur de la Cité de la Démocratie, liaison Voie Express / Boulevard Triomphal et voies adjacentes.  
**Type :** échangeur dénivelé avec voies sous ouvrage et bretelles.

**Éléments cartographiques :**
- L'inventaire SIG du dépôt identifie deux ways OSM nommés « Échangeur Cité de la Démocratie » (IDs 448337123 et 448836549), balisés viaduc.
- L'appel d'offres d'entretien de la Voie Express mentionne explicitement l'échangeur Démocratie « sous l'échangeur ».
- L'actualité d'août 2026 signale un projet de nouvelles voies et de libération des emprises autour de la Cité de la Démocratie.

**À reproduire :**
- tablier, bretelles, zones sous ouvrage et continuité de la Voie Express ;
- murs, talus, éclairage, signalisation et drainage après recherche visuelle ;
- environnement urbain de la Cité de la Démocratie et nouvelles emprises en fonction de la date de référence.

**Non établi :** hauteurs, nombre de piles, profil des bretelles, état actuel du revêtement et état d'avancement des aménagements annoncés.

**Sources :** appel d'offres public, https://www.lejmp.ga/public/file_dossier/676143ae94db7.pdf ; Gabonreview, 25/08/2026, https://www.gabonreview.com/liberation-des-emprises-autour-de-la-cite-de-la-democratie-les-populations-veulent-des-garanties-avant-les-deguerpissements/ ; inventaire SIG du dépôt.

### Fiche C10 — Échangeur Nzeng-Ayong

**Repère :** échangeur Nzeng-Ayong, corridor Voie Express / Cité de la Démocratie / Diba-Diba / Lac Bleu.  
**Type :** échangeur dénivelé et carrefours d'accès.

**Éléments cartographiques :**
- L'inventaire SIG du dépôt identifie deux ways trunk (IDs 169184393 et 169184394), balisés bridge.
- L'appel d'offres cite l'échangeur Nzeng-Ayong « sur le pont ».
- Les travaux d'élargissement et de nouvelles voies autour de la Cité de la Démocratie et Nzeng-Ayong ont fait l'objet d'annonces en août 2026.

**Éléments confirmés par sources :**
- L'AGP a rapporté le 15 mai 2026 la réouverture de l'axe entre le rond-point et la mairie de Nzeng-Ayong ; les travaux étaient annoncés à près de 95 %, avec enrobés et assainissement restant à terminer.
- L'actualité d'août 2026 indique des travaux et libérations d'emprises dans le secteur.

**À reproduire :**
- distinguer l'échangeur lui-même du rond-point près de la mairie ;
- intégrer les voies de desserte, bretelles et drainage ;
- faire une version temporelle cohérente (avant travaux, chantier, ou après travaux), sans mélanger les états.

**Non établi :** forme du rond-point mairie, date de pose définitive des enrobés, détails des barrières, nombre exact de voies et état des trous.

**Sources :** AGP, 15/05/2026, https://agpgabon.ga/gabon-travaux-publics-reouverture-de-laxe-reliant-le-rond-point-a-la-mairie-de-nzeng-ayong/ ; appel d'offres public ; inventaire SIG du dépôt.

### Fiche C11 — Échangeur PK5

**Repère :** échangeur PK5, Voie Express, secteur PK5 / Rio.  
**Type :** échangeur dénivelé, zones « sous le pont » explicitement citées dans un marché public.

**Éléments cartographiques :**
- L'inventaire SIG identifie un polygone OSM (way 1435847292) nommé Échangeur PK5, tagué viaduc / structure beam.
- Son emprise cartographique approximative est de 52,7 × 40,5 m et 952,1 m² ; ces valeurs décrivent l'emprise OSM, pas les dimensions certifiées du tablier.
- Le marché public cite l'échangeur PK5 « sous le pont ».

**À reproduire :** tablier et bretelles à partir d'images aériennes, voies sous l'ouvrage, appuis, garde-corps, éclairage, murs, caniveaux, revêtement et activité commerciale environnante. Ne pas utiliser les métriques OSM comme dimensions finales du modèle.

**Non établi :** nombre et forme des piles, hauteur libre, largeur du tablier, pentes et état réel de chaussée.

**Sources :** appel d'offres public https://www.lejmp.ga/public/file_dossier/676143ae94db7.pdf ; `docs/INVENTAIRE_SIG_PONTS_EMPRISE_JOUABLE.md`.

### Fiche C12 — Échangeur Awendjé / Pont Awendjé

**Repère :** Awendjé, corridor Voie Express.  
**Type :** ouvrage de franchissement / échangeur à préciser.

**Éléments cartographiques :**
- L'inventaire SIG identifie une emprise polygonale OSM (way 1435825401), nommée Pont Awendjé ; le tag OSM est inhabituel `bridge=aqueduct` avec `man_made=bridge`.
- Le marché public cite l'échangeur Awendjé « sous le pont ».

**À reproduire :** vérifier d'abord s'il s'agit d'un pont, d'un échangeur, d'un franchissement et quelles voies passent au-dessus / en dessous. Ne pas interpréter le tag « aqueduct » comme preuve d'un aqueduc. Chercher photos de tablier, piles, rampes, garde-corps, éclairage et caniveaux.

**Source :** inventaire SIG du dépôt et appel d'offres public https://www.lejmp.ga/public/file_dossier/676143ae94db7.pdf

### Fiche C13 — Échangeur IAI

**Repère :** échangeur de l'Institut Africain d'Informatique, 5e arrondissement.  
**Type :** échangeur dénivelé sur Voie Express, environnement commercial et piéton.

**Éléments cartographiques :**
- L'inventaire SIG identifie deux ways trunk (IDs 170924097 et 170924101) balisés bridge=yes.
- Les tracés font environ 463,6 m et 461,2 m chacun, mais incluent potentiellement les raccordements : ce ne sont pas les longueurs certifiées du tablier.
- Le marché public cite l'échangeur IAI « sur le pont ».
- L'AGP rapporte le 21 août 2026 une opération de libération des trottoirs aux abords de l'échangeur IAI.
- Gabon Media Time a publié le 17 décembre 2025 un article sur l'état des glissières de sécurité de l'échangeur.

**À reproduire :**
- échangeur, glissières et protections latérales, bretelles et cheminements piétons ;
- environnement de l'IAI et commerces/occupations riveraines selon date retenue ;
- distinguer la chaussée en hauteur et les voies sous l'ouvrage.

**Non établi :** état actuel des glissières après travaux, hauteur libre, profil des rampes, nombre exact de piles et état précis du bitume.

**Sources :** AGP, 21/08/2026, https://agpgabon.ga/gabon-municipalite-lancement-de-loperation-liberez-les-trottoirs-dans-le-5e-arrondissement-de-libreville/ ; Gabon Media Time, 17/12/2025, https://gabonmediatime.com/libreville-echangeur-diai-le-danger-permanent/ ; appel d'offres public ; inventaire SIG du dépôt.

### Fiche C14 — Échangeur Lalala

**Repère :** Lalala, Voie Express, 5e arrondissement.  
**Type :** échangeur dénivelé / voies sous l'ouvrage.

**Éléments confirmés :**
- Le marché public d'entretien de la Voie Express cite l'échangeur Lalala « sous le pont ».
- L'AGP rapporte en août 2026 une opération municipale de libération des trottoirs sur l'axe Carrefour Lalala–Lalala à droite et autour de l'échangeur IAI.

**À documenter :** géométrie des bretelles, tablier, piles, glissières, trottoirs, éclairage, drainage, commerces et arrêts de transport. L'inventaire OSM du dépôt doit être consulté pour confirmer l'objet exact et ses tags avant de créer un modèle.

**Sources :** appel d'offres https://www.lejmp.ga/public/file_dossier/676143ae94db7.pdf ; AGP, 21/08/2026, https://agpgabon.ga/gabon-municipalite-lancement-de-loperation-liberez-les-trottoirs-dans-le-5e-arrondissement-de-libreville/

### Fiche C15 — Carrefour rond-point de la mairie de Nzeng-Ayong

**Repère :** rond-point à proximité de la mairie de Nzeng-Ayong.  
**Type :** giratoire/rond-point à confirmer visuellement.

**Éléments confirmés :**
- L'AGP rapporte la réouverture de l'axe reliant le rond-point à la mairie, en mai 2026.
- Les travaux étaient alors presque achevés, mais la couche d'enrobés et l'assainissement restaient à terminer.

**À documenter :** diamètre et forme de l'îlot central, présence d'un monument ou d'une sculpture, bordures, marquages, branches, feux éventuels, végétation, mobilier et commerces. Aucun monument n'est confirmé par les sources consultées.

**Source :** AGP, 15/05/2026, https://agpgabon.ga/gabon-travaux-publics-reouverture-de-laxe-reliant-le-rond-point-a-la-mairie-de-nzeng-ayong/

### Fiche C16 — Carrefour des Marins / entrée du Lycée Technique

**Repère :** secteur entre le carrefour des Marins et le carrefour d'entrée du Lycée Technique.  
**Type :** ensemble de carrefours rapprochés avec signalisation tricolore.

**Éléments confirmés :**
- Une publication relayée par la page CNEE indique qu'en septembre 2026, une opération a déplacé huit feux tricolores entre ces deux repères, puis procédé à leur mise en conformité.
- Cela montre que l'implantation des feux a été adaptée aux évolutions de l'espace routier.

**À documenter :** localisation précise des deux carrefours, position avant/après de chacun des huit feux, configuration des approches, marquages et éventuels îlots. Il ne faut pas placer huit feux au même carrefour : la source parle d'une zone entre deux repères.

**Source :** publication CNEE relayée par FindGlocal, 22/09/2026, https://www.findglocal.com/GA/Libreville/1806027082945313/Conseil-National-de-l%27Eau-et-de-l%27Electricit%C3%A9---CNEE

### Fiche C17 — Rond-point PK12 (limite nord de l'emprise actuelle)

**Repère :** PK12, corridor vers Ntoum.  
**Statut :** à conserver dans le registre élargi, mais hors de la première emprise jouable actuelle sauf extension confirmée.

**Éléments confirmés :**
- L'AGP rapporte le 20 octobre 2026 une opération de fluidification au rond-point du PK12, en lien avec les travaux d'un flyover, les commerces en bord de chaussée et les mouvements de camions.
- L'Union rapporte un projet de flyover au grand carrefour PK12.

**À reproduire uniquement si le périmètre du jeu est élargi :** rond-point, travaux de flyover selon date, occupations commerciales, circulation poids lourds, dispositifs temporaires et gestion policière.

**Sources :** AGP, 20/10/2026, https://agpgabon.ga/gabon-circulation-routiere-la-police-mobilisee-des-laube-pour-fluidifier-le-trafic-au-pk12 ; L'Union, https://www.union.sonapresse.com/node/27498

## 3. Autres carrefours nommés à intégrer au registre de repérage

Ces noms apparaissent dans les documents de travaux ou les listes de lieux, mais les sources examinées ne permettent pas encore de décrire honnêtement leur forme ni leur apparence. Ils doivent faire l'objet d'une recherche photo dédiée avant toute fiche de modélisation :
- Carrefour Gigi ;
- Rond-point Cité des Ailes ;
- Carrefour du Lycée d'État ;
- Carrefour Carnaval ;
- Carrefour Hôtel de Ville ;
- Carrefour Sogatol ;
- Carrefour Ondimba ;
- Carrefour Baraka–London ;
- Carrefour Boulingui ;
- Carrefour Hassan ;
- Carrefour 9 Provinces ;
- Carrefour Abaga ;
- Carrefour Clando ;
- Carrefour de l'entrée de la Cité de la Démocratie ;
- Carrefour Poste d'Akébé ;
- carrefours de Nombakélé et de Glass.

Le marché public de maintenance de la Voie Express nomme plusieurs de ces sites et distingue les interventions « sous » ou « sur » les échangeurs. Cela est utile pour comprendre les itinéraires et les ouvrages, mais pas suffisant pour reconstituer leur aspect.

## 4. Éléments de contexte à relever systématiquement pour chaque carrefour

Pour chaque site, la fiche de production 3D devra contenir les rubriques suivantes :

1. **Identité et localisation** : nom local, alias, arrondissement/secteur, coordonnées GPS du centre et des branches, liens OSM, date de référence.
2. **Topologie** : nombre de branches, angles, voies entrantes/sortantes, sens uniques, terre-pleins, îlots, giratoire ou carrefour simple, voies de service, bretelles, passages sous/au-dessus.
3. **Chaussée** : asphalte, béton, pavés, terre ou mélange ; largeur ; marquages ; fissures ; nids-de-poule ; réparations ; flaques ; poussière ; drainage. Chaque état doit être appuyé par une image datée.
4. **Signalisation** : feux (type, nombre, orientation, compte à rebours, état), panneaux, panneaux de direction, marquage au sol, lignes d'arrêt, passages piétons, glissières, balises.
5. **Ouvrages** : ponts, flyovers, piles, murs, garde-corps, passerelles, escaliers, rampes, caniveaux et buses.
6. **Signature visuelle** : statue, monument, fontaine, arbre remarquable, enseigne, bâtiment d'angle, station-service, marché, kiosques ou mur reconnaissable.
7. **Vie locale** : taxis, clandos, bus, vendeurs, étals, stationnements, chargements/déchargements, policiers, piétons, circulation de pointe.
8. **Lumière et météo** : lampadaires, éclairage commercial, zones sombres, reflets, flaques, boue, végétation et ombres.
9. **État temporel** : état normal, chantier, équipement en panne, réaménagement, état après travaux. Le jeu doit choisir une période cohérente.
10. **Niveau de confiance** : confirmé par plusieurs photos récentes / confirmé par une source datée / OSM seulement / hypothèse à vérifier.

## 5. Méthode de recherche visuelle et limites des réseaux sociaux

Les recherches web ont fait ressortir des articles contenant des photos ou des renvois à des publications Facebook, notamment pour Jeanne Ebori, les feux du Bord de mer, STFO, Charbonnages, IAI et ACAE. Les publications sociales sont des pistes utiles, mais leurs images doivent être datées et localisées. Les résultats accessibles dans cette première passe ne fournissent pas une série complète de photos panoramiques vérifiables pour chaque carrefour. Aucune affirmation ne doit donc être faite sur la présence d'une statue, la couleur précise du bitume, les nids-de-poule ou les dimensions exactes sans visuel exploitable.

TikTok et Facebook n'ont pas fourni dans cette passe un corpus public suffisamment stable et géolocalisé pour certifier l'ensemble des sites. Il faudra compléter avec des vidéos publiques identifiées par nom de carrefour, en privilégiant les séquences montrant toutes les branches et les abords.

## 6. Priorité de conception recommandée

**Vague 1 — signatures fortes et sources visuelles/techniques déjà disponibles**
1. Jeanne Ebori / descente de Louis / Bord de mer ;
2. Affaires étrangères ;
3. STFO ;
4. Rio / feux de La Peyrie ;
5. Charbonnages ;
6. ACAE.

**Vague 2 — grands ouvrages de la Voie Express**
7. Cité de la Démocratie ;
8. Nzeng-Ayong ;
9. PK5 ;
10. Awendjé ;
11. IAI ;
12. Lalala.

**Vague 3 — autres carrefours urbains et sites à compléter**
13. Batterie 4 ;
14. Géant CK2 / PK0 ;
15. rond-point mairie de Nzeng-Ayong ;
16. carrefour des Marins / Lycée Technique ;
17. Gigi, Cité des Ailes, Lycée d'État, Carnaval, Hôtel de Ville, Sogatol, Ondimba, Boulingui, Hassan, Poste d'Akébé, Nombakélé et Glass.

La vague 1 est recommandée car les sources publiques donnent déjà des informations concrètes sur les feux, les travaux ou les difficultés de circulation. La vague 2 est prioritaire pour la modélisation des ouvrages, mais elle nécessite des images aériennes et au sol pour établir les profils.

## 7. Conditions avant de lancer la modélisation d'une fiche

Une fiche ne passe en « prête à modéliser » que si nous disposons au minimum :
- d'une vue aérienne ou carte annotée qui montre toutes les branches ;
- de deux vues au sol depuis des approches différentes ;
- d'une vue des équipements particuliers (feux, statue, pont, panneaux, commerces) s'il y en a ;
- d'une date ou période de référence ;
- d'une liste claire des détails confirmés et des détails encore hypothétiques.

**Ne pas fabriquer un carrefour générique en lui ajoutant des feux, une statue ou un rond-point simplement parce que le nom du lieu est connu.** Chaque carrefour doit avoir sa propre silhouette, son environnement et ses éléments distinctifs, établis à partir de sources.

## 8. Sources externes principales consultées

- AGP, « Libreville aux couleurs des feux tricolores modernes », 08/05/2023 : https://agpgabon.ga/libreville-aux-couleurs-des-feux-tricolores-modernes/
- Gabonreview, « Libreville : Des feux tricolores en mode Las Vegas aux Affaires étrangères » : https://www.gabonreview.com/libreville-des-feux-rouges-en-mode-las-vegas-aux-affaires-etrangeres/
- Gabonreview, « Sécurité routière à Libreville : L'énigme du feu tricolore qui régule le ciel », 12/12/2024 : https://www.gabonreview.com/securite-routiere-a-libreville-lenigme-du-feu-tricolore-qui-regule-le-ciel/
- Gabon Media Time, feux hors service devant le CHU Mère-Enfant, 28/05/2026 : https://gabonmediatime.com/libreville-des-feux-tricolores-hors-service-depuis-un-mois-devant-le-chu-mere-enfant-lincroyable-passivite-des-autorites/
- L'Union, « Feux tricolores de STFO : un carrefour de tous les dangers », 08/07/2024 : https://union.sonapresse.com/fr/feux-tricolores-de-stfo-un-carrefour-de-tous-les-dangers
- Ministère des Travaux publics, inspection Rio / La Peyrie / Petit Paris, 06/07/2026 : https://infrastructures.gouv.ga/9-actualites/1436-le-ministre-des-travaux-publics-et-de-la-construction-constate-lavancee-de-certains-axes-critiques-du-3eme-arrondissement-de-libreville/
- L'Union, rénovation ACAE, 26/08/2024 : https://www.union.sonapresse.com/fr/node/18553
- L'Union, travaux d'aménagement Charbonnages, 28/08/2026 : https://union.sonapresse.com/index.php/fr/node/27547
- AGP, réouverture axe rond-point–mairie Nzeng-Ayong, 15/05/2026 : https://agpgabon.ga/gabon-travaux-publics-reouverture-de-laxe-reliant-le-rond-point-a-la-mairie-de-nzeng-ayong/
- AGP, libération des trottoirs autour de Lalala et IAI, 21/08/2026 : https://agpgabon.ga/gabon-municipalite-lancement-de-loperation-liberez-les-trottoirs-dans-le-5e-arrondissement-de-libreville/
- Appel d'offres public — lots Voie Express / Boulevard Triomphal, repères Gigi, Cité des Ailes, Lycée d'État, Charbonnages, Démocratie, Nzeng-Ayong, PK5, Awendjé, IAI, Lalala : https://www.lejmp.ga/public/file_dossier/676143ae94db7.pdf
- CNEE, publications relayées sur déplacement de huit feux entre Carrefour des Marins et entrée du Lycée Technique, septembre 2026 : https://www.findglocal.com/GA/Libreville/1806027082945313/Conseil-National-de-l%27Eau-et-de-l%27Electricit%C3%A9---CNEE
- AGP, rond-point PK12 et travaux du flyover, 20/10/2026 : https://agpgabon.ga/gabon-circulation-routiere-la-police-mobilisee-des-laube-pour-fluidifier-le-trafic-au-pk12

**Attribution cartographique :** © OpenStreetMap contributors, ODbL 1.0. Les données OSM sont des données contributives et ne remplacent pas un relevé topographique ou une observation photographique récente.
