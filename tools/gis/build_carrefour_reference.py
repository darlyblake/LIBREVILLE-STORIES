#!/usr/bin/env python3
"""Build a reproducible intersection inventory clipped to the 72 gameplay polygons.
Run from repository root: python tools/gis/build_carrefour_reference.py
Dependency: pip install shapely
"""
import csv, json, math, struct\nfrom numbers import Integral
from pathlib import Path
from shapely.geometry import shape
from shapely.ops import unary_union
from shapely.strtree import STRtree

ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/"data/analysis/carrefours_jouables"
OUT.mkdir(parents=True,exist_ok=True)

def load(p):
    with open(p,encoding="utf-8") as f: return json.load(f)

def lines(g):
    if g.geom_type=="LineString": return [g]
    if g.geom_type in ("MultiLineString","GeometryCollection"):
        return sum((lines(x) for x in g.geoms),[])
    return []

def val(p,k):
    x=p.get(k)
    return str(x).strip() if x not in (None,"") else ""

def dem_sample(lon,lat,m,a):
    x=(lon-m["center_lon"])*111320*math.cos(math.radians(m["center_lat"]))
    z=(m["center_lat"]-lat)*111320
    c=(x-m["x_min"])/m["spacing_m"]; r=(z-m["z_min"])/m["spacing_m"]
    if r<0 or c<0 or r>m["rows"]-1 or c>m["columns"]-1: return None
    r0,c0=int(r),int(c); r1=min(r0+1,m["rows"]-1); c1=min(c0+1,m["columns"]-1)
    fr,fc=r-r0,c-c0
    at=lambda y,x:a[y*m["columns"]+x]
    return (at(r0,c0)*(1-fc)*(1-fr)+at(r0,c1)*fc*(1-fr)+at(r1,c0)*(1-fc)*fr+at(r1,c1)*fc*fr)

def terrain(lon,lat,m,a):
    h=dem_sample(lon,lat,m,a)
    if h is None:return None,None,{}
    profile={}
    for d,az in [("N",0),("NE",45),("E",90),("SE",135),("S",180),("SO",225),("O",270),("NO",315)]:
        q=math.radians(az); dx=math.sin(q)*150; dz=-math.cos(q)*150
        lo=lon+dx/(111320*math.cos(math.radians(m["center_lat"])))
        la=lat-dz/111320
        end=dem_sample(lo,la,m,a)
        profile[d]=None if end is None else round((end-h)/150*100,2)
    slopes=[abs(x) for x in profile.values() if x is not None]
    return round(h,2),round(max(slopes),2) if slopes else None,profile

