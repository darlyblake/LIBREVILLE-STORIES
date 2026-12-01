# Atlas documentaire des carrefours de Libreville — LIBREVILLE STORIES

**Version :** 0.2 — complément de recherche au 1er décembre 2026  
**Objet :** inventaire préalable à la modélisation 3D individualisée des carrefours.  
**Périmètre de référence :** emprise de jeu documentée dans le projet, environ 0.355–0.445° N et 9.400–9.495° E. Les secteurs hors de cette emprise ne sont pas intégrés à la première vague de modélisation.

> **AVERTISSEMENT DE PÉRIMÈTRE — VERSION ARCHIVÉE :** ce document 0.2 contient des sites extérieurs ou non encore vérifiés dans le périmètre jouable. Il ne doit plus servir de liste de travail pour l'implémentation. Le référentiel faisant autorité pour les carrefours actuellement jouables est désormais [`docs/REFERENTIEL_CARREFOURS_PERIMETRE_JOUABLE.md`](REFERENTIEL_CARREFOURS_PERIMETRE_JOUABLE.md). Ne modéliser aucun site sur la seule base de cette ancienne liste.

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


## 9. Complément de recherche — fiches supplémentaires (version 0.2)

Cette section ajoute des lieux cités dans les sources publiques et améliore la lecture de quelques sites déjà inventoriés. Les fiches restent à croiser avec les géométries exactes de l'emprise jouable. Un nom de carrefour présent dans un marché d'entretien ne prouve pas automatiquement que le point se trouve dans la zone de jeu.

### Fiche C18 — Carrefour Nombakélé

**Repère :** Nombakélé, 3e arrondissement.  
**Type confirmé :** intersection régulée par feux tricolores ; fonctionnement dégradé signalé en 2026.

**Éléments documentés :**
- En juin 2022, Gabonreview cite les feux de Nombakélé comme un équipement ancien, en contraste avec les nouveaux feux lumineux des Affaires étrangères.
- Le 8 juin 2026, TV+ Afrique rapporte qu'un feu défectueux perturbe la circulation depuis plusieurs semaines. Le média décrit des embouteillages récurrents et des difficultés pour les automobilistes et piétons.
- Ces informations ne permettent pas de conclure que les feux sont encore en panne à la date de ce document.

**Consignes de modélisation :**
- conserver un carrefour à feux dans la silhouette de base, mais rechercher les vues récentes avant de choisir le modèle de feu ;
- prévoir comme variante temporelle un feu hors service et une circulation auto-régulée, si le jeu simule une période inspirée de juin 2026 ;
- ne pas copier le pylône lumineux des Affaires étrangères : la source de 2022 souligne au contraire que les feux de Nombakélé étaient d'une génération plus ancienne ;
- relever la largeur des voies, les façades d'angle, les étals, les panneaux et le type de revêtement sur des images localisées.

**Non établi :** nombre de branches, nombre de voies, géométrie des îlots, état actuel des feux, présence de trous ou de réparations, bâtiments précis.

**Sources :** Gabonreview, 30/06/2022, https://www.gabonreview.com/libreville-des-feux-rouges-en-mode-las-vegas-aux-affaires-etrangeres/ ; TV+ Afrique, 08/06/2026, https://tvplusafrique.com/index.php?article=16322&page=detail-article

### Fiche C19 — Axe Carrefour Sogatol – Carrefour Ondimba

**Repère :** axe nommé entre Sogatol et Ondimba, secteur du 4e/5e arrondissement selon les sources de réhabilitation.  
**Type confirmé :** tronçon routier reliant deux repères de carrefour ; la forme de chacun des deux n'est pas établie.

**Éléments documentés :**
- L'AGP rapporte le 29 juillet 2022 la réception de travaux de réhabilitation sur plusieurs voies des 4e et 5e arrondissements, dont l'axe Carrefour Sogatol–Carrefour Ondimba.
- Une entreprise locale de distribution indique un point de vente Sogatol « en face de Toyota » et « pont Sogatol ». C'est un indice de repérage commercial, pas une description de la forme du carrefour.
- Les sources permettent de confirmer l'existence des repères et une phase de réhabilitation, mais pas de décrire les chaussées en décembre 2026.

**Consignes de modélisation :**
- identifier séparément le Carrefour Sogatol, le Carrefour Ondimba, le pont Sogatol et les voies qui les relient ;
- rechercher des images au sol de chaque extrémité et une vue aérienne du corridor ;
- ne pas traiter les deux carrefours comme un seul grand nœud ;
- distinguer la route réhabilitée en 2022 de son état actuel.

**Non établi :** revêtement actuel, marquages, nombre de voies, feux, rond-point, nids-de-poule, commerces d'angle et géométrie exacte.

**Sources :** AGP, 29/07/2022, https://agpgabon.ga/des-arteres-rehabilitees-au-4eme-et-5eme-arrondissements-de-libreville/ ; GCIAE, localisation des points de vente, https://gciae.com/fr/localisation.html

### Fiche C20 — Carrefour Baraka – London

**Repère :** secteur Baraka–London, cité dans les travaux routiers du 4e/5e arrondissement.  
**Type confirmé :** repère de carrefour / axe réhabilité ; topologie non décrite par les sources consultées.

**Éléments documentés :**
- L'AGP indique que la voie Carrefour Baraka–London faisait partie des axes réceptionnés après réhabilitation le 29 juillet 2022.
- L'article ne décrit ni un giratoire ni des feux, et ne donne aucun détail sur les marquages ou le mobilier.

**Consignes de modélisation :**
- localiser les deux extrémités de l'axe dans les données cartographiques ;
- rechercher des images récentes du carrefour et de la liaison Baraka–London ;
- relever les commerces, arrêts de transport, caniveaux et bâtiments qui donnent une identité au lieu ;
- utiliser une chaussée réhabilitée en 2022 uniquement comme état historique, pas comme état garanti aujourd'hui.

**Non établi :** forme du carrefour, nombre de branches, feux, rond-point, revêtement et dégradation actuelle.

**Source :** AGP, 29/07/2022, https://agpgabon.ga/des-arteres-rehabilitees-au-4eme-et-5eme-arrondissements-de-libreville/

### Fiche C21 — Échangeur du Lycée d'État / Lycée Paul Indjendjet Gondjout

**Repère :** échangeur du Lycée d'État, également associé dans les sources photographiques à l'ancien Lycée d'État de l'Estuaire / Lycée Paul Indjendjet Gondjout.  
**Type confirmé :** échangeur routier ; marché public distinguant la zone sous l'ouvrage.

**Éléments documentés :**
- Un appel d'offres d'entretien de la Voie Express cite « Echangeur Lycée d'Etat (sous le pont) », ce qui confirme l'existence d'un espace routier sous l'ouvrage à entretenir.
- Une photographie d'agence datée du 24 novembre 2012 est légendée comme une vue de nuit de l'échangeur du lycée Paul Indjendje, ancien lycée d'État de l'Estuaire.
- Cette image ancienne est une référence historique utile pour identifier le site et son éclairage nocturne, mais ne doit pas être utilisée seule pour reproduire l'état de 2026.

**Consignes de modélisation :**
- faire une recherche dédiée des rampes, piles, tablier, garde-corps et voies sous l'ouvrage ;
- comparer la photographie nocturne de 2012 avec des vues aériennes et au sol récentes ;
- relever l'éclairage nocturne et les contrastes entre l'ouvrage et les quartiers environnants ;
- vérifier le nom actuel de l'établissement et les enseignes visibles avant intégration.

**Non établi :** profil actuel des bretelles, nombre de piles, hauteur libre, état des glissières, état de l'enrobé et éclairage actuel.

**Sources :** appel d'offres public, https://www.lejmp.ga/public/file_dossier/676143ae94db7.pdf ; Afrikimages, photographie du 24/11/2012, https://afrikimages.com/photos/gabon-libreville-510c251b-8b17-4c1d-8e6d-2b595a44c227?locale=fr

### Fiche C22 — Sous l'échangeur des Charbonnages : passage piéton et marché informel

**Repère :** espace sous l'échangeur des Charbonnages.  
**Type confirmé :** espace couvert sous ouvrage, utilisé à la fois pour le passage, l'abri et le commerce informel.

**Éléments documentés :**
- Un reportage de L'Union du 11 mars 2021 décrit un espace sous l'échangeur devenu très fréquenté, où les piétons se bousculent et où des personnes s'abritent du soleil ou de la pluie.
- Le même reportage décrit des activités commerciales informelles avec des marchandises exposées sur des étals ou au sol.
- Les photographies accompagnant l'article montrent des personnes et vendeurs sous le tablier, des piliers et murs portant des affiches.
- Une vidéo de Gabon Télévisions publiée le 5 avril 2025 documente ensuite la construction d'un jardin des Charbonnages. Il faut donc distinguer l'espace marchand décrit en 2021 du projet de jardin en 2025 et de son état ultérieur.

**Consignes de modélisation :**
- séparer visuellement le tablier et ses appuis de l'espace public sous l'ouvrage ;
- créer des variantes d'occupation selon l'heure et la période : traversée piétonne dense, vendeurs, abri en cas de pluie, espace paysager si le jardin a été achevé ;
- représenter les affiches et traces d'usage sur les murs seulement si confirmées par des photos de la période choisie ;
- préserver des cheminements piétons continus, même si le passage est encombré.

**Non établi :** état final et ouverture du jardin en décembre 2026, disposition exacte des étals aujourd'hui, revêtement du sol, éclairage et nombre exact de piliers.

**Sources :** L'Union, 11/03/2021, https://lunion-archives.org/web.11/dmdocuments/N13571-11-03-2021-006.pdf ; Gabon Télévisions, vidéo du 05/04/2025, https://www.youtube.com/watch?v=AAjzBr1c2X4

### Fiche C23 — Carrefour des Marins et entrée du Lycée Technique : signalisation déplacée

**Repère :** zone entre Carrefour des Marins et Carrefour d'entrée du Lycée Technique.  
**Type confirmé :** zone de deux repères routiers distincts, concernée par une opération de déplacement des feux.

**Éléments documentés :**
- Une publication du CNEE du 22 septembre 2026 indique que huit feux tricolores ont été déplacés dans la zone entre ces deux carrefours.
- La première phase aurait été réalisée le 4 septembre 2026, suivie d'une mise en conformité.
- Le texte ne précise pas la répartition des huit feux entre les deux carrefours, ni leur emplacement final exact.

**Consignes de modélisation :**
- traiter les deux carrefours comme des lieux distincts, même si la source les regroupe dans une même zone d'intervention ;
- ne jamais placer les huit feux sur un seul carrefour sans plan ou photo qui le confirme ;
- rechercher une vue avant/après de chaque approche et relever les supports, orientations et lignes d'arrêt ;
- prendre en compte les modifications de l'espace routier qui ont motivé le déplacement.

**Non établi :** position finale de chaque feu, nombre de feux par carrefour, géométrie des îlots, passages piétons et état de chaussée.

**Source :** publication CNEE relayée par FindGlocal, 22/09/2026, https://www.findglocal.com/GA/Libreville/1806027082945313/Conseil-National-de-l%27Eau-et-de-l%27Electricit%C3%A9---CNEE

### Fiche C24 — Échangeur IAI : glissières de sécurité et voie secondaire vers Lalala gauche

**Repère :** échangeur IAI et liaison vers le petit marché de Lalala gauche.  
**Type confirmé :** échangeur avec glissières de sécurité sur le pont ; voie secondaire en béton armé en cours d'aménagement en 2026.

**Éléments documentés :**
- En décembre 2025, Gabon Media Time publie une photo de glissières de sécurité affaissées ou détruites sur le pont de l'échangeur IAI.
- En avril 2026, Gabon Daily News décrit un chantier d'environ 500 mètres reliant l'échangeur IAI au petit marché de Lalala gauche, avec voie secondaire en béton armé, bordures et drainage par cunettes.
- En août 2026, l'AGP signale une opération de libération des trottoirs autour de l'échangeur IAI.
- Ces trois sources décrivent des états successifs : dégradation des glissières, chantier de voie secondaire, puis libération d'emprises. Il faut vérifier l'état après travaux avant de figer les assets.

**Consignes de modélisation :**
- représenter les glissières selon la période du jeu : état dégradé documenté en 2025 ou état réparé si des images récentes le confirment ;
- distinguer l'enrobé de l'échangeur de la voie secondaire en béton armé annoncée en 2026 ;
- intégrer bordures et cunettes dans la voie secondaire si elles sont visibles sur les photos de chantier ;
- documenter les raccordements vers Lalala gauche et le petit marché.

**Non établi :** livraison effective et état final de la voie secondaire, remplacement des glissières, géométrie exacte des rampes, détails du drainage et revêtement actuel de chaque branche.

**Sources :** Gabon Media Time, 17/12/2025, https://gabonmediatime.com/libreville-echangeur-diai-le-danger-permanent/ ; Gabon Daily News, 13/04/2026, https://www.fr.gabondailynews.com/public/index.php/fr/read/541 ; AGP, 21/08/2026, https://agpgabon.ga/gabon-municipalite-lancement-de-loperation-liberez-les-trottoirs-dans-le-5e-arrondissement-de-libreville/

## 10. Tableau de suivi des preuves visuelles et des lacunes

| Site | Preuve publique identifiée | Ce que la preuve apporte | Lacune principale |
|---|---|---|---|
| Affaires étrangères | Photo publiée par AGP (2023), photos Gabonreview (2022) | Aspect des feux lumineux et compte à rebours | Panorama des branches et état 2026 |
| Nombakélé | Reportage TV+ Afrique (2026), article Gabonreview (2022) | Feu ancien puis signalement de panne | Vue générale du carrefour et état après juin 2026 |
| STFO | Photo associée à L'Union (2024) | Contexte du carrefour dangereux et feux absents/défaillants à cette date | Topologie précise et état actuel |
| Charbonnages | Photo L'Union (2021), vidéo Gabon Télévisions (2025) | Occupation sous ouvrage, commerces, projet de jardin | État final du jardin et situation 2026 |
| IAI | Photo Gabon Media Time (2025), reportage vidéo relayé (2025) | Glissières dégradées sur le pont | État après éventuelles réparations |
| Lycée d'État | Photo de nuit d'agence (2012) | Silhouette nocturne historique de l'échangeur | Actualisation indispensable |
| Rio / La Peyrie | Images intégrées au site ministériel (2026) | Travaux de voirie et présence du centre de santé | Vue complète des branches, état final |
| Sogatol–Ondimba | Article AGP (2022) | Axe réhabilité et repères nommés | Images de chaque carrefour |
| Baraka–London | Article AGP (2022) | Axe réhabilité | Topologie et environnement |
| Marins–Lycée Technique | Publication CNEE relayée (2026) | Déplacement de huit feux sur la zone | Position finale de chaque équipement |

**Interprétation du tableau :** une « preuve publique identifiée » signifie qu'une source contient une photo, une vidéo ou une information localisée. Cela ne signifie pas que nous avons déjà une série d'images suffisante pour fabriquer un modèle exact. La plupart des carrefours restent en statut « recherche visuelle à poursuivre ».

## 11. Registre des sites à vérifier par rapport à l'emprise jouable

Le nom d'un lieu dans un document administratif ne suffit pas à prouver qu'il appartient à la zone actuellement jouable. Avant de le placer dans la scène, contrôler son centre et toutes ses branches dans le GeoJSON et dans la limite de jeu :

- Carrefour Gigi ;
- Rond-point Cité des Ailes ;
- Échangeur du Lycée d'État ;
- Carrefour Carnaval ;
- Carrefour Hôtel de Ville ;
- Carrefour Sogatol et Carrefour Ondimba ;
- Carrefour Baraka–London ;
- Carrefour Boulingui ;
- Carrefour Hassan ;
- Carrefour 9 Provinces ;
- Carrefour Abaga ;
- Carrefour Clando ;
- Carrefour Poste d'Akébé ;
- Nombakélé et Glass.

Les lieux manifestement au-delà de la limite nord ou dans les extensions vers Akanda/Ntoum doivent rester dans le registre d'extension tant que l'emprise n'est pas modifiée. Le PK12 reste hors de la première vague.

## 12. Décisions de production à retenir

1. **Ne pas utiliser une seule famille de carrefours génériques.** Chaque site doit avoir une topologie et une silhouette spécifiques.
2. **Créer des variantes temporelles.** Les feux, glissières, chantiers et occupations changent ; le jeu doit choisir une période cohérente plutôt que mélanger des photos de 2021, 2025 et 2026.
3. **Séparer les structures de circulation.** Un échangeur comprend tablier, bretelles, voies basses, appuis, murs, drainage et cheminements piétons ; le modèle ne doit pas être un simple pont posé sur la route.
4. **Distinguer chaussée et accotement.** Enrobé, béton, terre, caniveau, trottoir, bordure et zone marchande doivent être documentés séparément.
5. **Documenter les éléments de signature.** Statues, jardins, enseignes, stations, marchés, kiosques et bâtiments d'angle ne sont ajoutés que s'ils sont identifiés visuellement.
6. **Prévoir l'ambiance de circulation.** Taxis, clandos, vendeurs, piétons, stationnements et régulation policière sont des éléments de reconnaissance du lieu, mais leur densité dépend de l'heure et du jour.
7. **Valider l'emprise avant le détail.** Un carrefour en bordure de la zone jouable ne doit pas être modélisé si ses branches sortent de la limite validée, sauf décision d'extension.

## 13. Sources ajoutées dans la version 0.2

- TV+ Afrique, « Nombakélé, trafic perturbé », 08/06/2026 : https://tvplusafrique.com/index.php?article=16322&page=detail-article
- AGP, « Des artères réhabilitées aux 4eme et 5eme arrondissements de Libreville », 29/07/2022 : https://agpgabon.ga/des-arteres-rehabilitees-au-4eme-et-5eme-arrondissements-de-libreville/
- GCIAE, localisation du point de vente Sogatol en face de Toyota / pont Sogatol : https://gciae.com/fr/localisation.html
- L'Union, « Sous l'échangeur des Charbonnages : abri, passage des piétons ou marché ? », 11/03/2021 : https://lunion-archives.org/web.11/dmdocuments/N13571-11-03-2021-006.pdf
- Gabon Télévisions, « Le Délégué Spécial de la commune de Libreville visite le jardin de l'échangeur des Charbonnages », 05/04/2025 : https://www.youtube.com/watch?v=AAjzBr1c2X4
- Afrikimages, vue de nuit de l'échangeur du lycée Paul Indjendje, 24/11/2012 : https://afrikimages.com/photos/gabon-libreville-510c251b-8b17-4c1d-8e6d-2b595a44c227?locale=fr
- Gabon Daily News, « Infrastructures routières : Lalala à gauche en voie de désenclavement », 13/04/2026 : https://www.fr.gabondailynews.com/public/index.php/fr/read/541
- CNEE, publication sur le déplacement de huit feux entre Carrefour des Marins et entrée du Lycée Technique, 22/09/2026 : https://www.findglocal.com/GA/Libreville/1806027082945313/Conseil-National-de-l%27Eau-et-de-l%27Electricit%C3%A9---CNEE



