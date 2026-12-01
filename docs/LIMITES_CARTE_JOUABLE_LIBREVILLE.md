# Limites de la carte jouable — LIBREVILLE STORIES

**Version :** 1.0 — vérification du périmètre courant, 1er décembre 2026  
**Source géométrique de référence :** `data/osm/neighbourhoods.geojson` sur `main` (72 polygones)  
**But :** donner des repères compréhensibles pour savoir où la carte commence et s'arrête lorsqu'on se déplace vers Akanda, Owendo, l'est et le littoral.

> **Attention :** les limites décrites ici sont celles du périmètre de gameplay actuellement construit dans le dépôt. Elles ne sont ni des frontières communales officielles, ni une reproduction exacte des limites administratives des arrondissements. Les polygones sont issus d'une partition Voronoï de 72 localités OSM, avec quelques frontières ajustées sur les routes, cours d'eau et la côte. La confiance SIG est déclarée faible et la revue visuelle QGIS/Godot reste à faire.

## 1. Réponse directe : les deux grands repères de sortie

| Direction | Repère souvent utilisé pour se situer dans le Grand Libreville | Situation dans la carte jouable actuelle |
|---|---|---|
| Vers Owendo (sud) | ACAE, puis Pont Nomba / Owendo selon l'axe emprunté | ACAE n'est pas un polygone nommé dans les 72 secteurs. Le Pont Nomba est clairement hors périmètre. Le bord sud du jeu est beaucoup plus au nord, autour des secteurs SMAG et Institut des Sports, avec les secteurs voisins de Lalala-Droite et IAI-Golf. |
| Vers Akanda (nord) | Aéroport Léon-Mba / échangeur de l'Aéroport, puis Okala et Akanda | L'échangeur de l'Aéroport est hors périmètre. Le bord nord des polygones actuels se trouve autour de Bas de Gué-Gué, Charbonnages et Cité de la Démocratie. La carte ne monte donc pas jusqu'à l'aéroport ni jusqu'à Akanda. |

**Correction importante :** ne pas programmer le Pont Nomba comme sortie sud de la carte actuelle, ni l'échangeur de l'Aéroport comme sortie nord. Ces deux lieux peuvent devenir des objectifs d'extension, mais ils ne sont pas compris dans les 72 cellules actuelles.

## 2. Limites directionnelles à reconnaître sur le terrain

### Nord — en direction d'Akanda

Le bord nord du périmètre est formé par plusieurs secteurs, pas par une seule ligne routière :
- **Bas de Gué-Gué** ;
- **Charbonnages** ;
- **Cité de la Démocratie**.

L'enveloppe nord calculée à partir des polygones atteint environ **0,438221° N**. L'échangeur de l'Aéroport est repéré dans l'inventaire des ponts vers **0,4417° N**, donc au nord de l'enveloppe. Le secteur de la Sablière, l'aéroport, Okala, Angondjé et Akanda ne doivent pas être considérés comme jouables sur la seule base de la carte actuelle.

Repère simple : en remontant depuis le centre vers le nord, on arrive aux zones Gué-Gué / Charbonnages / Cité de la Démocratie ; la carte actuelle s'arrête dans ce secteur avant l'aéroport.

### Sud — en direction d'ACAE et d'Owendo

Le bord sud SIG atteint environ **0,356950° N**. Les polygones les plus au sud sont :
- **SMAG** ;
- **Institut des Sports** ;
- puis, au nord immédiat ou à proximité, **Lalala-Droite**, **Lalala-Gauche** et **IAI-Golf**.

Le Pont Nomba est repéré dans l'inventaire OSM vers **0,3428° N**, nettement au sud de la limite du jeu. Le pont Nomba, le CHU d'Owendo, les quartiers d'Owendo et les installations portuaires sont donc hors de la carte actuelle.

**À propos d'ACAE :** ACAE est un repère connu sur l'axe sud et apparaît dans des listes de quartiers du 5e arrondissement de Libreville. Mais ACAE ne constitue pas, à lui seul, une frontière administrative officielle avec Owendo. Les documents municipaux définissent les limites au moyen de routes et de cours d'eau ; la limite sud du 5e arrondissement mentionne notamment la rivière Lowé et un marigot près de l'ancienne route d'Owendo. Le nom ACAE ne doit donc pas être utilisé comme équivalent automatique de « frontière communale ».

Repère simple : la carte jouable actuelle s'arrête dans le secteur SMAG / Institut des Sports / IAI-Golf, bien avant le Pont Nomba.

### Ouest — côté estuaire et front de mer

La bordure ouest suit en partie le littoral et les secteurs côtiers. Les secteurs de repère côté ouest comprennent :
- **Camp des Boys** ;
- **Batterie 4** ;
- **Quaben** ;
- **Louis** ;
- **Baie des Rois** ;
- **Michel Marine** et les secteurs de Glass selon les portions de côte.

L'enveloppe ouest atteint environ **9,422903° E**, mais la côte est irrégulière : cette valeur n'est pas une ligne verticale et ne signifie pas que toute la zone située à l'ouest est jouable.

### Est — vers l'intérieur, Sibang et les quartiers de l'axe PK

La bordure est atteint environ **9,496112° E**. Les secteurs qui touchent l'enveloppe orientale comprennent :
- **Sibang** ;
- **Cité des Ambassadeurs** ;
- **Beau-Séjour** ;
- **Mindoubé 1** ;
- **Mindoubé 2** ;
- **IAI-Golf** dans la partie sud-est.

Il ne faut pas prolonger automatiquement la carte jusqu'à PK10, PK12, Bikélé ou Ntoum. Ces localités ne font pas partie des 72 cellules actuelles.

