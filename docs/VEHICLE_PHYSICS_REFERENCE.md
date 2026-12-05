# Référentiel de physique des véhicules — LIBREVILLE STORIES

## Objectif

Construire une physique de conduite commune mais paramétrée par classe de véhicule. Le comportement ne doit pas dépendre du seul modèle GLB : un taxi, une citadine, un SUV, un 4×4, un pick-up, un minibus, un bus et un camion doivent avoir des réponses physiques différentes.

Les valeurs de `data/vehicles/vehicle_profiles.json` sont des bases de réglage de jeu en unités SI, pas des fiches d'homologation constructeur. Elles devront être calibrées avec des essais reproductibles dans Godot.

## Audit du système actuel

- Le contrôleur principal hérite de `VehicleBody3D` et utilise des `VehicleWheel3D`.
- Les profils règlent masse, centre de masse, amortissement, rayon des roues, débattement, raideur, friction, influence du roulis et essieu moteur.
- Le contrôleur crée les roues physiques depuis les positions des roues détectées dans le GLB.
- La collision du châssis est actuellement une boîte calculée à partir de la géométrie du modèle.
- Le trafic est animé séparément et n'utilise pas la même simulation physique que le véhicule conduit.
- Les champs `max_step_height_m`, `ground_clearance_m`, `anti_roll_bar_stiffness`, `bump_stop_stiffness`, `drivetrain` et `differential` sont des métadonnées de profil pour la prochaine étape de simulation personnalisée. Ils ne sont pas encore consommés par le contrôleur natif.
- La documentation officielle Godot 4.3 précise que `VehicleBody3D` / `VehicleWheel3D` ont des limites connues et ne sont pas conçus pour une physique réaliste avancée. En Godot 4.3, `VehicleWheel3D` expose `is_in_contact()` mais pas `get_contact_point()` ; ne pas utiliser l'API de versions ultérieures.
- `wheel_roll_influence` est désormais réglé par catégorie avec des valeurs modérées. Dans Godot, une valeur proche de 1 réduit le roulis de caisse, tandis qu'une valeur proche de 0 rend le véhicule plus sujet au retournement. Le compromis doit être validé en jeu.

## Référentiels open source étudiés

### Godot Easy Vehicle Physics
- Dépôt : https://github.com/DAShoe1/Godot-Easy-Vehicle-Physics
- Licence annoncée : MIT.
- Intérêt : suspension par raycasts, véhicule rigide, système conçu pour Godot 4.2+.
- À étudier : organisation des roues, réglages par roue, intégration au contrôleur et compatibilité Godot 4.3.

### Godot Advanced Vehicle
- Dépôt : https://github.com/Dechode/Godot-Advanced-Vehicle
- Intérêt : traction avant/arrière/intégrale, pneus Pacejka ou brush, différentiels, usure, embrayage et boîte automatique/manuelle.
- À étudier : architecture du groupe motopropulseur et différenciation des transmissions.
- Condition : vérifier le contenu exact de la licence et les dépendances avant toute reprise de code.

### Vehicle Physics (Godot)
- Dépôt : https://github.com/dicnunz/vehicle-physics
- Licence annoncée : MIT.
- Intérêt : suspension, forces de pneus, déformation de carrosserie, rétroviseurs et scénarios de test reproductibles (freinage, braquage, tonneau, rampe).
- À étudier : banc de test et instrumentation des chocs.

### Godot drift mechanics
- Dépôt : https://github.com/MaximePierron/godot_drift_mechanics
- Intérêt : simulation RigidBody3D, suspension indépendante par roue, angle de dérive et traction.
- À étudier : comportement du pneu à la limite d'adhérence et transition vers le survirage.

### Nocturne Driving Sim
- Dépôt : https://github.com/Shahriyarrrrr/nocturne-driving-sim
- Intérêt : simulation indépendante à fréquence fixe, suspension, transfert de charge, adhérence combinée, embrayage et boîte.
- Limite : projet Godot 4 / C# et .NET ; ce n'est pas un composant directement interchangeable avec notre projet GDScript/Godot 4.3.
- À étudier : architecture et protocole de validation numérique, sans importer sa pile technique.

## Matrice des classes à prendre en charge

| Classe | Comportement attendu | Priorité de réglage |
|---|---|---|
| Citadine / compacte | légère, rayon de braquage court, garde au sol basse, peu adaptée aux trottoirs hauts | stabilité, rayon de roue, suspension courte |
| Berline / taxi | comportement routier neutre, freinage progressif, propulsion ou traction selon le modèle | confort, freinage, adhérence mouillée |
| Berline sportive | centre de gravité bas, direction vive, pneus route, transfert de charge net | adhérence combinée, différentiel, freinage |
| Limousine | empattement long, inertie importante, direction plus lente | confort, rayon de braquage, stabilité |
| SUV urbain | plus haut et plus lourd qu'une berline, franchissement modéré seulement | roulis, amortissement, pneus mixtes |
| 4×4 tout-terrain | transmission intégrale, débattement long, garde au sol haute, gamme courte et différentiel verrouillable | franchissement, débattement, motricité |
| Pick-up | charge utile variable, arrière plus sensible à la charge, 4×4 selon version | masse chargée/à vide, suspension arrière |
| Minibus / taxi-bus | masse et centre de gravité plus élevés, freinage plus long, roulis contrôlé | charge passagers, stabilité, freinage |
| Bus urbain | très lourd, accélération modérée, inertie et rayon de braquage importants | suspension multi-essieux, freinage, stabilité |
| Camion porteur / benne | masse et charge variables, essieux arrière multiples | répartition de charge, frein moteur, freinage |
| Tracteur + semi-remorque | articulation du tracteur et de la remorque, inertie et angle de lacet propres | articulation, stabilité, freinage par essieu |
| Véhicule d'urgence | base SUV/berline adaptée à sa carrosserie, équipement et charge | stabilité, freinage, motricité |

## Plan d'implémentation

1. **Profils par classe** : masse, amortissement, influence du roulis, garde au sol cible, débattement, transmission, différentiel et seuils de franchissement.
2. **Châssis et roues** : remplacer progressivement la dépendance à `VehicleBody3D` par un contrôleur `RigidBody3D` avec suspension indépendante par raycast ; garder une interface de commandes commune. Ne pas prétendre que le simple anti-roulis natif résout les limites du moteur.
3. **Pneus et surfaces** : friction combinée longitudinale/latérale et coefficients par asphalte sec, pluie, gravier, latérite, boue, sable et herbe.
4. **Franchissement** : la suspension raycast doit détecter les contacts et leurs normales, appliquer les forces par roue, puis tester trottoir, ralentisseur, nid-de-poule, rampe, fossé et terrain déformé ; ne pas donner à une citadine les capacités d'un 4×4.
5. **Véhicules lourds** : essieux multiples et articulation réelle du semi-remorque ; ne pas simuler un camion comme une berline agrandie.
6. **Validation** : banc d'essai automatisé avec accélération, freinage, virage, slalom, pente, montée de trottoir, saut, tonneau et récupération. Mesurer vitesse, débattement, compression, accélération latérale et angle de roulis.

## Règles de réutilisation

- Les dépôts cités servent de références techniques, pas d'autorisation implicite de copier leurs assets ou leur code.
- Conserver les licences et crédits de chaque composant repris.
- Ne pas remplacer les modèles de véhicules existants par les modèles de démonstration des dépôts.
- La cible du projet reste Godot 4.3 et les performances doivent rester adaptées aux machines modestes.
- Aucun résultat de test physique n'est déclaré tant que les scènes n'ont pas été exécutées dans Godot.
