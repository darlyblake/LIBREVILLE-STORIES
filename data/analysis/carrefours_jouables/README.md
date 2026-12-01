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
