# Maquette de référence — échangeur du PK5

## Objectif de cette phase

Reconstituer **la voirie de l'échangeur uniquement**, à partir de la photographie de maquette fournie à la racine du dépôt. Les bâtiments, commerces et équipements urbains sont volontairement exclus de cette première étape.

## Références déposées à la racine

- `images (7).jpeg` : photographie de la maquette imprimée dans un ouvrage. C'est la référence visuelle principale pour la forme générale.
- `image_3e8159ea.jpeg` et `image_3f7c0354.jpg` : vues de maquette 3D complémentaires. Elles aident à lire les talus, les espaces libres et les séparations, mais ne remplacent pas la photographie historique.

## Lecture géométrique à conserver

1. **Axe supérieur PK0–PK12** : voie continue surélevée qui traverse l'échangeur et passe au-dessus du corridor inférieur du PK5. Elle ne doit pas être découpée en plusieurs petits carrefours.
2. **Corridor inférieur à deux chaussées** : deux voies principales opposées, au niveau bas, pour les mouvements entre Awendjé et la direction Akanda / aéroport.
3. **Bretelles latérales** : les voies de montée et de descente se raccordent aux axes principaux par les grandes courbes visibles sur la maquette. Elles doivent rester des chaussées distinctes, avec leur propre profil vertical.
4. **Boucles et courbes** : conserver les grands rayons et la géométrie des boucles visibles sur la photographie. Ne pas remplacer l'ensemble par un échangeur autoroutier générique.
5. **Espaces entre chaussées** : préserver les îlots de terre, talus, zones herbeuses, dénivelés et espaces vides visibles. Aucun bâtiment ne doit être implanté dans ces surfaces à cette étape.

## Règles de modélisation

- Commencer par le terrain et les volumes de voirie.
- Construire les chaussées séparément : axe supérieur, deux chaussées inférieures, puis bretelles.
- Les croisements visuels ne sont pas automatiquement des jonctions : respecter les niveaux haut/bas.
- Ne pas fusionner deux voies simplement parce qu'elles se touchent dans la vue en perspective.
- Ne pas inventer de voies supplémentaires pour rendre l'échangeur « plus autoroutier ».
- Ne pas placer de bâtiments, clôtures urbaines ou quartiers avant validation de la voirie.
- Garder les dimensions réelles, rayons, largeurs et coordonnées comme **à relever** tant qu'ils ne sont pas confirmés par une source mesurable.

## Étapes

- [x] Références visuelles repérées dans le dépôt.
- [x] Dossier de travail PK5 créé.
- [x] Lecture initiale de l'organisation des niveaux consignée.
- [ ] Relever précisément les points de raccordement et les axes sur une vue de dessus.
- [ ] Construire le blockout 3D des chaussées et des talus.
- [ ] Comparer le blockout à la photographie de référence.
- [ ] Faire valider les voies par l'utilisateur.
- [ ] Ajouter ensuite les bâtiments uniquement dans les emplacements confirmés.

## Statut

**Référence identifiée — géométrie à reconstruire et à faire valider.** Ce document ne prétend pas fournir encore un tracé métrique ou une scène 3D finale.

## Premier blockout 3D Godot

Une scène autonome de prévisualisation a été ajoutée :

- Scène : `game/scenes/pk5_maquette_blockout.tscn`
- Générateur : `game/scripts/pk5_maquette_blockout.gd`

Pour la visualiser dans Godot 4.3, ouvrir la scène et lancer **F6**. Elle construit séparément l'axe supérieur, les deux chaussées basses, des bretelles courbes de principe et les espaces de terre. Elle n'est pas branchée à la scène principale du jeu afin de ne pas modifier le monde jouable avant validation.

**Limite importante :** c'est un blockout de travail schématique, pas une copie métrique ni un tracé géoréférencé de la maquette photographiée. Les positions relatives, les raccordements exacts, les pentes et les rayons doivent encore être confrontés à la vue de référence et corrigés avant intégration.