## 10.7 Mise à jour documentaire — état des carrefours en 2026 (1er décembre)

Cette mise à jour ajoute des observations datées récentes. Elles servent à choisir une version temporelle cohérente du décor ; elles ne prouvent pas l'état permanent d'un site.

### Charbonnages — chantier d'aménagement en cours

Plusieurs sources convergent sur la transformation des abords de l'échangeur :
- Le 29 juin 2026, Gabon 24 décrit un carrefour très animé où la circulation se mêle aux vendeurs de fruits, légumes, friperies, chaussures et accessoires installés sur les trottoirs et près de la chaussée.
- Le 26 août 2026, L'Union rapporte le dégagement de commerces entre le Lycée français et le point de déchargement des clandos venant de Derrière la Prison, la pose progressive de trottoirs et l'installation de massifs de sécurisation de part et d'autre de l'échangeur.
- Le 28 août 2026, L'Union précise que le chantier d'aménagement des abords, confié à Mika Services, doit durer neuf mois. Les objectifs sont d'élargir/réorganiser les voies, de mieux organiser le stationnement et de réduire les arrêts désordonnés des transporteurs.
- Le 12 octobre 2026, Gabon Daily News décrit un programme de réaménagement de 20 000 m² en cinq zones, comprenant notamment parkings, voies secondaires, plateau sportif et poste de police. Ces éléments sont des composantes annoncées du programme ; ne pas les placer sans plan d'implantation précis.
- Le 18 novembre 2026, L'Union décrit à nouveau l'occupation des trottoirs et accotements par des véhicules de transport informel, notamment au carrefour Charbonnages.

**Décision de production :** pour une scène datée de décembre 2026, représenter un chantier encore plausible, avec trottoirs/murs/massifs en cours selon des vues récentes, mais ne pas supposer que tous les travaux sont terminés. Prévoir un état chantier et un état final séparés. Les clandos, les arrêts et les commerces sont des éléments dynamiques ; leur densité et leur implantation doivent rester contrôlables.

Sources :
- Gabon 24, 29/06/2026 : https://gabon24.tv/societe/libreville-le-carrefour-charbonnages-le-sempiternel-marche-a-ciel-ouvert
- L'Union, 26/08/2026 : https://union.sonapresse.com/index.php/fr/node/27498
- L'Union, 28/08/2026 : https://union.sonapresse.com/index.php/fr/node/27547
- Gabon Daily News, 12/10/2026 : https://fr.gabondailynews.com/public/index.php/fr/read/1318
- L'Union, 18/11/2026 : https://union.sonapresse.com/fr/voie-publique-quand-les-clandomen-dictent-la-loi

### Rio / feux rouges de La Peyrie — chaussée dégradée et réhabilitation

Le ministère des Travaux publics a inspecté le 6 juillet 2026 les travaux sur l'axe Carrefour Rio–feux rouges de La Peyrie et l'axe Gouvernorat de l'Estuaire–Petit Paris. L'objectif annoncé comprenait la sécurisation de l'accès au nouveau centre de santé sur l'axe La Peyrie–Rio. Un constat de terrain publié par Gabon Media Time le 14 août 2026, après une visite du 8 août, décrit cependant des parties de chaussée où l'enrobé avait disparu, laissant terre et nids-de-poule, ainsi que des poubelles débordantes et du stationnement anarchique.

**Décision de production :** conserver une fiche de site avec deux états possibles (avant/après réhabilitation). Ne pas généraliser les nids-de-poule à toutes les branches ni les figer comme état permanent ; rechercher une photo postérieure aux travaux avant de choisir le rendu final.

Sources :
- Ministère des Travaux publics, 06/07/2026 : https://infrastructures.gouv.ga/9-actualites/1436-le-ministre-des-travaux-publics-et-de-la-construction-constate-lavancee-de-certains-axes-critiques-du-3eme-arrondissement-de-libreville/
- Gabon Media Time, 14/08/2026 : https://gabonmediatime.com/carrefour-rio-une-chaussee-degradee-et-un-calvaire-pour-les-automobilistes/

### ACAE — Place Jean-François Aveyra

Le ministère des Travaux publics indique que le rond-point des ACAE a été réceptionné le 6 avril 2024. Des sources publiées lors de sa mise en service en décembre 2024 l'identifient comme la Place Jean-François Aveyra. Les descriptions publiques mentionnent un rond-point aménagé, un jardin municipal, un bassin versant/drainage et une bretelle ACAE–Horizons Nouveaux réalisée en béton armé ; elles évoquent également des espaces publics, des zones sportives et des arrêts de bus/taxis.

**Décision de production :** contrairement à un carrefour urbain banal, ce site possède une identité paysagère et commémorative à préserver : nom de place, panneau/hommage, végétation aménagée et espaces publics. Les détails de la sculpture, du mobilier et des limites du jardin doivent être relevés sur les images originales. Le point de référence doit toujours repasser le test d'inclusion dans les 72 polygones de gameplay avant implantation.

Sources :
- Ministère des Travaux publics, 08/04/2024 : https://infrastructures.gouv.ga/9-actualites/1099-le-general-flavien-nzengui-nzoundou-receptionne-les-travaux-damenagement-du-rond-point-des-acae/
- Journal du Gabon, 23/12/2024 : https://www.journaldugabon.com/gabon-le-carrefour-acae-desormais-operationnel/
- Gabonreview, 22/12/2024 : https://www.gabonreview.com/modernite-et-hommage-oligui-nguema-et-la-metamorphose-du-carrefour-acae/

### Transport informel — phénomène transversal, à localiser précisément

Un reportage de L'Union du 18 novembre 2026 décrit des véhicules jaunes et des bus jaunes alignés sur de longues distances, avec des chauffeurs qui appellent les passagers, des manœuvres débordant sur la chaussée et des trottoirs/accotements occupés. L'article cite notamment Rio, Charbonnages, Awendjé, IAI et PK12. Il évoque des occupations pouvant s'étendre sur 100 à 300 mètres dans certains secteurs, sans attribuer nécessairement cette longueur à chaque carrefour.

**Décision de production :** le phénomène peut nourrir la simulation de trafic et de transport, mais il faut créer des zones d'arrêt/chargement propres à chaque site à partir de photos et de la géométrie réelle. Le chiffre de 100–300 m ne doit pas être appliqué automatiquement à tous les lieux cités. PK12 reste hors du périmètre jouable actuel et ne doit pas être ajouté à cette phase.

Source : L'Union, 18/11/2026 : https://union.sonapresse.com/fr/voie-publique-quand-les-clandomen-dictent-la-loi

### Batterie IV, Affaires étrangères et Géant CK2 / PK0 — feux avec compte à rebours

L'AGP a documenté le 8 mai 2023 les nouveaux feux du Bord de mer, notamment à l'ancien ministère des Affaires étrangères, à Batterie 4 et au carrefour du magasin Géant CK2 (PK0). Le reportage mentionne un compte à rebours numérique visible par les conducteurs.

**Décision de production :** ces trois sites peuvent partager une famille technique de feux comme point de départ, mais pas nécessairement la même implantation, le même nombre de têtes ou la même géométrie. La source date de 2023 : vérifier le matériel encore présent avant de l'utiliser comme état de décembre 2026.

Source : AGP, 08/05/2023 : https://agpgabon.ga/libreville-aux-couleurs-des-feux-tricolores-modernes/

## 10.8 Conséquence pour le recensement exhaustif

Le recensement doit désormais fonctionner sur deux niveaux complémentaires :
1. **Inventaire SIG exhaustif des candidats** : croisements routiers à trois branches ou plus dans l'union des 72 polygones de gameplay, avec coordonnées, branches estimées, voies OSM associées, POI nommés proches et profil général du SRTM.
2. **Atlas des carrefours nommés** : correspondance manuelle entre ces candidats et les noms locaux (Affaires étrangères, Batterie IV, PK0, Jeanne Ebori, STFO, Rio, Charbonnages, Démocratie, Nzeng-Ayong, PK5, Awendjé, IAI, Lalala, Sogatol, Oloumi, etc.).

Les croisements OSM restent des candidats : les niveaux dénivelés mal balisés, les voies privées, les entrées de parcelles et les erreurs de topologie doivent être filtrés. Aucun point ne devient un carrefour de production sans validation visuelle et vérification de sa place dans le périmètre.


### Référence photographique ouverte — Charbonnages, chantier du 28 août 2026

La photographie associée à l'article de L'Union a été ouverte et examinée. Elle montre, à proximité de l'échangeur, un terrassement avec talus de terre rouge, une paroi de soutènement en béton en cours de coffrage/ferraillage, des ouvriers et une voie de circulation existante en arrière-plan. Cette vue constitue une référence directe pour le chantier et le traitement du talus à cette date ; elle ne donne pas une vue complète de l'échangeur ni la géométrie de toutes les branches.