def main():
    roads=load(ROOT/"data/osm/roads.geojson")
    zones=load(ROOT/"data/osm/neighbourhoods.geojson")
    meta=load(ROOT/"data/terrain/libreville_dem_extended.json")
    raw=(ROOT/"data/terrain/libreville_dem_extended_f32.bin").read_bytes()
    count=meta["rows"]*meta["columns"]
    if len(raw)!=count*4: raise RuntimeError("Taille binaire DEM incompatible avec les métadonnées")
    elev=struct.unpack("<"+"f"*count,raw)
    polygons=[(f.get("properties",{}),shape(f["geometry"])) for f in zones["features"] if f.get("properties",{}).get("game_zone",True)]
    playable=unary_union([g for _,g in polygons])
    segments=[]
    for f in roads["features"]:
        p=f.get("properties",{}); hw=val(p,"highway")
        if not hw or hw in {"footway","steps","path","pedestrian"}:continue
        for ln in lines(shape(f["geometry"])):
            if ln.length>0:segments.append((ln,p))
    geoms=[x[0] for x in segments]; tree=STRtree(geoms)
    # Shapely 2 returns indices; Shapely 1 returns geometry objects.
    identity={id(g):i for i,g in enumerate(geoms)}
    candidates={}
    for i,(ln,p) in enumerate(segments):
        for q in tree.query(ln):
            j=int(q) if isinstance(q,Integral) else identity.get(id(q),-1)
            if j<=i:continue
            other,op=segments[j]
            if val(p,"bridge") in {"yes","viaduct"} or val(op,"bridge") in {"yes","viaduct"}:continue
            if val(p,"tunnel") in {"yes","culvert"} or val(op,"tunnel") in {"yes","culvert"}:continue
            inter=ln.intersection(other)
            pts=[inter] if inter.geom_type=="Point" else list(inter.geoms) if inter.geom_type=="MultiPoint" else []
            for pt in pts:
                if not playable.covers(pt):continue
                key=(round(pt.x,6),round(pt.y,6))
                rec=candidates.setdefault(key,{"point":pt,"roads":[]})
                for props in (p,op):
                    rid=props.get("osm_id",props.get("id",props.get("@id","")))
                    road={"osm_way_id":str(rid),"name":val(props,"name"),"highway":val(props,"highway"),"ref":val(props,"ref")}
                    if road not in rec["roads"]:rec["roads"].append(road)
    features=[]; table=[]
    for n,(key,rec) in enumerate(sorted(candidates.items(),key=lambda x:(x[0][1],x[0][0])),1):
        pt=rec["point"]; sector=next((p for p,g in polygons if g.covers(pt)),{})
        h,steep,prof=terrain(pt.x,pt.y,meta,elev)
        rid="LS-CF-%04d"%n
        names=sorted({r["name"] for r in rec["roads"] if r["name"]})
        props={"reference_id":rid,"sector":sector.get("name",sector.get("locality","")),
          "arrondissement":sector.get("arrondissement",""),"road_count":len(rec["roads"]),
          "road_names":names,"road_refs":rec["roads"],"altitude_m":h,
          "max_abs_slope_150m_pct":steep,"slope_profile_pct":prof,
          "terrain_source":"NASA/NGA SRTM1 30m, bilinear","boundary_test":"inside_union_72_gameplay_polygons",
          "validation":"OSM geometric candidate; field and visual verification pending"}
        features.append({"type":"Feature","id":rid,"properties":props,"geometry":{"type":"Point","coordinates":[pt.x,pt.y]}})
        table.append({"reference_id":rid,"longitude":pt.x,"latitude":pt.y,"sector":props["sector"],
          "arrondissement":props["arrondissement"],"road_count":props["road_count"],
          "road_names":" / ".join(names),"altitude_m":h,"max_abs_slope_150m_pct":steep,
          "slope_N_pct":prof.get("N"),"slope_E_pct":prof.get("E"),"slope_S_pct":prof.get("S"),"slope_W_pct":prof.get("O")})
    collection={"type":"FeatureCollection","name":"carrefours_jouables_osm_srtm",
      "metadata":{"roads_features":len(roads["features"]),"road_segments":len(segments),
      "gameplay_polygons":len(polygons),"candidate_intersections_inside_perimeter":len(features),
      "dem":"NASA/NGA SRTM1 30m; bilinear altitude; 8 directional gradients over 150m",
      "caution":"OSM geometric crossings are candidates, not field-verified junctions. Bridge/tunnel tags are excluded, but untagged grade separations may remain."},
      "features":features}
    (OUT/"intersections.geojson").write_text(json.dumps(collection,ensure_ascii=False,indent=2),encoding="utf-8")
    with (OUT/"intersections.csv").open("w",newline="",encoding="utf-8-sig") as f:
        w=csv.DictWriter(f,fieldnames=list(table[0]) if table else ["reference_id"]);w.writeheader();w.writerows(table)
    (OUT/"README.md").write_text("# Carrefours du périmètre jouable\n\nGénéré par tools/gis/build_carrefour_reference.py.\n\n"
      "Les points sont les croisements géométriques des voies OSM couverts par l'union des polygones de gameplay. "
      "L'altitude vient du DEM SRTM1 30 m; les pentes sont estimées sur 150 m dans huit directions. "
      "Contrôle QGIS/Godot obligatoire : niveaux dénivelés mal balisés, connexions réelles, position du centre et précision verticale. "
      "Les IDs dépendent des sources et du tri; figer les IDs après validation terrain.\n",encoding="utf-8")
    print("Intersections candidates:",len(features),"->",OUT)

if __name__=="__main__":main()
