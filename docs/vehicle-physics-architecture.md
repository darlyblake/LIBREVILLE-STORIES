# Architecture de physique automobile — LIBREVILLE STORIES

## Décision technique

La conduite avancée ne doit plus dépendre de VehicleBody3D / VehicleWheel3D ni de corrections de vitesse appliquées directement au châssis. La cible est un châssis rigide (RigidBody3D) et un solveur de roues indépendant basé sur des raycasts et des forces.

## Nouveau noyau

- game/scripts/vehicles/raycast_vehicle_physics.gd : suspension par roue, ressort/amortisseur, contact pneu-sol, forces longitudinales et latérales, limite d'adhérence combinée, traction avant/arrière/intégrale, frein de service et frein à main, boîte automatique simplifiée et régime moteur.
- Le châssis reçoit exclusivement des forces via apply_force() / apply_torque(). Aucune affectation de global_position, linear_velocity ou rotation pour piloter le véhicule.
- Les quatre points de suspension sont des données de configuration du véhicule. Ils ne sont pas déduits de manière aveugle des meshes GLB.
- Les roues et leur animation sont visuelles uniquement et suivent les mesures de suspension renvoyées par le solveur.
- Les collisions du châssis sont indépendantes du modèle visuel.

## Intégration progressive

Le contrôleur historique game/scripts/vehicle_controller.gd et game/scenes/vehicle.tscn sont conservés temporairement pour ne pas casser l'entrée/sortie, les portes, les caméras et les scènes de circulation. Le nouveau solveur est une base isolée à intégrer dans une scène de test avant bascule du véhicule jouable.

## Ordre de validation obligatoire

1. Châssis simple sur sol plat : poids, chute, rebond et repos.
2. Quatre suspensions : contact 4/4, compression/rebond et absence d'enfoncement des pneus.
3. Traction : démarrage progressif, rapports, vitesse maximale et marche arrière.
4. Pneus : freinage, virage, glisse contrôlée et adhérence réduite sur sol mouillé.
5. Stabilité : transfert de charge, roulis, tangage et centre de gravité.
6. Collisions : obstacles, trottoirs, autres véhicules et retournement.
7. Seulement après validation : raccordement aux commandes joueur, caméras, portes et trafic.

## Limites connues de la première version

- Le script est un prototype de solveur et doit être validé dans Godot 4.3 avant d'être relié au véhicule de production.
- La boîte est automatique simplifiée ; embrayage, différentiel ouvert/limité, ABS, ESP, température et dégâts mécaniques restent des étapes suivantes.
- Les forces de pneus sont un modèle de jeu (courbe simplifiée), pas une simulation d'ingénierie automobile certifiée.
- Les positions de roues doivent être définies par modèle/châssis et vérifiées en mètres dans Blender ou Godot.