## 3. Les coordonnées de contrôle du périmètre

Enveloppe géographique calculée à partir de l'union des 72 polygones :
- Nord : **0,4382212° N**
- Sud : **0,3569500° N**
- Est : **9,4961116° E**
- Ouest : **9,4229029° E**

Cette enveloppe est seulement un rectangle englobant. **Elle n'est pas le contour de la carte.** Le périmètre réel est une union de 72 polygones irréguliers ; certains points à l'intérieur du rectangle peuvent être hors jeu, notamment des espaces d'eau, des vides ou des zones qui ne sont pas couvertes par les cellules.

## 4. Quartiers et secteurs de bordure à retenir

| Bord | Secteurs de repère présents dans le jeu | Ce qui est hors carte ou non garanti |
|---|---|---|
| Nord | Bas de Gué-Gué, Charbonnages, Cité de la Démocratie, Haut de Gué-Gué | Échangeur Aéroport, Aéroport, Sablière nord, Okala, Akanda |
| Sud | SMAG, Institut des Sports, Lalala-Droite, Lalala-Gauche, IAI-Golf, Mindoubé 1 | Pont Nomba, CHU Owendo, Owendo Port, Akournam, Alénakiri, Awoungou |
| Ouest | Camp des Boys, Batterie 4, Quaben, Louis, Baie des Rois, Michel Marine, Glass | L'eau de l'estuaire et toute zone située au-delà des polygones côtiers |
| Est | Sibang, Cité des Ambassadeurs, Beau-Séjour, Mindoubé 1 et 2, Nzeng-Ayong | PK10-PK12, Bikélé, Ntoum et secteurs plus éloignés |

Les secteurs de bordure peuvent être coupés par la limite de gameplay : la présence du nom d'un quartier ne signifie pas que tout le quartier administratif est inclus.

## 5. Différence entre carte jouable et limites administratives

La commune de Libreville comporte six arrondissements ; Akanda et Owendo sont des communes distinctes du Grand Libreville. Les pages municipales décrivent des limites administratives par des routes, ponts, rivières, rivages et points de référence. Elles ne correspondent pas aux 72 polygones de notre jeu.

Quelques repères administratifs utiles :
- Le 1er arrondissement de Libreville décrit une limite nord passant par la plage du Remorqueur et la route de la Sablière jusqu'au carrefour de la route d'Okala et de la route du Cap Estérias.
- Le 5e arrondissement décrit une limite sud faisant intervenir la rivière Lowé et un marigot près de l'ancienne route d'Owendo.
- Des textes officiels distinguent les communes de Libreville, d'Akanda et d'Owendo ; le Grand Libreville est donc plus vaste que la carte actuelle du jeu.

Ces éléments permettent de comprendre la géographie réelle, mais ne doivent pas remplacer le contrôle des polygones du jeu.

## 6. Sources

### Sources internes du jeu
- `data/osm/neighbourhoods.geojson` — 72 polygones, enveloppe et statut de confiance.
- `data/osm/README_LIMITES_GAMEPLAY.md` — méthode de génération, correspondance des secteurs et limites connues.
- `docs/INVENTAIRE_SIG_PONTS_EMPRISE_JOUABLE.md` — coordonnées OSM approximatives de l'échangeur de l'Aéroport et du Pont Nomba.

### Sources publiques
- Mairie de Libreville, **Premier Arrondissement — Délimitation** : https://libreville.ga/municipalite/premier-arrondissement/
- Mairie de Libreville, **Cinquième Arrondissement — Délimitation** : https://libreville.ga/municipalite/cinquieme-arrondissement/
- Mairie de Libreville, **Quatrième Arrondissement — Délimitation** : https://libreville.ga/municipalite/quatrieme-arrondissement/
- Mairie de Libreville, **Sixième Arrondissement — Délimitation** : https://libreville.ga/municipalite/sixieme-arrondissement/
- *Le Pratique du Gabon*, plan de Libreville, montrant notamment Lalala, IAI, Pont Nomba et la commune d'Owendo : https://www.lepratiquedugabon.com/wp-content/uploads/2025/10/Pratique-du-Gabon-2025_Complet.pdf
- *Petit Futé*, « Les extrémités de Libreville », repères descriptifs sur Sablière, l'aéroport et la direction d'Owendo : https://www.petitfute.com/v56176-libreville/decouvrir/d2742-quartiers/
- Journal officiel / loi n°020/2025 du 27 juin 2025, répartition des sièges et listes de quartiers : https://admin.cere-gabon.org/wp-content/uploads/2025/09/Loi-n%C2%B00202025-du-27-juin-2025-portant-repartition-des-sieges-1.pdf

## 7. Règle de production

Pour toute nouvelle route, carrefour, bâtiment ou destination :
1. tester le point dans l'union des 72 polygones ;
2. si le point est hors polygones, ne pas l'intégrer à la carte jouable actuelle ;
3. conserver les lieux extérieurs dans une liste « extension future » ;
4. ne jamais étendre le périmètre en se basant seulement sur le nom d'un quartier ou sur une carte de Grand Libreville ;
5. avant de déclarer les limites définitives, afficher les polygones et les routes dans QGIS puis les contrôler dans Godot.

**Conclusion opérationnelle :** pour la version actuelle, retenir comme repères grossiers : au nord Gué-Gué / Charbonnages / Cité de la Démocratie ; au sud SMAG / Institut des Sports / Lalala–IAI ; à l'ouest le littoral jusqu'aux cellules côtières ; à l'est Sibang / Cité des Ambassadeurs / Mindoubé. Le Pont Nomba et l'échangeur de l'Aéroport restent hors carte.