Image source (L'Union, 28/08/2026) : https://union.sonapresse.com/sites/default/files/articles/Traveaux_Charbonnages_Gabon_Lunion.webp

**Usage 3D :** conserver une zone de terrassement et de soutènement distincte du tablier ; ne pas extrapoler le même mur sur tout le pourtour de l'échangeur. Pour le modèle final, compléter par des vues aériennes et des photos depuis les deux côtés de l'ouvrage.


## 10.9 Mise à jour documentaire — IAI, Lalala, Oloumi, Nzeng-Ayong et Sogatol (2026)

### IAI – Lalala-Dakar / Lalala à droite

Deux sources de 2026 permettent de distinguer les éléments à représenter :
- Le 19 mars 2026, le lancement de l'aménagement de l'axe IAI (Mosquée) – Lalala-Dakar (Boucherie) porte sur **411 m de voirie et une chaussée annoncée de 8 m**. Il s'agit d'un tronçon de liaison, pas d'une preuve que tout l'échangeur IAI a cette largeur.
- Le 21 août 2026, une opération municipale a ciblé l'axe Carrefour Lalala – Lalala à droite et les abords de l'échangeur IAI pour évacuer des installations occupant le domaine public et nettoyer les lieux.

**Conséquence 3D :** séparer la géométrie de l'échangeur IAI, les voies de liaison vers Lalala-Dakar et les abords commerciaux/trottoirs. L'occupation informelle est un état variable dans le temps : prévoir des emplacements de vente et d'arrêt configurables, plutôt que figer les installations démolies comme éléments permanents.

Sources :
- Gabon Media Time, 19/03/2026 : https://gabonmediatime.com/libreville-lancement-des-travaux-damenagement-de-laxe-iai-lalala-dakar/
- AGP, 21/08/2026 : https://agpgabon.ga/gabon-municipalite-lancement-de-loperation-liberez-les-trottoirs-dans-le-5e-arrondissement-de-libreville/

### Oloumi – CAPAL / marché d'Oloumi

L'AGP rapporte le 22 juillet 2026 une amélioration de l'accès entre le CAPAL et le marché d'Oloumi. Les témoignages décrivent un changement important par rapport à l'ancienne situation boueuse : accès routier désormais praticable, possibilité de prendre un taxi près d'une barrière et meilleure desserte de la zone. La source décrit un axe de desserte et ses usages, pas la forme exacte d'un carrefour unique.

**Conséquence 3D :** représenter un environnement de marché et d'activité de pêche/artisanat, une voie d'accès praticable et un point d'attente taxi/barrière uniquement si la géométrie et les photos locales confirment son emplacement. Ne pas transformer ce constat en rond-point fictif.

Source : AGP, 22/07/2026 : https://agpgabon.ga/gabon-infrastructures-routieres-les-usagers-de-laxe-capal-marche-doloumi-saluent-lamenagement-de-la-voie/

### Nzeng-Ayong – rond-point / mairie et échangeur

Le ministère des Travaux publics indique le 16 mai 2026 que l'axe reliant le rond-point à la mairie de Nzeng-Ayong a été rouvert après des travaux évalués à environ 95 %. La couche d'enrobé et la fin de l'assainissement restaient alors à achever ; le curage des caniveaux avait été effectué. Une autre source, datée du 25 août 2026, décrit des échanges avec les habitants concernant la libération des emprises autour de la Cité de la Démocratie et de l'échangeur de Nzeng-Ayong, en préalable à de nouvelles voies. En 2025, des constructions précaires et commerces situés à l'échangeur avaient déjà fait l'objet de démolitions.

**Conséquence 3D :** différencier le rond-point/axe vers la mairie de l'échangeur proprement dit. Pour une scène actuelle, ne pas reproduire automatiquement les baraques détruites en 2025 ; intégrer plutôt les traces de réaménagement et les espaces libérés, à confirmer par imagerie récente. Le drainage et les caniveaux sont des détails importants à conserver.

Sources :
- Ministère des Travaux publics, 16/05/2026 : https://infrastructures.gouv.ga/2026/05/16/le-ministre-edgard-moukoumbi-sur-le-terrain-pour-la-reouverture-de-laxe-rond-point-mairie-de-nzeng-ayong/
- Gabonreview, 25/08/2026 : https://www.gabonreview.com/liberation-des-emprises-autour-de-la-cite-de-la-democratie-les-populations-veulent-des-garanties-avant-les-deguerpissements/
- Gabonreview, 01/08/2025 : https://www.gabonreview.com/deguerpissement-chute-de-lhimalaya-et-de-les-retrouvailles-de-lechangeur-de-nzeng-ayong/

### Sogatol – étude du flyover et des îlots de circulation

Un compte rendu de réunion de chantier daté d'août 2025 décrit l'analyse de plusieurs options d'implantation du flyover de Sogatol. Il mentionne une épure de giration du carrefour, une surlargeur demandée à l'entrée du giratoire dans les sens IAI/Sogatol et FOPI/Sogatol, ainsi que le repositionnement d'îlots de gestion des flux FOPI/Oloumi et Oloumi/IAI. Ce document prouve qu'une conception technique a été étudiée ; il ne suffit pas à établir que le flyover et tous les îlots ont été réalisés conformément à cette option.

**Conséquence 3D :** le carrefour doit être traité comme un nœud complexe de mouvements, pas comme un simple croisement à quatre branches. Conserver des voies de giration et des îlots séparateurs distincts dans le plan de travail ; ne modéliser un tablier surélevé qu'après confirmation visuelle de l'état construit.

Source documentaire (compte rendu de chantier n°15, réunion du 07/08/2025, diffusé le 13/08/2025) : https://fr.scribd.com/document/1005775434/15-Compte-rendu-de-re-union-chantier-Flyovers-N-15-du-07082025-JM-DT-V1-13082025

### Contrôle de périmètre

Ces références ne dispensent jamais du test géométrique : chaque point de carrefour et chaque branche doivent être contrôlés dans l'union des 72 polygones de gameplay. Les mentions de PK12, d'Akanda, d'Owendo ou d'autres secteurs du Grand Libreville ne doivent pas étendre implicitement la zone de jeu.


## 10.10 Fiche prioritaire — Échangeur des Charbonnages (mise à jour au 01/12/2026)

### Identification et position dans la carte

Le POI OSM « Échangeur des Charbonnages / Cecado » est associé à plusieurs candidats géométriques très proches dans l'extraction limitée aux 72 cellules de gameplay. Les trois candidats principaux à inspecter dans QGIS sont :

| ID candidat | Latitude | Longitude | Branches détectées | Ways OSM associés | Altitude DEM indicative |
|---|---:|---:|---:|---:|---:|
| `LS-CF-AUTO-ED01A92B` | 0.4366062 | 9.4409097 | 4 | 5 | 23,75 m |
| `LS-CF-AUTO-14C8259D` | 0.4363803 | 9.4408813 | 4 | 3 | 23,65 m |
| `LS-CF-AUTO-D6D70752` | 0.4364294 | 9.4407748 | 4 | 3 | 22,91 m |

Ces trois points ne sont **pas** trois carrefours nommés validés. Ils sont des intersections calculées proches du même POI et peuvent représenter des raccordements au sol, des bretelles, des accès ou des intersections dont les géométries OSM sont fragmentées. Les altitudes proviennent du MNT SRTM à environ 30 m : elles ne décrivent ni la cote du tablier, ni les rampes, ni les trottoirs.

### Éléments factuels observés / documentés

1. **Échangeur et voie en dénivelé.** La photographie publiée par L'Union le 28 août 2026 montre une voie passant sous/à proximité de l'ouvrage, un talus important en terre rouge, un mur de soutènement/sécurisation en cours de construction et une emprise de chantier au pied du talus. La photo prouve cet état local à la date de prise de vue, pas la géométrie complète de l'échangeur.
2. **Chantier des abords.** L'Union indique que le chantier, confié à Mika Services, avait commencé moins de trois semaines avant l'article du 28 août 2026 et devait durer neuf mois. Les objectifs cités sont la modernisation des abords, l'amélioration du stationnement et la réduction des bouchons. La date de fin théorique se situe donc autour du printemps 2027 ; aucun achèvement n'est établi ici.
3. **Pression du transport informel et du commerce.** L'article du 28 août 2026 décrit l'étroitesse des voies, les occupations commerciales et les arrêts désordonnés des transporteurs comme des causes de congestion. Le 18 novembre 2026, L'Union publie une observation du carrefour Charbonnages avec des véhicules jaunes et bus jaunes de transport informel occupant trottoirs et accotements. Le phénomène est documenté à cette date, mais son emplacement et sa longueur exacte doivent être géoréférencés avant d'être figés dans le jeu.
4. **Programme d'aménagement plus large.** Un article du 12 octobre 2026 décrit un programme de 20 000 m² organisé en cinq zones, avec rechargement du site, plateau sportif, poste de police, parkings et voies secondaires, notamment autour de l'axe Camp de Gaulle–Charbonnages. Il s'agit d'aménagements annoncés : ne pas représenter tous ces équipements comme déjà construits.
5. **Évolution rapide des emprises.** Les sources de 2025 et 2026 montrent des opérations de libération des trottoirs puis des réoccupations/pressions liées au commerce et au transport. Prévoir des emplacements de commerces et d'attente de transport pilotés par l'état du monde et la période, plutôt que des baraques permanentes et immuables.

### Direction de modélisation — à appliquer après validation QGIS

- Séparer au minimum : (a) le tablier et ses appuis ; (b) les rampes/bretelles ; (c) les voies au niveau du sol ; (d) les raccordements secondaires ; (e) les espaces sous ouvrage et les abords commerciaux.
- Reconstituer les profils altimétriques séparément pour chaque branche. Le DEM SRTM ne doit servir qu'au terrain naturel général ; la hauteur du pont doit venir d'une mesure/imagerie/plan ou d'un relevé spécifique.
- Construire le talus et le mur de soutènement seulement sur le côté et la portion attestés par les images. Ne pas prolonger un mur continu tout autour de l'échangeur sans preuve.
- Prévoir une scène de chantier datée (terre rouge exposée, engins, barrières, matériaux et ouvriers) et une scène réaménagée distincte. La scène active du jeu devra être choisie par calendrier/état des travaux ; ne pas confondre le projet annoncé et l'ouvrage achevé.
- Ajouter les taxis et clandos dans des zones d'arrêt identifiées, avec files, embarquement/débarquement, piétons et conflits de circulation. Ne pas appliquer automatiquement une occupation de 100 à 300 m : cette fourchette est rapportée pour certains secteurs, pas mesurée spécifiquement à Charbonnages.
- Garder les commerces, le marché et les arrêts de transport comme objets de densité modulable. La présence de Cecado est un repère POI utile, mais ne suffit pas à déduire la totalité du bâti commercial autour du carrefour.

### Contrôles SIG à faire avant création du mesh

- Afficher les trois candidats et le POI dans QGIS avec les tronçons OSM, les tags `bridge`, `layer`, `oneway`, `junction` et les sens de circulation.
- Vérifier si les points correspondent à des intersections de voies au même niveau ou à des croisements de lignes sur des niveaux différents. Le filtre OSM du script réduit les cas connus de ponts/tunnels mais ne garantit pas l'absence d'erreurs de topologie.
- Tracer manuellement chaque branche réelle, puis mesurer la largeur des voies, les rayons de giration, les pentes et les cotes du tablier à partir d'images aériennes et de sources de conception si disponibles.
- Vérifier le contour des 72 polygones pour chaque branche secondaire : une route qui sort du périmètre doit être coupée à la limite de jeu, même si l'ouvrage ou le projet routier se poursuit au-delà.

### Sources principales

- L'Union, 28/08/2026, « Voiries : vers un nouveau look à l'échangeur des Charbonnages » : https://union.sonapresse.com/index.php/fr/node/27547
- Photographie de chantier publiée avec l'article : https://union.sonapresse.com/sites/default/files/articles/Traveaux_Charbonnages_Gabon_Lunion.webp
- L'Union, 18/11/2026, « Voie publique : quand les “clandomen” dictent la loi » : https://union.sonapresse.com/index.php/fr/voie-publique-quand-les-clandomen-dictent-la-loi
- Gabon Daily News, 12/10/2026, « Libreville : le carrefour des Charbonnages au cœur d’un vaste projet de réaménagement » : https://fr.gabondailynews.com/public/index.php/fr/read/1318

**Statut de la fiche :** sources et observations de terrain documentées ; correspondance des candidats SIG encore à valider visuellement ; géométrie 3D non commencée.


## 10.11 Fiche prioritaire — Échangeur et rond-point de Nzeng-Ayong (mise à jour au 01/12/2026)

### Attention : plusieurs ouvrages et axes proches, mais distincts

Les sources parlent de plusieurs éléments qui ne doivent pas être confondus dans le jeu :
- l'échangeur de Nzeng-Ayong et ses abords commerciaux ;
- le rond-point de Nzeng-Ayong ;
- l'axe Pharmacie de garde – Rond-point, avec remplacement d'une buse effondrée par un triple dalot en béton ;
- l'axe Rond-point – Mairie, réouvert en mai 2026 après réhabilitation ;
- les nouvelles voies de desserte annoncées autour de la Cité de la Démocratie et de l'échangeur.

### Candidats SIG à examiner

| ID candidat | Latitude | Longitude | Branches détectées | Ways OSM | POI proche | Altitude DEM |
|---|---:|---:|---:|---:|---|---:|
| `LS-CF-AUTO-1ECA0DD6` | 0.4212021 | 9.4657247 | 3 | 4 | — | 17,43 m |
| `LS-CF-AUTO-3E4E080A` | 0.4213082 | 9.4655619 | 4 | 5 | Sommet de l'Himalaya | 18,33 m |
| `LS-CF-AUTO-754E6A3D` | 0.4212028 | 9.4660651 | 3 | 3 | Pharmacie la Sagesse | 17,49 m |
| `LS-CF-AUTO-BA652E7F` | 0.4209258 | 9.4661233 | 3 | 3 | Pharmacie la Sagesse | 16,25 m |

Le repère initial de l'échangeur se trouve à environ 8 m du premier candidat, mais les quatre points ne sont pas validés comme quatre carrefours distincts. Le candidat proche de « Sommet de l'Himalaya » peut correspondre à un raccordement de l'ancien monticule commercial ; le candidat proche de la pharmacie peut relever de l'axe vers le rond-point. Les branches doivent être contrôlées avec l'imagerie et les tags OSM.

### Éléments documentés

1. **Dalot / traversée hydraulique.** En juillet 2025, l'axe Pharmacie de Nzeng-Ayong – Rond-point a été fermé pour remplacer une buse métallique défectueuse/effondrée par un triple dalot en béton armé. Le chantier a duré bien plus longtemps que prévu et a fortement perturbé les déplacements. Le 20 mai 2026, Dépêches 241 rapporte la réouverture de l'axe échangeur–rond-point après près d'un an de travaux. Il faut donc intégrer une traversée hydraulique réelle dans le secteur, pas une simple route posée au-dessus d'un terrain plat.
2. **État de la route et drainage.** Le ministère des Travaux publics annonce le 15 mai 2026 la réouverture de l'axe rond-point–mairie, avec un taux d'avancement d'environ 95 %. Le curage des caniveaux était réalisé ; l'enrobé final et l'achèvement de l'assainissement restaient à faire à cette date, après une période d'observation de trois semaines. Cette source concerne cet axe vers la mairie et ne prouve pas l'état de toutes les voies de l'échangeur.
3. **Monticule et commerces démolis.** Le 1er août 2025, Gabonreview décrit la démolition de bars, bistrots, boutiques, petits commerces et de quelques habitations installés sur le monticule et le bas-côté de l'ancien feu tricolore. La source nomme notamment « l'Himalaya » et « Les Retrouvailles ». Ne pas reconstruire ces commerces comme des bâtiments permanents dans la version actuelle sans preuve de leur réinstallation.
4. **Assainissement et espace public.** Une opération municipale de février 2025 mentionne curage de caniveaux, désherbage, balayage et retrait d'installations aux abords de l'échangeur. Le drainage, les fossés et les bords de chaussée sont donc des éléments importants de l'identité du lieu.
5. **Voies nouvelles autour de la Cité de la Démocratie.** Le 25 août 2026, l'AGP rapporte un projet de libération d'emprises et de création de voies de desserte autour de la Cité de la Démocratie, qui concerne aussi l'échangeur de Nzeng-Ayong. La limite annoncée de 80 m à partir du mur de la Cité concerne l'emprise de ce projet précis ; elle ne constitue ni une nouvelle limite de notre carte de jeu, ni une autorisation d'étendre le monde au-delà des 72 polygones.

### Consignes de représentation 3D

- Construire séparément le rond-point, l'échangeur et les branches d'accès. Ne pas transformer tous les candidats SIG proches en un seul rond-point.
- Modéliser le triple dalot comme une infrastructure hydraulique sous la chaussée : trois ouvertures en béton, remblais et talus de raccordement, caniveaux et écoulement. Les dimensions exactes restent à relever.
- Ajouter les variations de niveau, les talus et les fossés ; les altitudes SRTM (16–18 m environ dans ces candidats) ne fournissent pas la cote du tablier ni la géométrie du dalot.
- Pour la scène actuelle, ne pas réinstaller automatiquement les bars et commerces démolis sur le monticule en août 2025. Les emplacements peuvent être occupés différemment selon la période et l'état du monde.
- Prévoir un état chantier/réhabilitation historique pour les scènes de 2025–début 2026, et un état post-réouverture pour la période ultérieure ; vérifier visuellement l'enrobé réellement posé après mai 2026 avant de figer les matériaux.
- La route vers la mairie est une liaison à documenter sur son propre tracé. Ne pas l'utiliser pour déduire la géométrie du rond-point ou du tablier de l'échangeur.

### Sources

- Ministère des Travaux publics, 16/05/2026 : https://infrastructures.gouv.ga/2026/05/16/le-ministre-edgard-moukoumbi-sur-le-terrain-pour-la-reouverture-de-laxe-rond-point-mairie-de-nzeng-ayong/
- Dépêches 241, 20/05/2026 : https://depeches241.com/?p=28734
- Gabonreview, 01/08/2025 : https://www.gabonreview.com/deguerpissement-chute-de-lhimalaya-et-de-les-retrouvailles-de-lechangeur-de-nzeng-ayong/
- Gabon Media Time, 26/03/2026 : https://gabonmediatime.com/nzeng-ayong-deux-ans-de-galere-pour-un-chantier-a-labandon/
- AGP, 25/08/2026 : https://agpgabon.ga/gabon-deguerpissements-autour-de-la-cite-de-la-democratie-la-gouverneure-de-lestuaire-rassure-les-populations-concernees/

**Statut de la fiche :** éléments historiques et travaux documentés ; correspondance des candidats SIG à contrôler ; géométrie 3D non commencée.


## 10.12 Fiche prioritaire — Rond-point de la Démocratie et échangeur de la Cité de la Démocratie (mise à jour au 01/12/2026)

### Ne pas confondre les nœuds du secteur

Les sources et la cartographie font apparaître plusieurs éléments voisins, mais distincts :
- le rond-point de la Démocratie, nœud de surface du boulevard Triomphal ;
- l'échangeur de la Cité de la Démocratie / ancienne RTG, avec une circulation « sous l'échangeur » ;
- les voies d'accès à la Cité et les dessertes longeant son enceinte ;
- l'axe ancien RTG – ancienne Sobraga, qui a connu des travaux de chaussée, de drainage et un aménagement de rond-point en octobre 2026.

La fiche porte sur le nœud de la Démocratie et son environnement immédiat. Les travaux de voirie plus éloignés vers Lac Bleu, Diba-Diba, Ondogo ou Nzeng-Ayong ne doivent être intégrés que pour les portions effectivement comprises dans les 72 polygones jouables.

### Correspondance SIG et inclusion dans le périmètre

Le référentiel SIG automatique a repéré trois candidats proches du repère de la Cité de la Démocratie. Ils figurent dans la couche issue du traitement contraint aux 72 polygones de gameplay : ils sont donc admissibles comme candidats de travail, mais leur identité routière exacte reste à confirmer dans QGIS.

| ID candidat | Latitude | Longitude | Branches détectées | Ways OSM | POI proche | Altitude DEM |
|---|---:|---:|---:|---:|---|---:|
| `LS-CF-AUTO-71D30F2D` | 0.4259458 | 9.4565611 | 4 | 4 | Armoire de rue / Caméra | 37,84 m |
| `LS-CF-AUTO-FD53D7CC` | 0.4259225 | 9.4564281 | 3 | 3 | Armoire de rue / Caméra | 37,80 m |
| `LS-CF-AUTO-F1C78486` | 0.4257960 | 9.4562847 | 4 | 4 | Caméra / Armoire de rue | 37,17 m |

Ces points sont espacés de quelques dizaines de mètres. Ils peuvent représenter des jonctions différentes, des accès ou des croisements issus de la topologie OSM. Le nombre de branches calculé automatiquement ne permet pas d'affirmer qu'il s'agit de trois carrefours indépendants, ni de reconstituer les voies sur et sous le pont. Aucun des trois ne doit être transformé directement en mesh sans lecture de l'imagerie et des tags `bridge`, `layer`, `oneway` et `junction`.

### Éléments confirmés par les sources

1. **Échangeur et circulation sous ouvrage.** Le dossier municipal de propreté 2024 distingue explicitement l'« échangeur Démocratie (sous l'échangeur) » dans le circuit de la Voie Express. L'inventaire SIG du dépôt identifie également deux ways OSM nommés « Échangeur Cité de la Démocratie » (IDs 448337123 et 448836549), balisés viaduc. Ces éléments confirment l'existence d'un niveau inférieur à traiter séparément du tablier, sans fournir les hauteurs ni les dimensions de l'ouvrage.

2. **Boulevard Triomphal et axe sous l'ancienne RTG.** L'Union rapporte le 31 octobre 2023 des embouteillages importants sur le tronçon Affaires étrangères – Rond-point de la Démocratie, en passant sous l'échangeur de l'ancienne RTG. Le flux concerne des véhicules de plusieurs gabarits. C'est un indice solide pour construire un nœud de circulation dense, mais pas une mesure du nombre de voies ou des files permanentes.

3. **Accès et continuité vers la Cité.** La description officielle du 1er arrondissement indique un itinéraire depuis le boulevard Léon-Mba jusqu'à l'ancienne RTG, puis une route conduisant à la Cité de la Démocratie ; devant le portail, une rue longe l'enceinte en direction du carrefour Siban Nzeng-Ayong. Cette description confirme une continuité routière entre ces repères, mais ne remplace pas un tracé SIG détaillé.

4. **Ancienne RTG – ancienne Sobraga : chantier distinct à proximité.** Le 14 octobre 2026, Gabon Daily News décrit la réhabilitation d'un tronçon d'environ 100 m entre le carrefour de l'ancienne RTG et celui de l'ancienne Sobraga. Les opérations mentionnées comprennent la réfection de chaussée, le réseau de canalisation et la réalisation d'un rond-point. Cette information ne prouve pas que le rond-point est le rond-point principal de la Démocratie : garder les deux objets séparés jusqu'à leur géolocalisation exacte.

5. **Nouvelles voies annoncées en 2026.** Le 25 août, l'AGP rapporte un projet de voies de desserte et de libération d'emprises autour de la Cité, avec des secteurs cités comme Diba-Diba, Ondogo, Lac Bleu, GP et l'échangeur de Nzeng-Ayong. Le 26 octobre, L'Union décrit un projet de route reliant les feux de Jeanne-Ébori à la voie de contournement, en passant par le boulevard de la Transition, Lac Bleu, Charbonnages et Diba-Diba, avec une chaussée projetée en 2×2 voies sur 30 m. Le 9 novembre, la Présidence précise notamment une liaison Lac Bleu–Diba-Diba et une voie 2×2 entre Jeanne-Ébori et la Voie Express. Ce sont des projets en cours de mise en œuvre, pas la preuve que ces routes sont déjà achevées ou que leur géométrie finale est visible dans les données OSM actuelles.

6. **Orthophoto historique.** Un document de la Banque mondiale de 2013 contient une orthophoto annotée de la zone du Centre technique de Libreville, avec des directions « vers le rond-point de la Démocratie », « vers l'ancien SOBRAGA », « ancien RTG » et « vers Nkembo ». La photo montre une grande voie longeant le site et une autre voie qui le contourne et rejoint le carrefour. Cette image est utile pour comprendre les relations spatiales historiques, mais elle est trop ancienne pour déduire les bâtiments, les clôtures ou les aménagements présents en décembre 2026.

### Consignes de représentation et de temporalité

- Séparer dans la scène : tablier de l'échangeur, appuis, bretelles, voies sous ouvrage, rond-point de surface, accès à la Cité et éventuels carrefours secondaires.
- Ne pas confondre le rond-point de la Démocratie, l'échangeur de l'ancienne RTG et le rond-point signalé sur le tronçon ancienne RTG–ancienne Sobraga.
- Prévoir une circulation dense et des files variables selon l'heure, plutôt que figer un embouteillage permanent. Les sources attestent des congestions, pas leur durée ni leur longueur exacte.
- Le DEM indique environ 37–38 m aux candidats SIG ; cette altitude est un échantillon du terrain naturel à résolution de 30 m, pas la cote du tablier, des rampes ou des chaussées.
- Les routes nouvelles de 2026 doivent être représentées comme des états de projet/chantier séparés de l'état existant. N'intégrer que les segments dans les 72 polygones et couper proprement les routes à la limite du périmètre jouable.
- L'orthophoto de 2013 sert de référence historique de topologie, pas de référence de textures ni d'état actuel.
- Avant Blender : ouvrir les trois candidats dans QGIS, afficher les ways OSM et leurs tags de niveau, superposer l'orthophoto disponible et des images aériennes récentes, puis dessiner manuellement les axes de chaque niveau.

### Sources

- Commune de Libreville, page du 1er arrondissement et description des limites/axes : https://libreville.ga/municipalite/premier-arrondissement/
- Commune de Libreville, appel d'offres n°004-AOO/2024/PE/CL/SG/DGF, circuit « échangeur Démocratie (sous l'échangeur) » : https://www.lejmp.ga/public/file_dossier/676143ae94db7.pdf
- L'Union, 31/10/2023, « Embouteillages : gros embarras au Rond-point de la Démocratie ! » : https://lunion-archives.org/web.11/dmdocuments/N14366-31-10-01-11-2023-006.pdf
- Gabon Daily News, 14/10/2026, « Un tronçon routier de 100 mètres en réhabilitation entre l'ancienne RTG et l'ancienne Sobraga » : https://fr.gabondailynews.com/public/index.php/fr/read/1333
- AGP, 25/08/2026, projet de voies de desserte autour de la Cité : https://agpgabon.ga/gabon-deguerpissements-autour-de-la-cite-de-la-democratie-la-gouverneure-de-lestuaire-rassure-les-populations-concernees/
- L'Union, 26/10/2026, route Jeanne-Ébori – voie de contournement via boulevard de la Transition, Lac Bleu, Charbonnages et Diba-Diba : https://www.union.sonapresse.com/fr/node/28824
- Présidence de la République, 09/11/2026, opérations de réaménagement urbain à Diba-Diba, Okala et Lac Bleu : https://presidence.ga/2026/11/09/operations-de-reamenagement-urbain-a-diba-diba-okala-et-lac-bleu-le-chef-de-letat-renforce-laccompagnement-des-familles/
- Banque mondiale, document E29250v40FRENC000PUBLIC00Box379870B, orthophoto historique de la zone du CTL, p. 7 : https://documents1.worldbank.org/curated/en/744961468009995599/pdf/E29250v40FRENC000PUBLIC00Box379870B.pdf

**Statut de la fiche :** inclusion des trois candidats dans l'extraction limitée aux 72 polygones confirmée ; topologie exacte et correspondance avec les différents niveaux de l'échangeur à valider dans QGIS ; chantier 3D non commencé.


## 10.13 Fiche prioritaire — Échangeur PK5 et ses raccordements (mise à jour au 01/12/2026)

### Lecture du site : un nœud à plusieurs niveaux

Le dossier municipal de propreté 2024 est particulièrement utile : il classe l'échangeur PK5 dans le circuit de la Voie Express « sous le pont », puis dans le circuit suivant « sur le pont ». Le même document rattache le secteur au réseau de passerelles piétonnes. Le marché de la Route Nationale distingue également le PK0, les feux STFO, l'échangeur PK5 « sur le pont », puis les ronds-points PK8, Hôpital Militaire et PK12. Il faut donc traiter séparément le tablier de la Voie Express, les voies au sol et les raccordements de la Route Nationale.

### Candidats SIG et périmètre

