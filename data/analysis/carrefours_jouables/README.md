# Inventaire SIG des carrefours candidats

Généré par tools/gis/build_carrefour_reference.py. Le GeoJSON et le CSV recensent les intersections OSM à trois branches ou plus dans l'union des 72 polygones de gameplay. Les POI à 65 m sont des indices, pas une preuve de visibilité. Altitudes et pentes issues du SRTM1 30 m : elles décrivent le relief général, pas la chaussée ni les tabliers. Les croisements à niveau différent sans tags OSM peuvent subsister ; contrôle QGIS/Godot et visuel obligatoire. Attribution : © OpenStreetMap contributors (ODbL 1.0), NASA/NGA SRTM1.

## Ouvrages dénivelés — couche séparée

Le fichier `ouvrages_dedeniveles.geojson` isole les objets OSM de ponts/viaducs qui possèdent au moins un sommet cartographique à l'intérieur de l'union des 72 secteurs jouables. La sélection actuelle contient 77 objets : 68 tronçons routiers d'ouvrage et 9 emprises polygonales.

Cette couche est distincte des carrefours à niveau égal. Elle sert à examiner les tabliers, ponts et emprises d'échangeurs sans les mélanger aux intersections de surface. Le filtrage est un test de présence d'au moins un sommet dans le périmètre ; les géométries ne sont pas découpées aux frontières.

Génération reproductible : `python tools/gis/build_grade_separated_inventory.py`.

**Attention :** les géométries OSM ne sont pas des modèles 3D. Elles ne donnent pas automatiquement les hauteurs, piles, épaisseurs, profils verticaux ou rampes complètes. Contrôle visuel/QGIS obligatoire avant toute modélisation.

## Repérage visuel des grands ouvrages

Le dossier documentaire `docs/REPERAGE_VISUEL_ECHANGEURS_LIBREVILLE.md` recense les sites à examiner : Cité de la Démocratie, Cité de la Caisse, IAI, Charbonnages, Nzeng-Ayong, PK5 et Awendjé. Il rassemble les sources visuelles et travaux publics disponibles, distingue pont, passage supérieur, passage inférieur et échangeur, et précise les éléments à relever pour la reconstruction.

Ce document ne valide pas encore les dimensions ni les cotes altimétriques. Les axes et emprises restent des références OSM à confronter aux vues aériennes, photos et données de terrain.


## Relevé des réseaux par niveau — PK5, Awendjé, IAI, Charbonnages, Nzeng-Ayong, Cité de la Caisse et Cité de la Démocratie

Le relevé fonctionnel par site (PK5, Awendjé, IAI, Charbonnages, Nzeng-Ayong, Cité de la Caisse et Cité de la Démocratie) est détaillé dans `docs/SCHEMAS_CIRCULATION_ECHANGEURS.md`. Il sépare les niveaux, les mouvements à relever et les connexions qui restent bloquées tant qu'elles ne sont pas confirmées.

Le générateur `tools/gis/build_priority_interchange_network.py` prépare une couche de contrôle des routes dans un rayon local autour de chacun de ces sept sites. Il classe les tronçons selon les indices OSM (`bridge`, `tunnel`, `layer`) et construit des groupes de connexions uniquement entre extrémités proches (8 m maximum) appartenant au même niveau indicatif.

Exécution :

```bash
python tools/gis/build_priority_interchange_network.py
```

Fichiers produits :
- `flux_niveaux_prioritaires.geojson` : tronçons routiers retenus et points de connexion candidats, à ouvrir dans QGIS ;
- `flux_niveaux_prioritaires_report.json` : volumes et limites par site.

**Précaution importante :** `GROUND_OR_UNSPECIFIED` signifie que les données OSM ne déclarent pas de pont ou de tunnel ; cela ne garantit pas que le tronçon est réellement au niveau du sol. Le graphe ne relie que les extrémités de lignes et ne devine ni les jonctions en milieu de tronçon ni les bretelles absentes. Pour PK5 en particulier, les trajectoires de sortie vers PK6 restent à confirmer sur vues aériennes ou vidéo avant de devenir des routes jouables. Ce générateur ne crée aucun modèle 3D et ne certifie pas la circulation actuelle.


### Deux secteurs ajoutés à la revue

- **Cité de la Démocratie** : zone de travail autour de l'échangeur de la Démocratie. Les références OSM `way/448337123` et `way/448836549` sont des points de départ ; les voies sur et sous ouvrage restent à confirmer par imagerie/vidéo.
- **Cité de la Caisse** : zone de travail centrée sur `way/1395147722`, l'emprise OSM est nommée « Pont de la Caisse » (way/1395147722), ce qui confirme l'identification cartographique. Les voies basses et les raccordements restent à contrôler visuellement.

Le rapport indique désormais un champ `site_identity_status` afin de distinguer les identifications confirmées dans OSM des géométries qui attendent encore une vérification visuelle. Les deux secteurs sont inclus dans la même limite de contrôle du projet ; aucune géométrie extérieure n'est ajoutée volontairement.

### Première revue topologique PK5

La couche `pk5_revue_topologique.geojson` regroupe l'emprise du pont, les deux tronçons supérieurs RN1 et neuf points candidats d'approche/carrefour. Ces points restent non connectés tant que leurs niveaux et mouvements ne sont pas vérifiés. La fiche détaillée est dans `docs/FICHE_RELEVE_ECHANGEUR_PK5.md`.


### Extraction routière détaillée de PK5

- `pk5_reseau_routier_extrait.geojson` : 36 géométries OSM routières découpées à la fenêtre PK5 (bretelles OSM, axes principaux et voies locales).
- `../../../../docs/FICHE_RELEVE_ECHANGEUR_PK5.md` : fiche de relevé, références OSM et précautions de validation des niveaux.

Les voies `trunk_link` sont des candidates de bretelles, pas des rampes validées sur le terrain. Ne pas connecter automatiquement des voies dont le niveau physique n'a pas été confirmé.

- `pk5_noeuds_topologiques.geojson` : 19 nœuds OSM partagés issus de 38 voies ; quatre conflits potentiels de niveau sont bloqués jusqu'à vérification verticale.

- [Mouvements de circulation candidats PK5](pk5_mouvements_circulation_candidats.json) — sens OSM, 19 nœuds, 37 paires de mouvements hypothétiques ; ne constitue pas un graphe de circulation validé.