Deux candidats sont proches du POI OSM « Echangeur PK5 ». Ils proviennent de l'extraction contrainte aux 72 polygones de gameplay et sont donc des candidats admissibles, sous réserve du contrôle géométrique :

| ID candidat | Latitude | Longitude | Branches détectées | Ways OSM | Axes/POI proches | Altitude DEM |
|---|---:|---:|---:|---:|---|---:|
| `LS-CF-AUTO-BC4497DA` | 0.4077138 | 9.4688593 | 3 | 3 | Boulevard Monseigneur Jean-Rémi Bessieux / Transgabonaise ; Echangeur PK5 | 35,10 m |
| `LS-CF-AUTO-C770CF81` | 0.4077510 | 9.4687376 | 4 | 4 | Transgabonaise ; Echangeur PK5 | 37,54 m |

Les deux points sont distants d'environ 14 m. Ils ne doivent pas être interprétés automatiquement comme deux carrefours séparés : ils peuvent représenter des croisements de ways, deux raccordements proches ou des artefacts de topologie. Les directions de branches calculées par le script ne sont qu'un indice d'orientation et ne remplacent pas la lecture de la carte.

### Éléments documentés

1. **Organisation des niveaux.** Le dossier municipal de 2024 distingue expressément les zones sous le pont et sur le pont à PK5, et mentionne les passerelles piétonnes dans le même circuit de nettoyage. C'est une preuve administrative utile de l'existence d'espaces fonctionnels différents ; le document ne donne toutefois ni le nombre de piles, ni les hauteurs libres, ni les dimensions du tablier.

2. **Bretelle vers la Voie Express et station de pompage.** En mars 2024, le ministère de l'Énergie a annoncé la fermeture temporaire de la bretelle d'accès à la Voie Express dans le sens PK5–échangeur de Nzeng-Ayong, pour raccorder la station de pompage d'eau potable du PK5 à une canalisation en fonte DN 1000 dans le cadre du PIAEPAL. Le 8 mai 2024, Gabonreview rapporte une réouverture partielle de cette bretelle et un taux d'exécution du projet d'environ 80 %. La station de pompage et la canalisation constituent donc des repères d'infrastructure réels à replacer précisément, sans inventer leur volume visible depuis la route.

3. **Chaussée dégradée au pied de l'échangeur.** L'Union rapporte un accident survenu le 24 juillet 2025 vers 22 h, au pied de l'échangeur PK5, dans le sens Awendjé–échangeur de Nzeng-Ayong. Le conducteur aurait perdu le contrôle après avoir franchi un affaissement de la chaussée ; le véhicule a terminé dans un caniveau et endommagé des installations de la SEEG. Cette source documente un défaut localisé de chaussée et la proximité d'équipements SEEG, mais ne prouve pas que tout le carrefour était dégradé ni que l'affaissement existe encore en décembre 2026.

4. **Réfection et entretien en 2025.** Gabon Media Time rapporte en novembre 2025 une opération accélérée de remise en état sur plusieurs infrastructures de Libreville, en citant explicitement PK5 parmi les échangeurs concernés : bitume refait, caniveaux curés, ouvrages repeints en blanc, bordures redressées et nids-de-poule rebouchés. La source ne précise pas exactement quelles parties de PK5 ont reçu chacune de ces interventions. À utiliser comme indice d'une phase d'entretien, pas comme plan de rénovation détaillé.

5. **Vue photographique historique.** Afrikimages conserve une photographie légendée « La voie express vue de l'échangeur du PK5 à Libreville », datée du 27 novembre 2012. Elle peut servir à identifier l'angle de vue et l'aspect historique du corridor, mais elle ne représente pas l'état actuel. Son usage doit rester documentaire et respecter les droits de l'image ; ne pas l'intégrer directement comme texture du jeu sans autorisation.

6. **Attention à la liaison PK5–Nzeng-Ayong.** En avril 2022, une fermeture a été annoncée sur la voie de desserte allant de l'échangeur PK5 vers l'échangeur de la Cité de la Démocratie, à la suite d'un éboulement de talus et d'un risque pour une conduite SEEG. Cette information concerne la voie de desserte et son talus, pas une défaillance structurelle du tablier de PK5. Elle confirme néanmoins que les pentes, le drainage et les réseaux enterrés doivent être vérifiés sur les raccordements du corridor.

### Consignes de représentation

- Créer des objets distincts pour le tablier de la Voie Express, les piles/appuis, les bretelles, les voies sous l'ouvrage, les carrefours de surface et les cheminements piétons.
- Modéliser les passerelles seulement après avoir localisé leur implantation exacte sur imagerie récente. Le dossier de propreté confirme leur présence dans le circuit d'entretien, mais pas leur nombre ni leur forme.
- Replacer la station de pompage du PK5 et la conduite DN 1000 à partir de données SIG ou d'une photo géolocalisée ; ne pas dessiner une canalisation apparente si elle est enterrée.
- Prévoir un caniveau longitudinal et des raccordements de drainage, mais ne pas reproduire un affaissement de 2025 comme défaut permanent. Celui-ci peut être un événement historique ou un état temporaire du monde.
- Distinguer la voie express en hauteur de la Route Nationale et des voies de desserte. Les deux candidats SIG sont à vérifier avec `bridge`, `layer`, `oneway` et les géométries OSM avant de tracer les rampes.
- Les valeurs DEM de 35,10 m et 37,54 m sont des altitudes du terrain échantillonné à résolution de 30 m ; elles ne donnent pas la hauteur du tablier, ni le niveau des chaussées.
- Le modèle doit conserver la logique gabonaise de circulation, les véhicules de transport locaux et les usages piétons sous les ouvrages, sans transformer l'espace en échangeur autoroutier européen générique.

### Sources

- Commune de Libreville, appel d'offres n°004-AOO/2024/PE/CL/SG/DGF, circuits Voie Express et Route Nationale, p. 23 : https://www.lejmp.ga/public/file_dossier/676143ae94db7.pdf
- Gabonreview, 29/03/2024, fermeture de la bretelle PK5–échangeur Nzeng-Ayong pour raccordement de la station de pompage : https://www.gabonreview.com/libreville-la-bretelle-pk5-echangeur-nzeng-ayong-fermee-pendant-2-semaines/
- Gabonreview, 08/05/2024, ouverture partielle de la bretelle et avancement de la station de pompage : https://www.gabonreview.com/station-de-pompage-du-pk5-execution-a-80-et-ouverture-partielle-de-la-voie/
- L'Union, 26/07/2025, accident au pied de l'échangeur PK5 : https://www.union.sonapresse.com/index.php/fr/node/20139
- Gabon Media Time, 22/11/2025, opérations de réfection et d'entretien sur plusieurs échangeurs dont PK5 : https://gabonmediatime.com/gabon-cure-de-jouvence-dans-le-grand-libreville/
- Afrikimages, photographie de la Voie Express vue depuis l'échangeur PK5, 27/11/2012 : https://afrikimages.com/photos/gabon-libreville-43bb3bae-7c54-4d44-b6be-afa0298b0c24?locale=fr
- Médias 241, 29/04/2022, éboulement du talus sur la voie de desserte PK5–Cité de la Démocratie : https://medias241.ga/nzeng-ayong-le-ministere-des-tp-ferme-la-circulation-sur-une-partie-de-lechangeur/

**Statut de la fiche :** deux candidats admissibles au regard de l'extraction des 72 polygones ; organisation générale « sur le pont / sous le pont » confirmée par document municipal ; raccordements, piles, passerelles et position de la station de pompage à valider sur QGIS et imagerie récente ; géométrie 3D non commencée.

## 10.14 Fiche prioritaire — Pont / échangeur et rond-point d’Awendjé (mise à jour au 01/12/2026)

### Trois objets à traiter séparément

Le nom « Awendjé » recouvre ici plusieurs éléments routiers rapprochés. Pour éviter de créer un carrefour fictif ou de fusionner des niveaux différents, la scène doit distinguer :

1. **Le pont / échangeur d’Awendjé**, ouvrage porté par la Voie Express, avec une chaussée en hauteur, un tablier, des appuis et des accès en rampe.
2. **La circulation sous le pont**, explicitement désignée comme « échangeur Awendjé (sous le pont) » dans le marché public municipal de propreté 2024. Il s’agit du niveau inférieur à représenter indépendamment du tablier.
3. **Le rond-point d’Awendjé**, nœud de surface nommé séparément dans les sources et dans les données OSM. Il ne faut pas le confondre avec les croisements et raccordements situés immédiatement autour du pont.

Les axes Awendjé–Plein-Ciel et les accès vers IAI / Oloumi sont des corridors adjacents. Leur réhabilitation ou leurs incidents ne doivent pas être attribués automatiquement à la structure du pont.

### Candidats SIG dans le périmètre jouable

Les points ci-dessous proviennent de `intersections_candidates.csv`, généré par l'extraction limitée aux 72 polygones de gameplay. Ils sont admissibles pour le contrôle cartographique, mais leur position exacte et leur rôle doivent être vérifiés dans QGIS avec les ways OSM, leurs tags `bridge`, `layer`, `oneway` et les orthophotos.

| Secteur de travail | ID candidat | Latitude | Longitude | Branches | Ways OSM | POI proches | Altitude DEM |
|---|---|---:|---:|---:|---:|---|---:|
| Pont / raccordements | `LS-CF-AUTO-0FE3D8A4` | 0.3862682 | 9.4750489 | 5 | 5 | UGB / Pont Awendjé / Échangeur Awendjé | 8,66 m |
| Pont / raccordements | `LS-CF-AUTO-5D73EEEC` | 0.3862920 | 9.4748864 | 4 | 4 | Pont Awendjé / UGB / Échangeur Awendjé / Airtel Money | 8,99 m |
| Pont / raccordements | `LS-CF-AUTO-3488D654` | 0.3864009 | 9.4750603 | 4 | 6 | UGB / Pont Awendjé / Échangeur Awendjé | 9,26 m |
| Pont / raccordements | `LS-CF-AUTO-F04F398B` | 0.3866156 | 9.4750556 | 3 | 3 | Échangeur Awendjé / UGB / Pont Awendjé | 10,69 m |
| Rond-point | `LS-CF-AUTO-6A4227DC` | 0.3864567 | 9.4739981 | 3 | 2 | Rond-point Awendjé / abribus / Airtel Money | 13,25 m |
| Rond-point | `LS-CF-AUTO-1DAA7744` | 0.3866844 | 9.4737845 | 3 | 2 | Rond-point Awendjé | 14,67 m |

Les quatre candidats du premier groupe forment un petit nuage de nœuds à proximité des POI « Pont Awendjé » et « Échangeur Awendjé » : ils peuvent correspondre aux voies de raccordement, aux intersections au pied de l'ouvrage ou à des découpages topologiques OSM. Ils ne prouvent pas l'existence de quatre carrefours autonomes. Les deux candidats du second groupe sont rattachés au POI « Rond-point Awendjé », mais ne prouvent pas non plus deux ronds-points distincts. Les points automatiques ne constituent donc pas des emplacements de meshes prêts à l'emploi.

Les échantillons DEM de 8,66 à 14,67 m indiquent une différence de terrain entre les candidats, à confirmer par le profil topographique. Le MNT SRTM utilisé dans le projet a une résolution d'environ 30 m : il ne peut pas fournir les cotes du tablier, les hauteurs des piles, les pentes exactes des rampes ni les niveaux de chaussée.

### Éléments confirmés par les sources

1. **Organisation des niveaux et circulation sous l'ouvrage.** Le dossier d'appel d'offres de la Commune de Libreville de 2024 place l'« échangeur Awendjé (sous le pont) » sur le lot 2 de la Voie Express, entre PK5 et IAI ; le même circuit inclut les passerelles piétonnes. La formulation confirme une voie ou zone de circulation sous l'ouvrage. Elle ne fournit ni le plan des rampes ni les dimensions du pont. Source : appel d'offres n°004-AOO/2024/PE/CL/SG/DGF, p. 22–23.

2. **Pont ancien, daté de 1996.** Gabon Media Time rapporte le 30 avril 2023 que le pont a été construit en 1996. Son reportage décrit à cette date des dégradations visibles sur les fondations, des fissures du tablier et des piliers, ainsi que des infiltrations d'eau au droit de fissures associées aux fixations de panneaux publicitaires. La chaussée était également crevassée et génératrice d'embouteillages. Il s'agit d'un constat journalistique daté de 2023, pas d'un diagnostic structurel officiel ni d'une preuve de l'état actuel.

3. **Réparations nocturnes en janvier 2025.** Le 28 janvier 2025, Gabon Media Time relaie une annonce du ministère des Travaux publics : fermeture nocturne de l'échangeur, de 20 h à 6 h pendant cinq jours, pour des travaux de réparation, avec signalisation temporaire et déviations. Cette information confirme une intervention sur l'ouvrage, sans décrire les éléments remplacés ou réparés.

4. **Sécurité piétonne et traversées.** Une tribune publiée le 21 mars 2025 décrit des piétons traversant directement la voie rapide sous l'échangeur malgré l'existence de passages piétons prévus. Elle demande l'ajout d'une barrière physique. Cette tribune constitue un témoignage d'usage et une alerte, pas un plan officiel de sécurité. Elle montre qu'il faut prévoir des piétons sous l'ouvrage et des traversées non conformes comme comportements possibles, sans en faire une animation permanente ni inventer une passerelle aérienne sur le site.

5. **Passerelles : ne pas confondre Awendjé et Plein-Ciel.** L'Union du 12 septembre 2017 présente explicitement une passerelle métallique à Plein-Ciel. Un article de L'Union en 2020 décrit cette passerelle de Plein-Ciel comme la seule passerelle visible sur ce corridor, tandis que les échangeurs d'Awendjé et d'autres secteurs disposaient de trottoirs sur leurs ouvrages. Le dossier municipal 2024 cite les passerelles piétonnes dans le circuit de nettoyage, mais ne permet pas d'affirmer qu'une passerelle aérienne indépendante existe à Awendjé. Pour la scène, représenter d'abord les cheminements piétons sur le pont et sous celui-ci ; ne pas importer la passerelle de Plein-Ciel au-dessus d'Awendjé.

6. **Entretien et état de chaussée en 2025–2026.** Gabon Media Time rapporte le 22 novembre 2025 une opération de remise en état touchant explicitement le rond-point Awendjé, avec réfection de bitume sur plusieurs axes, curage de caniveaux, peinture blanche de certains échangeurs, redressement de bordures et rebouchage de nids-de-poule. La source ne détaille pas précisément chaque intervention au pont d'Awendjé. Le 5 février 2026, le même média décrit la réhabilitation de l'axe Awendjé–Plein-Ciel : la chaussée de ce corridor avait été très dégradée, puis recouverte de goudron sur le linéaire observé au 1er février 2026, alors que les travaux étaient encore en cours. Ce chantier concerne le corridor vers Plein-Ciel, pas une preuve de réfection intégrale du tablier.

7. **Aléa météorologique localisé.** Le 5 avril 2025, un arbre déraciné par les fortes pluies a bloqué la montée de l'échangeur et la voie menant vers IAI et Oloumi. Les riverains ont dégagé un passage partiel avant l'intervention attendue des services municipaux. C'est un événement ponctuel, utile pour un scénario dynamique de saison des pluies, pas un élément permanent du décor.

8. **Usages commerciaux à proximité.** En février 2024, les commerçants installés sur les trottoirs d'Awendjé, Lalala et IAI ont été relogés au marché IAI Market, annoncé avec près de 500 étals. Cela ne prouve pas que tous les vendeurs ont quitté définitivement les abords d'Awendjé. Un article de 2019 décrivait déjà des commerçants occupant les trottoirs du rond-point ; les sources plus récentes doivent primer pour l'état de référence choisi. Prévoir des occupations commerciales variables et datées, pas un marché informel permanent posé sur chaque trottoir.

### Consignes de représentation 3D et de simulation

- Construire l'ouvrage en pièces indépendantes : tablier, piles/appuis, garde-corps, chaussée portée, éventuels trottoirs du pont, rampes de montée et descente, puis voies inférieures.
- Reconstituer les voies sous le pont à partir des axes routiers OSM et d'images aériennes récentes. Le marché public confirme le niveau inférieur, mais pas sa forme exacte, son nombre de branches ni ses rayons de giration.
- Traiter le rond-point comme un objet de surface distinct. Contrôler le contour de l'îlot central, les entrées/sorties et les raccordements dans QGIS ; ne pas prendre les deux points de rond-point comme deux ronds-points.
- Ne pas ajouter une passerelle aérienne au droit du pont sans photographie géolocalisée ou donnée SIG probante. La passerelle métallique connue dans les sources est à Plein-Ciel.
- Ne pas reproduire les fissures de 2023 comme état permanent : les travaux de réparation de janvier 2025 et les opérations d'entretien de novembre 2025 imposent de choisir une période de jeu et de vérifier l'état visuel post-travaux. Une variante historique dégradée peut être conservée comme état temporel.
- Prévoir des trottoirs et des cheminements piétons protégés sur les ouvrages, mais simuler ponctuellement des traversées dangereuses sous le pont si le système de circulation piétonne le permet. Ne pas bloquer artificiellement les voies ni transformer le danger en comportement universel.
- Ajouter un scénario de pluie forte avec arbre tombé / branche sur la montée uniquement comme événement rare et réinitialisable ; ne pas laisser un arbre en travers de la route dans l'état normal.
- Sur les abords, représenter un mélange de stations-service, petits commerces, abribus, enseignes et habitat seulement après calage sur POI et imagerie. Les POI OSM proches (UGB, Airtel Money, Engen, TotalEnergies, EPI, Cité Damas) sont des repères de recherche, pas une preuve que chaque enseigne est visible depuis chaque branche.
- Garder l'identité des transports gabonais et le trafic urbain local. Ne pas créer un échangeur autoroutier générique de type européen.
- Toute route ou bretelle doit être coupée à la limite exacte des 72 polygones jouables ; les secteurs au-delà servent seulement de contexte documentaire.

### Sources

- Commune de Libreville, appel d'offres n°004-AOO/2024/PE/CL/SG/DGF, p. 22–23, « Échangeur Awendjé (sous le pont) » : https://www.lejmp.ga/public/file_dossier/676143ae94db7.pdf
- Gabon Media Time, 30/04/2023, état du pont et fissures observées : https://gabonmediatime.com/libreville-lechangeur-dawendje-etat-degradation-nez-barbe-nkouma-emane/
- Gabon Media Time, 28/01/2025, fermeture nocturne pour réparations : https://gabonmediatime.com/gabon-les-tp-annoncent-la-fermeture-nocturne-de-lechangeur-dawendje/
- Gabonreview, 21/03/2025, tribune sur les traversées piétonnes dangereuses : https://www.gabonreview.com/tribune-awendje-un-echangeur-des-dangers-une-solution/
- L'Union, 12/09/2017, passerelle piétonne de Plein-Ciel et photographie de l'échangeur Awendjé : https://lunion-archives.org/web.11/dmdocuments/N12519-12-09-2017-007.pdf
- L'Union, 28/07/2020, insuffisance de passerelles sur le corridor et trottoirs sur les échangeurs : https://www.lunion-archives.org/web.11/dmdocuments/N13382-28-07-2020-006.pdf
- Gabon Media Time, 22/11/2025, opération d'entretien dans le Grand Libreville, dont le rond-point Awendjé : https://gabonmediatime.com/gabon-cure-de-jouvence-dans-le-grand-libreville/
- Gabon Media Time, 05/02/2026, réhabilitation de l'axe Awendjé–Plein-Ciel : https://gabonmediatime.com/gabon-laxe-awendje-plein-ciel-enfin-un-nouveau-visage-se-dessine/
- Gabonews, 16/02/2024, relogement des commerçants d'Awendjé, Lalala et IAI vers IAI Market : https://m.gabonews.com/fr/actus/societe/article/libreville-les-commercants-d-awendje-lalala-et-iai

**Statut de la fiche :** six candidats SIG admissibles au regard de l'extraction des 72 polygones ; séparation pont / voie sous ouvrage / rond-point étayée par les sources ; géométrie exacte des voies, tablier, piles, rampes et trottoirs à contrôler dans QGIS et sur imagerie récente ; modélisation 3D non commencée.

## 10.15 Fiche prioritaire — Échangeur de Lalala, marché et voies de desserte (mise à jour au 01/12/2026)

### Distinguer les objets du secteur

Les sources publiques montrent qu'il ne faut pas traiter « Lalala » comme un seul carrefour. Au minimum, séparer :

1. **L'échangeur de Lalala sous la Voie Express** : ouvrage et circulation au niveau inférieur, nommé explicitement dans le marché municipal de propreté 2024.
2. **L'échangeur IAI sur le pont** : ouvrage distinct, placé en amont dans le même circuit administratif.
3. **Le marché de Lalala sur le pont** : repère séparé dans le circuit du 5e arrondissement ; ne pas le fusionner avec l'échangeur de Lalala.
4. **Le quartier Lalala Dakar et ses voies secondaires**, dont l'axe IAI Mosquée–Lalala Dakar Boucherie.
5. **L'accès au CAPAL**, pôle de pêche artisanale et de commerce de produits halieutiques.
6. **Lalala à gauche et sa « Dorsale »**, secteur concerné par un programme de voirie et de drainage. Les limites exactes entre Lalala à gauche, Lalala Dakar, Lalala droite et les voies du jeu doivent être vérifiées sur le périmètre et la cartographie.

Le marché municipal distingue également le « Pont NOMBA » à l'extrémité du circuit de la Voie Express zone B. Ce repère ne doit pas être assimilé au pont du marché de Lalala ou à l'échangeur de Lalala.

### Candidats SIG extraits dans les 72 polygones

Les lignes ci-dessous sont issues de `data/analysis/carrefours_jouables/intersections_candidates.csv`. L'extraction est contrainte à l'union des 72 polygones de gameplay. La présence dans le fichier signifie que le point est dans la zone d'étude du jeu ; elle ne confirme ni son nom exact, ni qu'il s'agit d'un carrefour autonome.

| Secteur à contrôler | ID candidat | Latitude | Longitude | Branches | Ways OSM | Repères proches | Altitude DEM |
|---|---|---:|---:|---:|---:|---|---:|
| Échangeur Lalala | `LS-CF-AUTO-41AC67B6` | 0.3616531 | 9.4700896 | 5 | 3 | Lalala Echangeur / poste de contrôle / caméras | 10,00 m |
| Échangeur Lalala | `LS-CF-AUTO-980EE3C7` | 0.3618220 | 9.4700297 | 3 | 2 | Lalala Echangeur / poste de contrôle / caméras | 10,00 m |
| Carrefour commercial proche | `LS-CF-AUTO-550BB6EE` | 0.3624038 | 9.4692097 | 3 | 2 | Sipagel-Lalala / Centre Noor / abribus | 8,24 m |
| Carrefour commercial proche | `LS-CF-AUTO-A08828C5` | 0.3625240 | 9.4694153 | 4 | 5 | Avenue Nguema Assoumou / Chef du Pain / Sipagel-Lalala | 9,01 m |
| Carrefour commercial proche | `LS-CF-AUTO-C7311366` | 0.3628501 | 9.4690963 | 9 | 6 | Avenue Nguema Assoumou / rue Bonaventure Aworet / Centre Noor / Cecado | 10,26 m |

Les deux candidats d'échangeur sont espacés d'environ 20 m et portent le même POI OSM. Ils peuvent être des nœuds du même système de rampes ou des croisements topologiques, pas deux échangeurs. Le point à neuf branches du secteur commercial doit être vérifié : il peut agréger plusieurs voies proches et ne doit pas être modélisé comme un carrefour à neuf branches sans examen de la géométrie.

Le candidat `LS-CF-AUTO-C5586F73` (0.3731393, 9.4758989 ; 4 branches ; 4 ways ; Boulevard des Bantu ; Marché municipal d'IAI ; altitude DEM 8,66 m) est un repère SIG du secteur IAI, mais il ne représente pas le marché de Lalala. Il est conservé comme repère de transition uniquement, et ne doit pas être intégré à la fiche du marché de Lalala sans vérification du périmètre et de l'identité du marché.

Les altitudes DEM de 8,24 à 10,26 m sont des échantillons du terrain naturel à environ 30 m de résolution. Elles ne donnent pas la hauteur du tablier, la pente des bretelles, ni les cotes de la chaussée sous l'ouvrage.

### Éléments documentés

1. **L'échangeur Lalala est bien identifié comme niveau inférieur.** Le dossier d'appel d'offres de la Commune de Libreville de 2024 place le circuit de la Voie Express zone B entre PK5, Awendjé, IAI et Lalala, et désigne explicitement « Echangeur Lalala (sous le pont) ». Le même circuit mentionne les passerelles piétonnes. Cette formulation établit le niveau sous l'ouvrage et la présence de cheminements piétons dans le corridor d'entretien, mais ne précise pas le nombre, la forme ou l'emplacement exact des passerelles à Lalala.

2. **Le marché de Lalala est un repère distinct.** Dans le circuit du 5e arrondissement, le même document cite « Marché de Lalala (sur le pont) », puis CECADO Lalala, les environs de l'Église du Christianisme Céleste, le Centre de Santé de Lalala et l'échangeur IAI « sur le pont ». La succession des repères doit être reportée dans QGIS pour déterminer leur implantation exacte. Ne pas déduire de cette seule mention que le marché se trouve sur le tablier de l'échangeur de Lalala.

3. **Réaménagement des voies secondaires lancé en juillet 2025.** L'AGP rapporte le lancement des travaux dans le quartier Lalala le 9 juillet 2025. Le programme commence par l'inspection des constructions empiétant sur le domaine public et prévoit la libération des emprises, notamment par démolition de portions non conformes. L'article évoque l'état dégradé antérieur de certaines routes et les inquiétudes des habitants. Cela justifie un état chantier daté et des changements de façades/retraits de clôtures uniquement là où ils sont géolocalisés, pas une démolition généralisée du quartier.

4. **Axe IAI Mosquée–Lalala Dakar Boucherie.** Le 19 mars 2026, Gabon Media Time décrit le lancement des préparatifs d'un aménagement de 411 m, avec chaussée en béton de 8 m, entre la Mosquée d'IAI et la Boucherie de Lalala Dakar. L'article mentionne une visite de terrain le 18 mars, l'adaptation du projet à la morphologie de la route existante et des constructions susceptibles d'être démolies pour libérer l'emprise. Il s'agit d'un axe local précis, pas de la preuve d'un élargissement de toutes les routes de Lalala.

5. **La Dorsale de Lalala à gauche et les eaux pluviales.** Le 16 octobre 2026, Gabon Daily News décrit un programme de 2,15 km comprenant la route principale dite « la Dorsale » sur 10 m et six voies secondaires de 8 m. Le média signale les difficultés de circulation et d'évacuation des eaux pluviales, particulièrement pendant les fortes pluies. Les largeurs annoncées sont des caractéristiques du programme publié, pas des mesures à appliquer à chaque rue du quartier. Le tracé précis et le statut d'avancement doivent être vérifiés avant d'en faire des dimensions de scène.

6. **CAPAL : accès réhabilité et activité logistique réelle.** Le 18 juillet 2026, Gabon Media Time rapporte que la voie d'accès au Centre d'appui à la pêche artisanale de Libreville (CAPAL) a été réhabilitée et élargie. Le site est décrit comme un pôle d'approvisionnement en produits halieutiques fréquenté quotidiennement par des pêcheurs, commerçants, transporteurs et consommateurs ; les véhicules transportant poissons et produits de la mer y circulent. C'est un bon point d'appui pour une simulation de livraison et d'activité matinale, mais l'article ne donne ni coordonnées précises de la voie ni plan de circulation interne.

7. **Route locale n°100 vers le pont du marché d'Oloumi.** Le Journal officiel du 21 août 2026 republie le décret de déclaration d'utilité publique concernant une emprise de 20 m de part et d'autre de la route locale n°100, entre l'échangeur de Lalala à droite et le pont du marché d'Oloumi, pour un aménagement en 2×2 voies. Ce document confirme un projet/corridor administratif. Il ne prouve pas que les travaux sont achevés, ni que l'intégralité de cet axe est dans les 72 polygones jouables. N'intégrer que la portion réellement comprise dans le périmètre validé et couper la route à sa limite.

8. **Marché et commerces de proximité.** Le document municipal de 2024 distingue le marché de Lalala, CECADO Lalala, le Centre de Santé et les principales rues de Lalala Dakar. Les sources consultées ne permettent pas de confirmer un état actuel détaillé des étals, horaires ou façades. Le marché doit donc être placé après géolocalisation, avec une activité variable selon l'heure et le jour, plutôt que de transformer chaque bord de route en marché permanent.

### Consignes de représentation et de simulation

- Construire l'échangeur de Lalala en objets séparés : tablier, appuis, rampes, voies sous ouvrage, trottoirs, garde-corps, drainage et éclairage. Les voies du dessous et celles du dessus doivent avoir des altitudes et collisions distinctes.
- Ne pas fusionner l'échangeur Lalala, l'échangeur IAI, le marché de Lalala sur le pont et le Pont Nomba. Vérifier les relations spatiales sur l'orthophoto et les axes OSM avant de placer les objets.
- Reconstituer les passerelles piétonnes à partir de leur emplacement réel. Le marché de propreté confirme qu'elles font partie du circuit de la zone B, mais pas leur nombre précis autour de Lalala.
- Dans Lalala Dakar, différencier l'axe de 411 m IAI Mosquée–Boucherie de Lalala des autres routes secondaires. Le béton de 8 m annoncé concerne ce projet seulement.
- Dans Lalala à gauche, utiliser la Dorsale et les six voies secondaires comme un programme de voirie distinct. Ajouter des caniveaux, points bas et écoulements pluviaux selon topographie et observations, sans inonder toutes les rues uniformément.
- Pour le CAPAL, prévoir un flux de véhicules de livraison, de transport de poissons, de commerçants et de clients, avec intensité plus forte le matin. Garder les véhicules de transport et les activités de vente adaptés au contexte gabonais ; ne pas inventer un port industriel.
- L'accès au CAPAL étant annoncé réhabilité en juillet 2026, ne pas utiliser automatiquement les anciens nids-de-poule comme état actuel. Conserver un état antérieur pour une période historique si le jeu gère les époques.
- Le projet de route locale n°100 vers Oloumi doit rester une donnée de contexte tant que le tracé et l'inclusion dans les polygones ne sont pas vérifiés. Ne pas étendre le monde jouable vers Oloumi au-delà de sa limite validée.
- Les travaux de 2025–2026 doivent pouvoir exister comme phases datées (chantier, réouverture, état réhabilité), sans supposer que chaque projet annoncé est achevé au 1er décembre 2026.
- Avant Blender, afficher les cinq candidats dans QGIS, charger les ways OSM, examiner les niveaux `bridge` / `layer`, mesurer les distances entre points et confronter les axes à une imagerie récente. Vérifier le contour exact des 72 polygones avant tout raccordement.

### Sources

- Commune de Libreville, appel d'offres n°004-AOO/2024/PE/CL/SG/DGF, circuit Voie Express zone B et circuit du 5e arrondissement, p. 22–23 : https://www.lejmp.ga/public/file_dossier/676143ae94db7.pdf
- AGP, 09/07/2025, lancement des travaux des voies secondaires de Lalala : https://agpgabon.ga/gabon-infrastructures-debut-des-travaux-damenagement-des-voies-secondaires-a-lalala/
- Gabon Media Time, 19/03/2026, axe IAI Mosquée–Lalala Dakar Boucherie (411 m, chaussée de 8 m) : https://gabonmediatime.com/libreville-lancement-des-travaux-damenagement-de-laxe-iai-lalala-dakar/
- Gabon Daily News, 16/10/2026, Dorsale et six voies secondaires de Lalala à gauche : https://fr.gabondailynews.com/public/index.php/fr/read/1353
- Gabon Media Time, 18/07/2026, réhabilitation de la voie d'accès au CAPAL : https://gabonmediatime.com/libreville-la-route-du-capal-entierement-rehabilitee-pour-soutenir-la-peche-artisanale/
- Journal officiel de la République gabonaise, 21/08/2026, décret relatif à la route locale n°100 entre l'échangeur de Lalala à droite et le pont du marché d'Oloumi : https://journal-officiel.ga/747-0021-pr-mpitpthtat/
- Le JMP, marché approuvé n°95/MTPC/SG/2025, réaménagement des voiries du 5e arrondissement, quartier Lalala, approuvé le 22/01/2026 : https://lejmp.com/marches_approuves/n95-mtpc-sg-2025/
- Le JMP, marché approuvé n°90/MTPC/SG/2025, réhabilitation de la Voie Express échangeur Charbonnages–échangeur Lalala à droite, approuvé le 15/01/2026 : https://lejmp.com/marches_approuves/n90-mtpc-sg-2025/

**Statut de la fiche :** cinq candidats SIG de travail pour l'échangeur et les carrefours proches, tous issus de l'extraction limitée aux 72 polygones ; existence du niveau sous l'échangeur confirmée par marché municipal ; marché, IAI, Pont Nomba et CAPAL identifiés comme repères distincts ; géométrie exacte des ouvrages et statut détaillé des chantiers à contrôler dans QGIS et sur imagerie récente ; modélisation 3D non commencée.

## 10.16 Fiche prioritaire — Oloumi, marché CTRI, Plaine Niger et Sogatol (mise à jour au 01/12/2026)

### Découpage du secteur et contrôle du périmètre

Oloumi n'est pas un seul carrefour. Les sources et l'extraction SIG conduisent à distinguer quatre sous-secteurs qui ne doivent pas être fusionnés :

1. **Marché municipal d'Oloumi / marché national CTRI** : enceinte commerciale inaugurée en janvier 2025, avec ses accès et ses voies de desserte.
2. **Axe CAPAL–marché d'Oloumi** : liaison logistique vers le Centre d'appui à la pêche artisanale, réaménagée en 2026.
3. **Plaine Niger** : secteur municipal et scolaire avec des axes propres, à distinguer des accès du marché.
4. **Zone industrielle d'Oloumi / Sogatol** : voiries d'activités, carrefour Sogatol et projet de flyover étudié en 2025.

Le contrôle du référentiel docs/REFERENTIEL_CARREFOURS_PERIMETRE_JOUABLE.md indique que les secteurs Oloumi et Sogatol sont admis dans les 72 polygones de gameplay. Les candidats ci-dessous proviennent du CSV d'extraction qui teste les intersections dans l'union de ces polygones. Ils sont donc dans le périmètre de la version actuelle, mais leur correspondance avec un carrefour réel reste à vérifier visuellement. **Ne pas utiliser la simple enveloppe géographique ni prolonger automatiquement les routes jusqu'au pont du marché d'Oloumi** : chaque tronçon et chaque asset doivent rester dans les polygones.

### Candidats SIG à examiner dans QGIS

| Sous-secteur | ID candidat | Latitude | Longitude | Branches / ways | Repères OSM proches | Altitude SRTM |
|---|---|---:|---:|---:|---|---:|
| Marché municipal | LS-CF-AUTO-D6020196 | 0.3704367 | 9.4621315 | 3 / 3 | Cecado / Marché municipal d'Oloumi | 7,46 m |
| Marché municipal | LS-CF-AUTO-2E132407 | 0.3705989 | 9.4618345 | 3 / 2 | Marché municipal d'Oloumi / TOTAL Marché Oloumi | 6,03 m |
| Marché municipal | LS-CF-AUTO-2F277E6C | 0.3707967 | 9.4615292 | 3 / 2 | TOTAL Marché Oloumi / Marché municipal d'Oloumi | 5,44 m |
| Marché municipal | LS-CF-AUTO-BF6D61D5 | 0.3708925 | 9.4614111 | 4 / 2 | TOTAL Marché Oloumi | 5,09 m |
| Accès / Pharmacie d'Oloumi | LS-CF-AUTO-17647C55 | 0.3725935 | 9.4594258 | 6 / 4 | Pharmacie d'Oloumi / Technical plus | 8,83 m |
| Accès / Pharmacie d'Oloumi | LS-CF-AUTO-6FF8B1A3 | 0.3727534 | 9.4594030 | 6 / 6 | Gates / Pharmacie d'Oloumi | 8,87 m |
| Plaine Niger | LS-CF-AUTO-5105932F | 0.3740897 | 9.4595550 | 3 / 2 | Avenue Louis Bigman Idjongo / Mairie de Plaine Niger | 13,77 m |
| Plaine Niger | LS-CF-AUTO-83E577E4 | 0.3746892 | 9.4598052 | 3 / 2 | Avenue Anguilet Kowet Pither / Avenue Louis Bigman Idjongo / collège | 15,46 m |
| Zone industrielle | LS-CF-AUTO-4334A628 | 0.3758940 | 9.4682740 | 3 / 2 | Avenue Nelson Mandela / Gabon Meca-Oloumi | 9,29 m |
| Zone industrielle | LS-CF-AUTO-C1A908DA | 0.3759743 | 9.4686179 | 3 / 2 | Avenue Nelson Mandela / Gabon Meca-Oloumi / Pièces Equip'Auto | 10,04 m |
| Zone industrielle | LS-CF-AUTO-F8A70ED4 | 0.3760895 | 9.4691289 | 3 / 2 | Avenue Nelson Mandela / Pièces Equip'Auto / Bricorama | 11,08 m |
| Sogatol | LS-CF-AUTO-F89ED7D8 | 0.3765337 | 9.4710041 | 3 / 2 | Avenue Nelson Mandela / Foberd Sogatol | 17,17 m |
| Sogatol | LS-CF-AUTO-54AD6750 | 0.3776776 | 9.4729182 | 3 / 4 | Commissariat de police de Sogatol | 12,94 m |
| Sogatol | LS-CF-AUTO-9123D9A7 | 0.3777979 | 9.4723224 | 3 / 2 | Boulevard des Bantu / Commissariat de police de Sogatol | 14,72 m |

**Lecture correcte de l'extraction :** le nombre de branches est un résultat topologique calculé sur les lignes routières OSM, pas le nombre de voies visibles ni le nombre de branches d'un giratoire. Les deux candidats proches du marché, et les deux candidats proches de la pharmacie, peuvent représenter des nœuds successifs d'un même accès. Ne pas créer quatorze carrefours 3D indépendants sur la seule base de ce tableau. Les altitudes sont des échantillons du terrain naturel à résolution d'environ 30 m, jamais des hauteurs de tablier ou des cotes de chaussée.

### Faits documentés et conséquences pour la scène

1. **Marché national CTRI.** Le Gouvernement indique que le marché a été inauguré le 31 janvier 2025 et comprend plus de 150 étals répartis dans 34 boxes. Il est situé dans la zone industrielle d'Oloumi. C'est une infrastructure marchande identifiable à représenter comme un ensemble bâti organisé, pas comme une simple succession de vendeurs installés sur les trottoirs. Source officielle : Gouvernement, 31/01/2025.

2. **Gestion et fonctionnement du marché en 2026.** Le 30 octobre 2026, l'AGP rapporte une réunion d'urgence du maire avec le collectif des commerçants du marché CTRI après une contestation liée à l'occupation des emplacements et à des travaux dans l'enceinte. La mairie précise qu'un box devait être aménagé pour la Direction des affaires sociales et du stockage temporaire de matériel. Cette information confirme une vie commerciale et une gestion municipale active, mais ne justifie pas de représenter une casse généralisée ni un conflit permanent. L'article du 14 août 2026 sur un chantier irrégulier signale une construction sans permis sur un bassin versant au niveau du marché et l'arrêt demandé des travaux : ne pas reproduire ce chantier comme bâtiment achevé. Sources : AGP 30/10/2026 ; Gabon Media Time 14/08/2026.

3. **Axe CAPAL–marché d'Oloumi.** Le 22 juillet 2026, l'AGP constate une avancée significative du réaménagement de cette voie. Les témoignages décrivent un ancien accès boueux et difficile, puis une route devenue praticable, avec une prise de taxi facilitée à la barrière du CAPAL. Le reportage confirme l'axe et son rôle de desserte ; il ne fournit ni largeur mesurée, ni plan d'intersection, ni preuve que chaque branche de l'accès est achevée. Représenter une liaison réhabilitée et une activité de taxis/livraisons, mais relever le tracé, les limites et les finitions sur imagerie récente avant de fixer les dimensions.

4. **Route locale n°100 — Lalala à droite vers le pont du marché d'Oloumi.** Le Journal officiel republie le 21 août 2026 le décret de déclaration d'utilité publique, signé le 16 janvier 2013, pour une bande de 20 m de part et d'autre de l'axe, en vue d'un aménagement en 2×2 voies. C'est la preuve d'une emprise administrative et d'un projet routier, pas la preuve que le 2×2 voies est construit ou achevé en 2026. Le tracé doit être comparé aux 72 polygones et coupé à la limite exacte ; ne pas importer la totalité de la liaison si une partie sort du périmètre.

5. **Sogatol et flyover.** Un procès-verbal de réunion technique du 7 août 2025, attribué à la cellule de suivi du ministère des Travaux publics, documente des options d'implantation du flyover Sogatol et une épure de giration du carrefour. Il évoque une entrée de giratoire élargie dans les sens IAI/Sogatol et FOPI/Sogatol, le repositionnement des îlots de gestion des flux FOPI/Oloumi et Oloumi/IAI, ainsi que l'étude de mouvements U-turn. Un autre point traite du déplacement/protection d'un câble haute tension de 90 kV. Ces éléments prouvent un projet technique étudié et des contraintes de réseaux ; ils ne prouvent pas que le flyover, le giratoire et les îlots ont tous été construits dans la configuration présentée. Avant de modéliser un ouvrage surélevé, obtenir une orthophoto récente et les plans d'exécution géoréférencés.

6. **Eaux pluviales et bassins versants.** L'AFD décrit Libreville comme une ville de petites collines formant 21 bassins versants, avec des écoulements naturels souvent obstrués par constructions, végétation ou déchets. Son projet d'assainissement a traité certains points noirs dans la zone économique d'Oloumi. En août 2026, Gabon Media Time rapporte une construction irrégulière sur un bassin versant près du marché ; en novembre 2025, la presse rapporte des inondations observées à Oloumi pendant les pluies. Ces sources justifient de cartographier les talwegs, drains, points bas et passages hydrauliques, mais pas d'inonder toute la zone industrielle en permanence. Source de fond : AFD, projet d'assainissement pluvial de Libreville ; sources datées : GMT 14/08/2026 et La Lettre Verte 06/11/2025.

### Consignes de modélisation et simulation

- Créer des sous-ensembles indépendants : marché CTRI, accès du marché, axe CAPAL, Plaine Niger, voiries industrielles et carrefour Sogatol. Les séparer par leurs vraies connexions routières, pas par un simple rayon autour des POI.
- Pour le marché CTRI, utiliser une emprise compacte avec boxes/étals organisés, circulations internes, accès piétons et zone de desserte. Le chiffre de 150+ étals et 34 boxes est une donnée de capacité publiée, pas une obligation d'afficher tous les étals individuellement à l'écran.
- Simuler les flux du marché selon l'heure : piétons et commerçants en journée, arrivées de marchandises, taxis et véhicules utilitaires autour des accès. Éviter un embouteillage permanent artificiel.
- Pour CAPAL, privilégier les mouvements de livraison et de transport de produits halieutiques, notamment le matin ; conserver la route réhabilitée comme état de référence post-juillet 2026, avec état ancien seulement dans un scénario historique.
- Pour Sogatol, séparer le giratoire au sol, les îlots directionnels, les mouvements de demi-tour, les bretelles et l'éventuel tablier du flyover. Ne pas fixer le nombre de piles, la hauteur du tablier ou les rampes sans plan ou imagerie géoréférencée.
- Relever les caniveaux, drains, talwegs et points bas dans QGIS. Le relief varie entre les candidats (environ 5 à 17 m SRTM) ; utiliser le MNT pour le terrain naturel et non pour déduire directement le profil de chaussée.
- N'ajouter aucun grand bassin, canal bétonné, bâtiment irrégulier ou zone inondée sans géolocalisation. Prévoir l'eau comme événement de pluie et ruissellement localisé, avec obstruction des drains seulement comme état variable documenté.
- Couper les routes et emprises de projet à la frontière réelle des 72 polygones. Le pont du marché et la suite de la route locale n°100 ne donnent aucun droit d'étendre la carte jouable hors de cette frontière.
- Avant Blender : afficher les 14 candidats dans QGIS, joindre les ways OSM et les POI, inspecter les attributs de niveaux/ouvrages, grouper les nœuds proches, puis confronter le résultat à une imagerie récente. Aucun asset 3D n'est créé par cette fiche.

### Sources

- Gouvernement gabonais, 31/01/2025, inauguration du marché national CTRI d'Oloumi : https://gouvernement.ga/2025/01/31/inauguration-du-1er-marche-national-ctri/
- AGP, 22/07/2026, réaménagement de l'axe CAPAL–marché d'Oloumi : https://agpgabon.ga/gabon-infrastructures-routieres-les-usagers-de-laxe-capal-marche-doloumi-saluent-lamenagement-de-la-voie/
- Journal officiel, 21/08/2026, route locale n°100 entre Lalala à droite et le pont du marché d'Oloumi : https://journal-officiel.ga/747-0021-pr-mpitpthtat/
- AGP, 30/10/2026, réunion municipale relative au marché CTRI d'Oloumi : https://agpgabon.ga/gabon-municipalite-le-maire-eugene-mba-apaise-les-tensions-au-marche-ctri-doloumi/
- Gabon Media Time, 14/08/2026, arrêt d'un chantier irrégulier sur un bassin versant près du marché d'Oloumi : https://gabonmediatime.com/libreville-coup-darret-sur-un-chantier-irregulier-au-marche-doloumi/
- Procès-verbal de réunion technique n°15, 07/08/2025, implantation du flyover Sogatol et giratoire : https://fr.scribd.com/document/1005775434/15-Compte-rendu-de-re-union-chantier-Flyovers-N-15-du-07082025-JM-DT-V1-13082025
- AFD, Assainissement pluvial de Libreville, bassins versants et points noirs de la zone économique d'Oloumi : https://india.afd.fr/fr/projets/assainissement-pluvial-de-libreville
- La Lettre Verte, 06/11/2025, pluies et inondations observées à Oloumi : https://lalettreverte.info/2025/11/06/libreville-les-pluies-ravivent-le-spectre-des-inondations/

**Statut de la fiche :** 14 candidats SIG dans les 72 polygones identifiés pour le marché, Plaine Niger et Sogatol ; marché CTRI et axe CAPAL documentés ; route locale n°100 confirmée comme projet d'emprise mais achèvement non établi ; flyover Sogatol documenté au stade d'étude technique en août 2025 ; relief et drainage à relever finement ; aucune modélisation 3D commencée.


### Complément de recherche — Sogatol, corridor industriel et statut du flyover (01/12/2026)

Une source de planification nationale apporte un élément nouveau important : la **version préliminaire du Plan national de croissance et de développement 2026–2030**, au paragraphe 318 (page 60), inscrit la construction de deux flyovers à Libreville, dont un au carrefour SOGATOL. Le texte confirme que Sogatol est un ouvrage programmé dans le cadre 2026–2030, mais il s'agit d'un document préliminaire et d'une programmation pluriannuelle : il ne permet pas d'affirmer que le flyover est achevé, ni de fixer sa géométrie finale. Source : PNCD 2026–2030, version préliminaire, ministère de la Planification et de la Prospective, §318, p.60.

Le procès-verbal de suivi des travaux du 7 août 2025, émis dans le cadre du contrôle des deux flyovers, montre que le projet Sogatol avait déjà atteint une phase d'étude technique détaillée : comparaison d'options d'implantation, épure de giration analysée sous COVADIS, surlargeur demandée à l'entrée du giratoire dans les sens IAI/Sogatol et FOPI/Sogatol, repositionnement des îlots FOPI/Oloumi et Oloumi/IAI. Le document indique encore une transmission d'avis technique à l'administration comme action pendante à cette date. Il confirme donc un processus de conception et de contrôle, pas une configuration construite. Source : procès-verbal hebdomadaire n°15 du 07/08/2025, cellule de suivi des ouvrages d'art, ministère des Travaux publics.

Un document de cartographie de voiries diffusé en ligne identifie un linéaire LBV.2 « SEEG Oloumi–Carrefour SOGATOL » de 3,2 km, classé comme rue à double sens, dans un programme de voiries de Libreville. La source consultée est une copie publiée sur Scribd et ne permet pas d'établir avec certitude l'année, le statut contractuel ni l'exécution du linéaire. À utiliser comme **indice de corridor à contrôler**, jamais comme tracé géométrique ou preuve d'une chaussée actuelle de 3,2 km. Source secondaire : « Cartographe et détail sur les tronçons de voiries dans Libreville », fiche LBV.2.

La présence d'une zone industrielle est corroborée par les entreprises elles-mêmes : GCIAE situe son agence dans la Z.I. Oloumi et son magasin Sogatol « en face de Toyota, pont Sogatol ». Cette adresse d'entreprise confirme des repères commerciaux et industriels utiles pour l'habillage de scène, mais pas la position exacte du carrefour ni les façades actuelles. Source : GCIAE, page officielle « Localisation ».

**Conséquences pour le jeu :**
- Réserver une variante de scène « Sogatol existant » et une variante future « flyover en chantier / livré », mais ne pas activer la variante construite tant qu'une source récente ou une imagerie géoréférencée ne le confirme pas.
- Le modèle du giratoire au sol doit intégrer les quatre mouvements à contrôler (IAI/Sogatol, FOPI/Sogatol, FOPI/Oloumi et Oloumi/IAI), sans inventer les angles, rayons ou îlots définitifs.
- Garder le corridor SEEG Oloumi–Sogatol comme ligne de recherche. Sélectionner ses ways OSM et tester leur inclusion segment par segment dans les 72 polygones avant de le tracer dans le jeu.
- Ne pas placer un poste SEEG, un Toyota, un magasin GCIAE ou une usine sur une coordonnée approximative issue du nom seul : géocoder chaque bâtiment et contrôler son point dans les polygones.
- Les altitudes SRTM des candidats proches de Sogatol (environ 13 à 17 m) suggèrent une différence de terrain avec les candidats du marché CTRI (environ 5 à 7 m). C'est un indice de relief à vérifier avec le MNT et les courbes de niveau, pas une pente routière mesurée.

**Statut de vérification :** programmation du flyover Sogatol établie dans un document préliminaire 2026–2030 ; conception technique documentée en août 2025 ; réalisation finale et géométrie actuelle non confirmées ; corridor LBV.2 à contrôler dans OSM/QGIS ; aucun ouvrage 3D à figer à ce stade.


### 10.17 — Liaison Awendjé ↔ Oloumi industriel ↔ Sogatol : continuité routière, relief et drainage (01/12/2026)

#### A. Ce que les sources permettent d'affirmer

**1. Une liaison secondaire Awendjé–zone industrielle d'Oloumi existe dans la trame urbaine.** En octobre 2021, un litige a porté sur deux murs construits sur la rue commerciale reliant Awendjé à la zone industrielle d'Oloumi. La Cour d'appel de Libreville a ordonné leur démolition et une servitude de passage sur la parcelle concernée. Un reportage du 21 octobre 2021 indique que le mur a effectivement été démoli et que la voie a été rouverte. Il faut donc éviter de représenter ce mur comme un obstacle permanent ou de transformer l'épisode foncier en fermeture actuelle. Ces articles ne donnent toutefois ni le tracé géoréférencé de la rue, ni sa largeur, ni son état en 2026. Sources : Gabon Media Time, 14/10/2021 ; Gabonews, 21/10/2021.

**2. Le corridor Sogatol–carrefour Ondimba a fait l'objet d'une réhabilitation réceptionnée.** L'Agence Gabonaise de Presse rapporte la réception, le 29 juillet 2022, de l'axe carrefour Sogatol–carrefour Ondimba, avec d'autres voies du 4e et du 5e arrondissement. Le même article indique que les opérateurs économiques de cet axe subissaient régulièrement des inondations lors de fortes averses ; le chantier comprenait notamment du béton bitumineux annoncé à 20 cm et un relèvement du niveau des caniveaux de 70 cm. Cette information est propre à l'axe cité et à l'état des travaux réceptionnés en 2022 : elle ne permet pas d'attribuer ces dimensions à toutes les rues de Sogatol ou d'affirmer que le drainage fonctionne parfaitement aujourd'hui. Source : AGP, 29/07/2022.

**3. Le drainage doit être traité comme un réseau de terrain, pas comme un décor uniforme.** L'AFD décrit Libreville comme une succession de petites collines organisées en 21 bassins versants, où les eaux suivent notamment des talwegs à ciel ouvert. Son projet, achevé en 2013, a traité certains points noirs de la zone économique d'Oloumi. Les obstructions par constructions, végétation ou déchets peuvent provoquer des inondations récurrentes. Cette donnée justifie de relever les talwegs, fossés, caniveaux, buses et exutoires dans le périmètre, mais elle ne prouve pas que chaque point bas d'Oloumi soit inondé, ni qu'un canal bétonné traverse toute la zone. Source : AFD, « Assainissement pluvial de Libreville ».

**4. CAPAL–marché d'Oloumi constitue un axe distinct à conserver comme liaison fonctionnelle.** En juillet 2026, l'AGP décrit une amélioration significative de cet accès, auparavant boueux et difficile pour les taxis et les commerçants. Il ne faut pas fusionner cet axe avec la rue secondaire Awendjé–Oloumi ni avec la route industrielle vers Sogatol sans continuité cartographique démontrée. Source : AGP, 22/07/2026.

#### B. Repères SIG déjà présents dans l'extraction contrainte

Les points ci-dessous sont des **candidats d'intersection issus d'OSM**, pas des carrefours officiellement nommés ni des points d'implantation validés. Ils sont conservés comme ancres pour la vérification QGIS :

| Secteur de lecture | ID candidat | Latitude, longitude | Repères extraits | Altitude SRTM |
|---|---|---|---|---:|
| Zone industrielle / avenue Nelson Mandela | `LS-CF-AUTO-4334A628` | 0.3758940, 9.4682740 | Avenue Nelson Mandela, Gabon Meca-Oloumi | 9.29 m |
| Zone industrielle / avenue Nelson Mandela | `LS-CF-AUTO-C1A908DA` | 0.3759743, 9.4686179 | Gabon Meca-Oloumi, Pièces Equip'Auto | 10.04 m |
| Zone industrielle / avenue Nelson Mandela | `LS-CF-AUTO-F8A70ED4` | 0.3760895, 9.4691289 | Pièces Equip'Auto, Bricorama Meubles | 11.08 m |
| Approche Sogatol | `LS-CF-AUTO-F89ED7D8` | 0.3765337, 9.4710041 | Avenue Nelson Mandela / Rue Jean Engone, Foberd Sogatol | 17.17 m |
| Sogatol / police | `LS-CF-AUTO-54AD6750` | 0.3776776, 9.4729182 | Commissariat de police de Sogatol | 12.94 m |
| Sogatol / boulevard des Bantu | `LS-CF-AUTO-9123D9A7` | 0.3777979, 9.4723224 | Boulevard des Bantu, commissariat de police | 14.72 m |
| Approche Awendjé | `LS-CF-AUTO-0DBED28E` | 0.3837059, 9.4731713 | Boulevard des Bantu, TotalEnergies-Awendjé, lycée Vincent de Paul Nyonda | 14.82 m |
| Awendjé / rue Simon Pierre Ntoutoume | `LS-CF-AUTO-05D37FAA` | 0.3841681, 9.4742302 | Rue Simon Pierre Ntoutoume, Engen Awendje 2 | 11.75 m |
| Awendjé / boulevard des Bantu | `LS-CF-AUTO-1F89A4D8` | 0.3842283, 9.4734428 | Boulevard des Bantu, TotalEnergies-Awendjé | 12.26 m |
| Awendjé / échangeur | `LS-CF-AUTO-0FE3D8A4` | 0.3862682, 9.4750489 | Pont et échangeur Awendjé, UGB | 8.66 m |
| Rond-point Awendjé | `LS-CF-AUTO-6A4227DC` | 0.3864567, 9.4739981 | Rond-point Awendjé, abribus | 13.25 m |

**Lecture prudente du relief :** les altitudes ponctuelles extraites varient d'environ 8,7 à 17,2 m entre plusieurs candidats de la zone industrielle, Sogatol et l'approche d'Awendjé ; d'autres candidats au nord d'Awendjé dépassent 26 m. Cela indique une topographie qui ne doit pas être aplatie, mais ces chiffres SRTM ne donnent ni le profil longitudinal d'une route, ni le dénivelé exact entre deux carrefours. Les valeurs de pente calculées sur 150 m sont des gradients du MNT autour du point, pas des pentes mesurées sur chaussée.

#### C. Interprétation pour la scène du jeu

- Traiter la liaison Awendjé–zone industrielle comme un corridor réel à retrouver dans les ways OSM et l'imagerie ; l'épisode du mur de 2021 est résolu par démolition et servitude de passage, pas une raison de fermer la route.
- Traiter l'axe Sogatol–carrefour Ondimba comme une voie réhabilitée en 2022 avec un enjeu historique de drainage et d'accès aux entreprises. Ne pas généraliser les dimensions de chaussée ou de caniveaux au réseau voisin.
- Garder trois sous-réseaux lisibles jusqu'à preuve cartographique de leur jonction exacte : rue Awendjé–Oloumi, voiries industrielles (dont avenue Nelson Mandela / rue Jean Engone), et corridor Sogatol–carrefour Ondimba. L'axe CAPAL–marché d'Oloumi reste un quatrième accès distinct.
- Construire le relief à partir du MNT et des courbes de niveau, puis vérifier les ruptures de pente, fonds de vallées et talwegs sur orthophoto. Les altitudes de candidats ne doivent jamais être utilisées comme hauteurs de tablier ou de chaussée.
- Relever chaque ouvrage hydraulique : caniveaux ouverts ou couverts, buses, dalots, ponceaux, exutoires, murs de soutènement et fossés. Un point bas ne devient une zone inondable jouable que si un talweg, un exutoire ou une observation localisée le confirme.
- Prévoir des états variables après pluie (ruissellement, flaques, drain encombré ponctuellement) plutôt qu'une inondation permanente. Les événements doivent rester localisés et pilotés par le terrain.
- Contrôler la continuité de chaque way et chaque branche **dans les 72 polygones de gameplay**. La limite extérieure est une frontière de jeu, pas une limite administrative : couper toute route ou emprise qui la dépasse et ne pas prolonger automatiquement l'axe vers des secteurs extérieurs.

#### D. Contrôles SIG à effectuer avant toute modélisation

1. Dans QGIS, afficher simultanément les 72 polygones, les ways OSM, les candidats ci-dessus, les POI et le MNT ombré.
2. Sélectionner les ways portant les noms Boulevard des Bantu, Avenue Nelson Mandela, Rue Jean Engone et Rue Simon Pierre Ntoutoume ; récupérer aussi les segments sans nom qui raccordent la rue Awendjé–Oloumi.
3. Rechercher la continuité physique entre les candidats, sans relier automatiquement deux points simplement parce qu'ils sont proches. Vérifier les sens de circulation, les accès privés, les voies de service et les croisements à niveaux différents.
4. Géoréférencer séparément le carrefour Ondimba : son nom est attesté dans la presse, mais son point précis n'est pas établi par la présente extraction.
5. Comparer le corridor à l'orthophoto récente et au réseau hydrographique ; relever les caniveaux et points bas visibles, puis contrôler leur inclusion exacte dans les polygones.
6. Ne créer aucun carrefour 3D supplémentaire avant fusion des nœuds proches et validation visuelle des branches.

**Statut de la recherche :** existence de la liaison secondaire Awendjé–Oloumi corroborée et réouverture après démolition du mur documentée en 2021 ; axe Sogatol–carrefour Ondimba réhabilité et réceptionné en 2022 ; contexte de relief et de drainage établi à l'échelle de Libreville et certains points noirs d'Oloumi documentés par l'AFD ; raccordement géométrique exact, position du carrefour Ondimba, état routier 2026 et réseau hydraulique local encore à vérifier dans QGIS. Aucun tracé routier ni ouvrage 3D n'est déclaré validé par cette fiche.

#### Sources

- Gabon Media Time, 14/10/2021, décision de démolition des murs sur la voie Awendjé–Oloumi : https://gabonmediatime.com/libreville-la-justice-ordonne-la-demolition-du-mur-obstruant-la-voie-awendje-oloumi/
- Gabonews, 21/10/2021, démolition du mur et réouverture de la voie : https://m.gabonews.com/fr/actus/societe/article/oloumi-lbv-demolition-du-mur-a-palabre
- AGP, 29/07/2022, réception des axes dont Sogatol–carrefour Ondimba et informations sur les caniveaux/inondations : https://agpgabon.ga/des-arteres-rehabilitees-au-4eme-et-5eme-arrondissements-de-libreville/
- AFD, assainissement pluvial, relief en collines, 21 bassins versants et points noirs d'Oloumi : https://india.afd.fr/fr/projets/assainissement-pluvial-de-libreville
- AGP, 22/07/2026, réaménagement CAPAL–marché d'Oloumi : https://agpgabon.ga/gabon-infrastructures-routieres-les-usagers-de-laxe-capal-marche-doloumi-saluent-lamenagement-de-la-voie/


### 10.18 — Bassin versant de l'Ogombié : relief, rivière, franchissements et risque d'inondation à Oloumi (01/12/2026)

Cette fiche ajoute une source scientifique locale plus précise que les descriptions générales du relief de Libreville : Zéphirin Menié Ovono et Patrick Pottier, « Le risque inondation dans les petits bassins-versants côtiers urbains de Libreville (Gabon) : exemple d'Ogombié et d'Indongui », *Cahiers Nantais*, 2019 (mis en ligne le 29 mars 2021).

#### A. Ce que l'étude apporte au secteur de notre jeu

- Le bassin de l'Ogombié couvre environ **9,6 km²** et son réseau principal s'étend sur environ **7 km**, avec une orientation générale NNE–SSO.
- La rivière prend sa source au pied de la colline Nkologoum, annoncée à plus de 70 m d'altitude par rapport au niveau de référence de la rive droite de l'estuaire.
- L'étude décrit une succession de collines peu élevées, de pentes parfois fortes, et de vallées marécageuses. Elle donne, à l'échelle des petits bassins côtiers, des gradients de pente de l'ordre de 2 à 10 % ; ce ne sont pas des pentes de route à recopier dans le jeu.
- Le réseau viaire a fragmenté le bassin en **six sous-bassins**, reliés par des ponts en béton ou des buses métalliques ; l'étude dénombre **26 franchissements aménagés** dans le bassin entier.
- L'urbanisation s'est développée depuis le secteur littoral du CAPAL vers l'amont, notamment avec la zone industrielle d'Oloumi. L'article indique qu'un tronçon d'environ **3 km** du réseau hydrographique a été aménagé dans la zone industrielle ; le reste du cours d'eau a subi des modifications et des occupations du lit naturel.
- Les auteurs signalent que les collecteurs et buses de petits diamètres (0,50 m et 0,85 m dans les exemples étudiés) peuvent être insuffisants ou obstrués. Ce constat est historique et propre au réseau étudié : ne pas placer systématiquement des buses de ces diamètres sous toutes les routes du jeu.

Source scientifique : https://cahiers-nantais.fr/index.php?id=1166&lang=fr (notamment sections « Les facteurs naturels… » et « Les inondations dans le bassin versant Ogombié », figures 2 et 4).

#### B. Impacts visibles sur la zone industrielle

Un reportage de *L'Union* daté du 9 juillet 2024 rapporte qu'après une forte pluie, plusieurs artères étaient sous l'eau, notamment dans la zone industrielle d'Oloumi, du côté de Tractafric. C'est une observation localisée et datée ; elle justifie une zone de ruissellement / accumulation potentielle à examiner autour du secteur Tractafric, mais pas une inondation permanente de toute la zone industrielle.

En parallèle, l'AGP confirme que l'axe Carrefour Sogatol–Carrefour Ondimba a été réceptionné après réhabilitation le 29 juillet 2022. Les opérateurs économiques de cet axe étaient régulièrement affectés par les inondations lors des fortes averses ; les travaux rapportés comprenaient notamment le relèvement des caniveaux à 70 cm. Cette dimension appartient à cet aménagement et ne doit pas être étendue à tous les caniveaux d'Oloumi.

Sources :
- L'Union, 09/07/2024 : https://union.sonapresse.com/fr/apres-la-pluie-dhier-libreville-de-nombreuses-arteres-de-la-capitale-inondees
- AGP, 29/07/2022 : https://agpgabon.ga/des-arteres-rehabilitees-au-4eme-et-5eme-arrondissements-de-libreville/

#### C. Conséquences pour le relief et le gameplay

1. **Ne pas construire une pente uniforme Awendjé–Oloumi–Sogatol.** Le terrain doit être une succession de crêtes, pentes, petits talwegs et secteurs bas. L'étude du bassin confirme cette morphologie à l'échelle locale, mais le tracé précis des ruptures de pente doit venir du MNT, des courbes de niveau et de l'orthophoto.
2. **Distinguer terrain naturel et ouvrages.** Les valeurs SRTM restent des altitudes de terrain à résolution d'environ 30 m ; elles ne donnent ni le niveau de la chaussée, ni celui des ponts, ni la hauteur des caniveaux. Les ponts, buses, dalots et remblais routiers doivent être modélisés à partir de géométries et d'indices spécifiques.
3. **Tracer l'eau vers l'aval, sans inventer un canal continu.** Dans la zone industrielle, rechercher le tronçon aménagé et ses raccordements réels. Les autres sections doivent suivre le cours d'eau et les talwegs observables, avec végétation hydrophile / marécage uniquement là où les données de terrain ou d'imagerie le confirment.
4. **Représenter des franchissements différenciés.** L'étude dénombre 26 ouvrages pour l'ensemble du bassin, mais tous ne sont pas nécessairement dans les 72 polygones jouables. Ne créer un pont ou une buse dans notre scène qu'après repérage de son emplacement à l'intérieur du périmètre et contrôle de la route qui le traverse.
5. **Faire varier les effets de pluie.** Aux endroits confirmés comme bas ou mal drainés : ruissellement sur chaussée, flaques, eau temporairement retenue, caniveau débordant lors d'un événement exceptionnel. Le point Tractafric documenté en 2024 est un candidat à vérifier, pas une zone d'eau permanente.
6. **Garder CAPAL et les secteurs littoraux comme aval hydrologique de contexte.** Le bassin entier se prolonge vers l'estuaire et le CAPAL ; notre périmètre de jeu peut n'en couvrir qu'une partie. Les segments situés hors des 72 polygones ne doivent pas être ajoutés à la carte jouable sous prétexte qu'ils appartiennent au même bassin versant.

#### D. Travail SIG ciblé à effectuer

- Charger la figure 4 de l'article comme document de référence visuelle, puis rechercher dans OSM les cours d'eau, fossés, canaux, drains et franchissements correspondant à l'axe Ogombié.
- Superposer le réseau hydrographique à environment.geojson, aux 72 polygones et au MNT ombré ; identifier uniquement les tronçons qui traversent les secteurs jouables Awendjé, Oloumi et Zone Industrielle d'Oloumi.
- Vérifier l'extrémité du tronçon aménagé de la zone industrielle et ses raccordements : l'article donne une longueur approximative, pas une ligne SIG prête à importer.
- Contrôler chaque franchissement routier visible : pont béton, buse, dalot ou simple passage hydraulique. Le comptage de l'étude (26) sert de contexte, pas de quantité à reproduire dans le périmètre.
- Rechercher la position exacte du secteur Tractafric évoqué par L'Union et croiser avec les points bas du MNT ; ne pas attribuer l'inondation au candidat d'intersection le plus proche sans vérification.
- Couper tout cours d'eau, voie ou ouvrage à la limite des 72 polygones. Conserver une continuité hydrologique hors périmètre uniquement dans les données d'analyse, pas dans le monde jouable.

**Statut :** le bassin de l'Ogombié, son orientation générale, ses sous-bassins, ses franchissements et l'aménagement partiel dans la zone industrielle sont documentés scientifiquement. L'inondation près de Tractafric est attestée en juillet 2024 et le risque de débordement sur l'axe Sogatol–Ondimba est documenté par l'AGP en 2022. Les tracés précis du cours d'eau, la position de chacun des franchissements, le contour de la zone inondée et leur inclusion dans le périmètre de gameplay restent à contrôler dans QGIS. Aucune géométrie 3D n'est déclarée validée par cette fiche.

## 10.19 — Lecture hydrographique d’Ogombié et premiers croisements OSM dans le périmètre jouable

### 10.19.1 — Ce que permet réellement la figure 4

La figure 4 de l’étude de Menié Ovono et Pottier (2019, p. 43) est une carte de disposition et de drainage du bassin d’Ogombié, réalisée à partir de prises de vues IGN (2001) et d’orthophotos INC (2015). Elle situe l’amont vers Belle-Peinture, Akébé-Kinguélé, Bellevue et Terre-Nouvelle ; le réseau descend ensuite vers Avendjé, le lotissement Damas Aléka et la zone industrielle d’Oloumi, puis vers Ogoombié, Oloumi, Dakar, CAPAL et l’estuaire du Komo. La carte distingue le réseau hydrographique, les routes, les zones basses inondées et les ouvrages de franchissement (ponts ou buses).

**Limite importante :** cette figure historique est une carte illustrée, pas une couche SIG géoréférencée fournie avec des coordonnées numériques. Elle donne un ordre spatial et des secteurs à contrôler, mais elle ne permet pas de poser directement les lignes bleues sur le MNT du jeu ni d’en déduire les coordonnées exactes des 26 ouvrages.

L’étude décrit un bassin de 9,6 km², un axe hydrographique principal d’environ 7 km orienté NNE–SSO, prenant sa source au pied de la colline Nkologoum (>70 m au-dessus du niveau de référence de l’estuaire). Le réseau viaire segmente le bassin en six sous-bassins reliés par 26 ouvrages aménagés. Ces nombres concernent **tout le bassin scientifique**, pas uniquement nos secteurs jouables. Le tronçon aménagé d’environ 3 km est localisé dans la zone industrielle d’Oloumi ; le reste du cours d’eau est décrit comme fortement modifié par l’occupation humaine.

### 10.19.2 — Croisement avec les couches OSM déjà présentes dans le dépôt

Contrôle effectué sur `data/osm/extended/environment.geojson`, `data/osm/extended/bridges.geojson` et les polygones de secteurs de `data/osm/neighbourhoods.geojson`. Le filtrage spatial a retenu les entités qui touchent les polygones jouables ciblés, et non les objets simplement contenus dans le rectangle général de Libreville.

Trois tronçons OSM classés `waterway=river` ressortent dans les secteurs jouables Oloumi / Zone industrielle d’Oloumi / Awendjé :

| Objet OSM | Géométrie / lecture | Secteurs touchés |
|---|---|---|
| `way/92351841` | petit segment de rivière, tagué `layer=-1` | Zone industrielle d’Oloumi |
| `way/92351844` | ligne de rivière de 50 sommets, sans nom OSM | Oloumi et Zone industrielle d’Oloumi |
| `way/92351846` | ligne de rivière de 95 sommets, sans nom OSM | Zone industrielle d’Oloumi et Awendjé |

Ces identifiants sont des objets OSM, pas des noms de rivière confirmés. Il ne faut donc pas leur attribuer automatiquement le nom « Ogombié » sans comparaison géographique avec la figure 4 et les orthophotos.

Deux objets routiers tagués comme ponts sont particulièrement proches de ces lignes hydrographiques :

- `way/92348308`, route primaire avec `bridge=yes`, dans le secteur Oloumi, centre approximatif 9.461679° E, 0.370693° N ; distance planimétrique minimale mesurée aux sommets de `way/92351844` : environ 8,6 m.
- `way/251361045`, Avenue Célestin Evoung, route tertiaire avec `bridge=yes`, dans la Zone industrielle d’Oloumi, centre approximatif 9.463565° E, 0.380338° N ; distance planimétrique minimale mesurée aux sommets des lignes hydrographiques voisines : environ 9 m.

Ces proximités sont des **candidats de franchissement**, pas une preuve de raccordement hydraulique exact : la distance a été calculée entre sommets de lignes OSM, sans relevé topographique, sans inspection d’orthophoto récente et sans vérification terrain. Il faut vérifier le croisement réel, le sens d’écoulement, le niveau de la chaussée et la nature de l’ouvrage dans QGIS avant de créer un pont ou une buse 3D.

Un autre pont OSM, `way/171214591` (`bridge=viaduct`, route secondaire), est présent dans le polygone d’Awendjé mais se trouve à environ 149 m du cours d’eau OSM le plus proche retenu ici. Il ne doit pas être assimilé à un franchissement de la rivière sur la seule base de sa présence dans le quartier.

### 10.19.3 — Conséquences de modélisation

1. Conserver la succession amont–aval décrite par la figure 4 comme guide de lecture, puis géoréférencer la carte historique dans QGIS à partir de repères stables visibles sur les orthophotos ; ne pas recopier ses traits à main levée dans le monde 3D.
2. Contrôler en priorité les deux candidats `way/92348308` et `way/251361045` : comparer les axes de route et de rivière, rechercher les culées, buses, remblais et dépressions latérales visibles sur les images.
3. Ne pas créer 26 ponts dans le jeu : les 26 ouvrages sont comptés à l’échelle du bassin entier, dont une partie est hors de nos secteurs jouables.
4. Dans la zone industrielle d’Oloumi, distinguer le tronçon aménagé du cours d’eau des sections naturelles ou déviées. Un collecteur maçonné ne doit pas être transformé en rivière naturelle.
5. Représenter les zones basses et les débordements comme des espaces hydrologiques conditionnels. L’étude distingue crue de plaine alluviale, remplissage de bassins de rétention et débordement de collecteurs ; ces phénomènes ne doivent pas être fusionnés en une nappe d’eau permanente.
6. Les buses de 0,50 m et 0,85 m citées dans l’étude sont des exemples de petits ouvrages jugés insuffisants dans le contexte décrit par les auteurs ; ce ne sont pas des dimensions à appliquer par défaut à chaque franchissement du jeu.
7. Toute géométrie de rivière, route, pont, rampe et tablier reste séparée en altitude : le MNT SRTM décrit le terrain naturel à résolution grossière et ne doit pas abaisser un tablier ni lisser une buse.

### 10.19.4 — État de validation

- **Documenté par l’étude :** bassin, direction générale, secteurs successifs, six sous-bassins, 26 franchissements à l’échelle du bassin, tronçon aménagé d’environ 3 km à Oloumi.
- **Présent dans les données du dépôt :** trois lignes OSM de rivière dans les polygones jouables ciblés ; deux objets routiers tagués ponts proches de ces lignes.
- **À confirmer dans QGIS :** correspondance des lignes OSM avec la rivière Ogombié de la figure 4, croisement précis des deux ponts candidats, géométrie des talwegs, ouvrages secondaires et limites exactes des zones inondables.
- **Non validé :** toute géométrie 3D, hauteur de tablier, dimension de buse, profil de rampe, niveau d’eau ou état actuel de drainage.

**Sources :** Menié Ovono & Pottier, *Les Cahiers Nantais*, 2019, figure 4 et texte pp. 43–44 ; données OSM du dépôt extraites le 26 novembre 2026 (`data/osm/extended/environment.geojson`, `data/osm/extended/bridges.geojson`) ; polygones de gameplay (`data/osm/neighbourhoods.geojson`). Licence des données OSM : ODbL-1.0.

## 10.20 — Amont de l’Ogombié : Belle-Peinture, Akébé-Kinguélé et Terre-Nouvelle

### 10.20.1 — Vérification de l’illustration publiée : incohérence de légende à conserver

L’ouverture des fichiers illustratifs de l’article révèle une incohérence éditoriale utile à signaler : le lien présenté sous la légende « Figure 4 — Le bassin versant d’Ogombié, disposition et drainage » renvoie à une photographie d’un bâtiment, tandis que l’illustration suivante, annoncée comme « Figure 5 — Évolution de l’urbanisation du bas-fond de Belle Peinture entre 2001 et 2015 », montre visuellement une carte générale du bassin versant. Cette carte porte une limite de bassin en pointillés, les cours d’eau aménagés / non aménagés, les routes, les zones basses inondées et les symboles de ponts ou buses.

Pour éviter une attribution erronée, l’atlas désigne désormais cette ressource comme **« carte hydrographique publiée du bassin d’Ogombié (illustration img-8, légende HTML Figure 5) »**, et non comme une Figure 4 vérifiée. Le contenu cartographique est pertinent, mais la numérotation/légende du site ne concorde pas avec le visuel. L’image donne une lecture spatiale du bassin ; elle ne constitue pas une couche SIG géoréférencée.

La carte situe l’amont autour de Belle-Peinture, Akébé-Kinguélé, Bellevue et Terre-Nouvelle ; elle montre ensuite Beau-Séjour et Awendjé, puis le lotissement Damas Aleka et la zone industrielle d’Oloumi. À l’aval, elle distingue le secteur Oloumi/Dakar et le centre de pêche artisanale CAPAL. La voie express Owendo–aéroport coupe le bassin à plusieurs endroits. Les traits doubles de la légende indiquent les franchissements par buses ou ponts ; les zones hachurées représentent les secteurs bas inondés.

### 10.20.2 — Repères OSM des secteurs amont présents dans les 72 secteurs de gameplay

Les centres de localités présents dans `data/osm/extended/localities.geojson` donnent les repères suivants (WGS84, longitude puis latitude). Ils servent à positionner les secteurs et à préparer le géoréférencement, pas à localiser précisément les lits de rivières :

| Repère OSM | Longitude | Latitude |
|---|---:|---:|
| Akébé-Kinguélé | 9.4716442 | 0.4009795 |
| Belle-Vue | 9.4689708 | 0.3949709 |
| Terre-Nouvelle | 9.4797845 | 0.4023944 |
| Beau-Séjour | 9.4857609 | 0.3950363 |
| Awendjé | 9.4734663 | 0.3896753 |
| Zone industrielle d’Oloumi | 9.4676580 | 0.3797732 |
| Oloumi | 9.4574422 | 0.3709094 |

**Belle-Peinture n’apparaît pas comme une localité distincte dans cette liste de points OSM.** Il ne faut pas assimiler automatiquement Belle-Peinture à Belle-Vue, ni créer un point central fictif. Le bas-fond de Belle-Peinture doit être positionné par géoréférencement de la carte publiée et par repères visibles sur les orthophotos, en vérifiant que la zone tombe dans les polygones de gameplay retenus.

### 10.20.3 — Lacune de la couche hydrographique OSM amont

Un contrôle spatial des 175 objets `waterway` de `data/osm/extended/environment.geojson` contre les polygones de gameplay ciblés (Akébé-Kinguélé, Belle-Vue, Terre-Nouvelle, Beau-Séjour, Awendjé, Oloumi et Zone industrielle d’Oloumi) ne fait ressortir que trois lignes de rivière, toutes situées dans la partie aval / industrielle :

- `way/92351841` : segment de rivière de deux sommets, `layer=-1`, dans la Zone industrielle d’Oloumi.
- `way/92351844` : ligne de rivière de 50 sommets, non nommée, dans Oloumi et la Zone industrielle.
- `way/92351846` : ligne de rivière de 95 sommets, non nommée, entre la Zone industrielle et Awendjé.

**Aucune ligne OSM `waterway` n’a été retenue dans les polygones amont Akébé-Kinguélé, Belle-Vue, Terre-Nouvelle et Beau-Séjour par ce contrôle.** Ce résultat décrit la couverture de l’extrait OSM du dépôt, pas l’absence réelle de cours d’eau. La carte scientifique publiée et l’étude décrivent bien un réseau amont ; il existe donc une lacune cartographique à combler avant toute modélisation.

Il ne faut surtout pas prolonger artificiellement `way/92351846` vers le nord pour inventer la continuité de l’Ogombié. La connexion amont–aval doit être reconstruite à partir de la carte hydrographique géoréférencée, des orthophotos, du MNT et de vérifications de terrain ou de sources cartographiques complémentaires.

### 10.20.4 — Lecture de relief et règles de reconstruction

La carte publiée porte plusieurs cotes ponctuelles (notamment 51, 69, 68, 47, 48, 32, 32, 9, 46, 3 et 1 m) et représente un réseau de petits talwegs descendant des secteurs amont vers l’aval. Ces chiffres sont des cotes reportées sur cette illustration ; ils ne sont pas des altitudes de chaussée et ne doivent pas être utilisés comme sommets de route ou niveaux d’eau sans recalage.

L’étude décrit plus largement une succession de collines peu élevées à pentes localement fortes, séparées par des vallées marécageuses. Les gradients de 2 à 10 % cités par les auteurs sont des gradients de versant / bassin, et non des pentes à appliquer aux rues. Le MNT SRTM à 30 m reste une référence du terrain naturel à grande échelle ; il ne peut pas restituer seul les talwegs étroits, les remblais de la voie express, les buses ni les petits ouvrages.

Conséquences pour le jeu :
1. Conserver les bosses et interfluves d’Akébé-Kinguélé, Belle-Vue et Terre-Nouvelle ; ne pas lisser le terrain amont en une pente uniforme.
2. Préserver des fonds de vallée plus bas et potentiellement humides entre les reliefs, sans transformer tout le bas-fond en plan d’eau.
3. Traiter la voie express comme un remblai routier distinct du terrain naturel, avec des passages hydrauliques uniquement aux emplacements vérifiés.
4. Distinguer les petits cours d’eau naturels, les tronçons aménagés, les collecteurs et les zones de rétention temporaire.
5. Rechercher les franchissements représentés sur la carte un par un ; le nombre de 26 ouvrages concerne l’ensemble du bassin scientifique et ne doit pas être reporté intégralement dans le périmètre jouable.
6. Pour l’amont de Belle-Peinture, documenter le bassin de rétention décrit par les auteurs et la buse traversant la voie express ; ne pas en déduire un niveau d’eau permanent.
7. Ne pas utiliser les cotes de l’illustration comme hauteur exacte de terrain sans géoréférencement et comparaison avec le MNT.

### 10.20.5 — Actions SIG à réaliser avant toute géométrie 3D

- Géoréférencer l’illustration img-8 à partir de repères stables identifiables sur les orthophotos et dans les secteurs de gameplay ; noter l’erreur résiduelle et rejeter tout calage trop déformé.
- Superposer les polygones des 72 secteurs et masquer toutes les parties du bassin situées hors de l’emprise jouable.
- Extraire les courbes de niveau et les lignes de plus grande accumulation du MNT comme **candidats de talwegs seulement** ; les confronter à la carte historique et aux images.
- Rechercher des sources cartographiques complémentaires pour les sections amont non couvertes par OSM.
- Créer un inventaire distinct des franchissements visibles sur la carte, avec statut « candidat », « vérifié sur orthophoto » ou « vérifié terrain ».
- Conserver les couches sources intactes et produire une couche de travail séparée pour toute correction manuelle.

### 10.20.6 — Niveau de confiance

- **Documenté par l’article :** organisation générale amont–aval, bas-fond de Belle-Peinture, voie express, zones inondées, cours d’eau aménagé / non aménagé et franchissements.
- **Lu sur l’illustration publiée :** disposition schématique des secteurs et des talwegs ; repères de relief ponctuels.
- **Vérifié dans les fichiers du dépôt :** centres OSM des sept localités listées ; trois lignes de rivière OSM uniquement dans la partie aval/industrielle des polygones ciblés.
- **À géoréférencer :** position exacte du bas-fond Belle-Peinture, des talwegs amont et des ouvrages dessinés.
- **Non validé :** altitude précise des rues, dimensions et niveaux des buses, état actuel des ouvrages et géométrie 3D des vallées.

**Sources :** Menié Ovono & Pottier, *Cahiers Nantais*, 2019, sections « Les facteurs naturels » et « Les inondations dans le bassin versant Ogombié », illustrations img-7 et img-8 ; OSM du dépôt, `data/osm/extended/localities.geojson`, `data/osm/extended/environment.geojson`, `data/osm/neighbourhoods.geojson`. Données OSM © OpenStreetMap contributors, ODbL-1.0.

## 10.21 — Mise à jour des ouvrages hydrauliques : Terre-Nouvelle et Oloumi (2023–2025)

### 10.21.1 — Sources cartographiques historiques et possibilités de calage

La carte du bassin d’Ogombié publiée par Menié Ovono et collaborateurs porte une mention de sources explicite : prises de vues IGN de 2001 et orthophotos INC de 2015. Elle comporte une flèche nord, une échelle graphique de 0 à 1 000 m, une limite de bassin, des cours d’eau aménagés / non aménagés, des zones basses inondées et des symboles de buses ou ponts. Ces éléments rendent possible une tentative de géoréférencement contrôlée dans QGIS.

Le calage ne doit toutefois pas être considéré comme déjà réalisé. La carte est un document de synthèse dessiné, non une orthophoto ni un fichier SIG ; les limites et lignes d’eau peuvent avoir été généralisées. Les repères de localités seuls ne suffisent pas à garantir un calage métrique. Le travail SIG devra :
- récupérer l’image dans sa résolution d’origine et conserver sa source ;
- choisir au moins quatre points de contrôle non alignés, identifiables sans ambiguïté sur la carte et sur une image géographique récente ;
- privilégier les carrefours routiers durables et les franchissements visibles, plutôt que les centres approximatifs des quartiers ;
- comparer une transformation affine et, seulement si justifié, une transformation polynomiale légère ; surveiller les résidus et éviter de déformer la carte pour forcer un ajustement ;
- mesurer l’erreur résiduelle en mètres, documenter les points rejetés et conserver l’image source inchangée ;
- découper ensuite les couches dérivées à l’intersection des 72 polygones de gameplay.

L’échelle graphique peut servir de contrôle indépendant de la taille et de l’orientation, mais ne remplace pas les points de contrôle. Les cotes inscrites sur la carte restent des points cotés historiques, pas des altitudes de chaussée ni des niveaux d’eau.

### 10.21.2 — Terre-Nouvelle : état des travaux et chronologie

Les sources publiques décrivent plusieurs étapes qu’il faut distinguer dans le décor du jeu :

- **26 janvier 2024 — réception provisoire d’une phase initiale :** Gabonreview rapporte 1 395 m de canaux bétonnés répartis sur six branches, 963 m de voies pavées, 950 m de glissières, 1 456 m de garde-corps, quatre ouvrages hydrauliques et douze passerelles piétonnes. Les travaux avaient commencé en février 2019 ; le reportage cite notamment Bisségué, Terre-Nouvelle, PK8 et Derrière le Marché Banane.
- **14 novembre 2025 — livraison annoncée des ouvrages du bassin :** Gabon Media Time rapporte une livraison officielle au gouvernement et décrit 3 335 m de canaux en béton armé, 515 m de sections élargies, 13 passerelles piétonnes reconstruites, plus de 2 100 m de voiries modernisées et 19 ouvrages annexes. L’article cite Terre-Nouvelle, PK7, PK8 et Plein-Ciel.

Les chiffres des deux publications ne sont pas identiques. Ils peuvent correspondre à des phases, périmètres ou catégories de travaux différents ; les sources consultées ne permettent pas de les réconcilier précisément. Il ne faut donc ni additionner les métrés, ni traiter les chiffres de 2024 et 2025 comme deux inventaires indépendants d’ouvrages. Pour le jeu, la publication de 2025 constitue un indice plus récent de livraison, mais pas une preuve géométrique de chaque branche ou ouvrage.

**Conséquence pour le périmètre :** Terre-Nouvelle figure dans les secteurs de gameplay, mais les quartiers cités dans les articles et l’ensemble du chantier peuvent dépasser les 72 polygones. Seuls les tronçons, passerelles et ouvrages dont l’emprise réelle intersecte les polygones jouables pourront être intégrés. Les noms PK7, PK8, Bisségué et Plein-Ciel ne donnent pas à eux seuls l’autorisation d’étendre la carte hors de son périmètre validé.

### 10.21.3 — Oloumi : entretien documenté, pas preuve de reconstruction

Un reportage de GabonActu daté du 21 décembre 2023 documente une opération de curage du bassin versant autour de la zone industrielle d’Oloumi, près du lycée d’Oloumi, menée avec l’appui de la JICA, de l’AASJG et de la mairie. L’article précise qu’une opération similaire avait déjà eu lieu en 2022 et mentionne des grillages de protection de canalisation partiellement détruits.

Cette information confirme que le canal et ses abords font l’objet d’opérations d’entretien et que l’état visible peut évoluer sans reconstruction complète. Elle ne permet pas de déduire la largeur du canal, sa section, sa profondeur, son tracé exact ni l’état actuel des protections. Dans le jeu, les grillages, dépôts et niveaux d’encombrement doivent donc rester des éléments d’ambiance datés et vérifiables, pas des constantes appliquées à tout le réseau.

### 10.21.4 — Règles de modélisation et de datation

1. Séparer le terrain naturel, les talwegs, les canaux bétonnés, les collecteurs enterrés, les passerelles, les buses et les voiries remblayées.
2. Ne pas remplacer les rivières naturelles par les canaux modernes : un canal d’assainissement est une infrastructure distincte, même s’il reprend un ancien axe d’écoulement.
3. Conserver une chronologie des ouvrages : état historique de la carte IGN/INC, réception provisoire 2024, livraison annoncée 2025, et opérations d’entretien documentées à Oloumi en 2022–2023.
4. Ne pas créer automatiquement 3 335 m de canal, 13 passerelles ou 19 ouvrages dans la scène. Ce sont des quantités publiées à l’échelle du projet, pas un relevé géoréférencé des seules portions jouables.
5. Pour chaque élément retenu, enregistrer la source, la date, l’identifiant géographique si disponible, le polygone de gameplay intersecté et un statut : « documenté », « position à vérifier », « confirmé sur orthophoto » ou « confirmé terrain ».
6. Ne pas déduire la hauteur des garde-corps, la largeur des canaux ou la cote des tabliers à partir des longueurs annoncées dans la presse.
7. Les effets de pluie et d’inondation doivent dépendre de la topographie locale, de la capacité des ouvrages, de leur entretien et de leur obstruction simulée ; ne pas laisser l’eau permanente dans chaque bas-fond.

### 10.21.5 — Prochain contrôle SIG

- Obtenir, si accessibles, les plans d’exécution / plans de récolement du bassin Terre-Nouvelle et les plans détaillés du réseau primaire et secondaire.
- Comparer les photos aériennes publiées en 2024–2025 avec les 72 polygones et les axes routiers OSM ; les photos de presse ne suffisent pas à reconstituer seules un tracé continu.
- Extraire dans une couche temporaire les segments de canal et les passerelles clairement visibles, puis couper les géométries à la limite exacte des polygones jouables.
- Reprendre le même contrôle pour le canal d’Oloumi, en séparant le tracé OSM existant des portions visibles dans les reportages.
- Ne générer aucune géométrie 3D avant validation de la position et du raccordement aux routes.

### 10.21.6 — Niveau de confiance

- **Documenté par carte publiée :** provenance IGN 2001 / orthophotos INC 2015, échelle graphique, organisation schématique du bassin d’Ogombié et symboles hydrauliques.
- **Documenté par la presse en 2024 :** réception provisoire d’une phase d’aménagement de Terre-Nouvelle et quantités déclarées pour cette phase.
- **Documenté par la presse en 2025 :** livraison annoncée du bassin Terre-Nouvelle et quantités déclarées pour le projet décrit.
- **Documenté à Oloumi en 2023 :** opération de curage du bassin et historique d’entretien.
- **À vérifier dans QGIS :** emprise réelle des ouvrages par rapport aux 72 polygones, tracé exact des canaux, passerelles et ouvrages annexes.
- **Non validé :** géométrie d’exécution, dimensions détaillées, altitudes des tabliers, profils hydrauliques et état actuel de chaque ouvrage.

**Sources :**
- Menié Ovono et collaborateurs, carte du bassin d’Ogombié, *Cahiers Nantais*, 2019, illustration img-8 ; la légende HTML du site est incohérente avec l’image, comme indiqué en 10.20.1 : https://cahiers-nantais.fr/docannexe/image/1166/img-8.jpg
- Gabonreview, « Libreville : réception provisoire des travaux d’aménagement du bassin versant de Terre Nouvelle », 26 janvier 2024 : https://www.gabonreview.com/libreville-reception-provisoire-des-travaux-damenagement-du-bassin-versant-de-terre-nouvelle/
- Gabon Media Time, « Bassin versant Terre nouvelle : l’Ucet et ses partenaires réalisent une prouesse au bénéfice des populations », 16 novembre 2025 : https://gabonmediatime.com/bassin-versant-terre-nouvelle-lucet-et-ses-partenaires-realisent-une-prouesse-au-benefice-des-populations/
- GabonActu, « Bassin versant d’Oloumi : la JICA et la Mairie de Libreville à pied d’œuvre pour endiguer les inondations », 21 décembre 2023 : https://gabonactu.com/blog/2023/12/21/bassin-versant-doloumi-la-jica-et-la-mairie-de-libreville-a-pied-doeuvre-pour-endiguer-les-inondations/
- Facilité Africaine de l’Eau / Ministère des Travaux publics, *Actualisation des études en vue de l’aménagement des bassins versants du Gué-Gué, de Lowé-IAI et de Terre Nouvelle à Libreville*, rapport d’évaluation, mai 2009, annexes cartographiques. Ce document est une référence de planification historique, pas un plan de récolement des ouvrages construits.
