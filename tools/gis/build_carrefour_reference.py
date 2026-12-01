#!/usr/bin/env python3
"""Build candidate road junctions inside the 72 gameplay polygons."""
from __future__ import annotations
import csv, hashlib, json, math, struct
from pathlib import Path
from shapely.geometry import shape
from shapely.ops import transform, unary_union
from shapely.strtree import STRtree

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "data/analysis/carrefours_jouables"
OUT.mkdir(parents=True, exist_ok=True)
LON0, LAT0 = 9.4475, 0.4
SX = 111320.0 * math.cos(math.radians(LAT0))
SY = 111320.0
MOTOR = {"motorway","motorway_link","trunk","trunk_link","primary","primary_link","secondary","secondary_link","tertiary","tertiary_link","unclassified","residential","living_street","service","road"}

def load(p): return json.loads(p.read_text(encoding="utf-8"))
def val(p,k):
    v=p.get(k)
    return str(v).strip() if v not in (None,"") else ""
def project(g): return transform(lambda x,y,z=None: ((x-LON0)*SX,(y-LAT0)*SY),g)
def ll(x,y): return LON0+x/SX,LAT0+y/SY
def bearing(a,b): return (math.degrees(math.atan2(b.x-a.x,b.y-a.y))+360)%360
def gap(a,b): return abs((a-b+180)%360-180)
def branches_unique(values):
    kept=[]
    for a in sorted(values):
        if all(gap(a,b)>=25 for b in kept): kept.append(a)
    return kept
def line_bearings(line,p):
    d=line.project(p); step=min(6.0,max(2.0,line.length*.01))
    result=[]
    before=line.interpolate(max(0,d-step)); after=line.interpolate(min(line.length,d+step))
    if before.distance(p)>.2: result.append(bearing(p,before))
    if after.distance(p)>.2: result.append(bearing(p,after))
    return result
def dem_sample(lon,lat,m,a):
    x=(lon-m["center_lon"])*SX
    z=(m["center_lat"]-lat)*SY
    c=(x-m["x_min"])/m["spacing_m"]; r=(z-m["z_min"])/m["spacing_m"]
    if r<0 or c<0 or r>m["rows"]-1 or c>m["columns"]-1: return None
    r0,c0=int(r),int(c); r1=min(r0+1,m["rows"]-1); c1=min(c0+1,m["columns"]-1)
    fr,fc=r-r0,c-c0
    at=lambda y,x:a[y*m["columns"]+x]
    return float(at(r0,c0)*(1-fc)*(1-fr)+at(r0,c1)*fc*(1-fr)+at(r1,c0)*(1-fc)*fr+at(r1,c1)*fc*fr)
def terrain(lon,lat,m,a):
    h=dem_sample(lon,lat,m,a)
    if h is None: return None,{}
    prof={}
    for name,az in [("N",0),("NE",45),("E",90),("SE",135),("S",180),("SW",225),("W",270),("NW",315)]:
        q=math.radians(az); dx=math.sin(q)*150; dy=math.cos(q)*150
        end=dem_sample(lon+dx/SX,lat+dy/SY,m,a)
        prof[name]=None if end is None else round((end-h)/150*100,2)
    return round(h,2),prof

def main():
    roads=load(ROOT/"data/osm/roads.geojson")
    zones=load(ROOT/"data/osm/neighbourhoods.geojson")
    pois=load(ROOT/"data/osm/pois.geojson")
    meta=load(ROOT/"data/terrain/libreville_dem_extended.json")
    raw=(ROOT/"data/terrain/libreville_dem_extended_f32.bin").read_bytes()
    count=meta["rows"]*meta["columns"]
    if len(raw)!=count*4: raise RuntimeError("DEM dimensions mismatch")
    dem=struct.unpack("<"+"f"*count,raw)
    zfeatures=[f for f in zones["features"] if f.get("properties",{}).get("game_zone",True)]
    zgeoms=[project(shape(f["geometry"])) for f in zfeatures]
    playable=unary_union(zgeoms)
    segments=[]
    for f in roads["features"]:
        p=f.get("properties",{}); hw=val(p,"highway")
        if hw not in MOTOR or val(p,"bridge") in {"yes","viaduct"} or val(p,"tunnel") in {"yes","culvert"}: continue
        geom=project(shape(f["geometry"]))
        parts=[geom] if geom.geom_type=="LineString" else list(geom.geoms) if geom.geom_type=="MultiLineString" else []
        for line in parts:
            if line.length>=1:
                segments.append({"geometry":line,"props":p,"way":val(p,"osm_id") or val(p,"id") or val(p,"@id")})
    geoms=[s["geometry"] for s in segments]
    tree=STRtree(geoms)
    rawpts={}
    for i,s in enumerate(segments):
        for j in tree.query(s["geometry"]):
            j=int(j)
            if j<=i: continue
            t=segments[j]; p1,p2=s["props"],t["props"]
            if (val(p1,"layer") or "0")!=(val(p2,"layer") or "0"): continue
            inter=s["geometry"].intersection(t["geometry"])
            if inter.is_empty: continue
            pts=[inter] if inter.geom_type=="Point" else list(inter.geoms) if inter.geom_type=="MultiPoint" else []
            for p in pts:
                if not playable.covers(p): continue
                k=(round(p.x,2),round(p.y,2))
                rec=rawpts.setdefault(k,{"point":p,"segments":{}})
                rec["segments"][s["way"] or str(i)]=s
                rec["segments"][t["way"] or str(j)]=t
    poi_items=[(project(shape(f["geometry"])),f.get("properties",{})) for f in pois.get("features",[])]
    poi_tree=STRtree([x[0] for x in poi_items]) if poi_items else None
    # Regrouper les intersections quasi confondues dues au découpage OSM
    # des voies. Le seuil de 12 m évite de compter plusieurs fois le même
    # carrefour, sans fusionner systématiquement deux carrefours de quartier.
    raw_records=list(rawpts.values())
    raw_geoms=[x["point"] for x in raw_records]
    raw_tree=STRtree(raw_geoms)
    parent=list(range(len(raw_records)))
    def root(i):
        while parent[i]!=i:
            parent[i]=parent[parent[i]]
            i=parent[i]
        return i
    for i,p0 in enumerate(raw_geoms):
        for j in raw_tree.query(p0.buffer(12.0)):
            j=int(j)
            if j<=i or p0.distance(raw_geoms[j])>12.0: continue
            a,b=root(i),root(j)
            if a!=b: parent[b]=a
    clustered={}
    for i,rec in enumerate(raw_records):
        clustered.setdefault(root(i),[]).append(rec)
    clusters=[]
    for members in clustered.values():
        # Point représentatif = centroïde des points géométriques du groupe.
        from shapely.geometry import MultiPoint
        p=MultiPoint([m["point"] for m in members]).centroid
        segmap={}
        for m in members: segmap.update(m["segments"])
        clusters.append({"point":p,"segments":segmap,"raw_intersection_count":len(members)})
    features=[]; rows=[]
    for rec in clusters:
        p=rec["point"]; segs=list(rec["segments"].values())
        bearings=[]
        for s in segs: bearings.extend(line_bearings(s["geometry"],p))
        dirs=branches_unique(bearings)
        if len(dirs)<3: continue
        lon,lat=ll(p.x,p.y); h,prof=terrain(lon,lat,meta,dem)
        names=set(); roadrefs=[]
        for s in segs:
            q=s["props"]; name=val(q,"name")
            if name: names.add(name)
            roadrefs.append({"osm_way_id":s["way"],"name":name,"highway":val(q,"highway"),"ref":val(q,"ref"),"layer":val(q,"layer") or "0"})
        near=[]
        if poi_tree is not None:
            for idx in poi_tree.query(p.buffer(65)):
                pg,pp=poi_items[int(idx)]
                dist=pg.distance(p)
                nm=val(pp,"name")
                if dist<=65 and nm:
                    near.append({"name":nm,"category":val(pp,"category") or val(pp,"amenity") or val(pp,"shop"),"distance_m":round(dist,1)})
        near=sorted(near,key=lambda x:x["distance_m"])[:12]
        key=f"{lon:.6f},{lat:.6f}"
        rid="LS-CF-AUTO-"+hashlib.sha1(key.encode("ascii")).hexdigest()[:8].upper()
        maxs=max((abs(x) for x in prof.values() if x is not None),default=None)
        props={"reference_id":rid,"latitude":round(lat,7),"longitude":round(lon,7),"branch_count_estimate":len(dirs),"branch_bearings_deg":[round(x,1) for x in dirs],"road_way_count":len(roadrefs),"raw_intersections_merged":rec["raw_intersection_count"],"road_names":sorted(names),"road_refs":roadrefs,"nearby_named_pois_65m":near,"altitude_srtm_m":h,"max_abs_150m_slope_pct":None if maxs is None else round(maxs,2),"slope_profile_150m_pct":prof,"boundary_test":"inside_union_of_72_gameplay_polygons","candidate_status":"OSM geometric candidate; verify grade separation and real-world junction","confidence":"medium-low"}
        features.append({"type":"Feature","id":rid,"properties":props,"geometry":{"type":"Point","coordinates":[round(lon,7),round(lat,7)]}})
        rows.append({"reference_id":rid,"latitude":round(lat,7),"longitude":round(lon,7),"branches":len(dirs),"road_ways":len(roadrefs),"road_names":" / ".join(sorted(names)),"nearby_pois":" / ".join(x["name"] for x in near[:5]),"altitude_srtm_m":h,"max_abs_150m_slope_pct":props["max_abs_150m_slope_pct"],"branch_bearings_deg":" / ".join(str(round(x,1)) for x in dirs)})
    features.sort(key=lambda f:(f["properties"]["latitude"],f["properties"]["longitude"]))
    rows.sort(key=lambda r:(r["latitude"],r["longitude"]))
    for i,f in enumerate(features,1): f["properties"]["sequence_north_to_south"]=i
    meta_out={"roads_features":len(roads["features"]),"motor_road_segments_checked":len(segments),"gameplay_polygons":len(zfeatures),"raw_pairwise_intersection_count":len(rawpts),"candidate_junction_count":len(features),"cluster_radius_m":12.0,"method":"pairwise road-line intersections; unique approach bearings; 65m named POI context; SRTM1 altitude and 8 directional gradients over 150m","caution":"OSM candidates only. Untagged grade-separated crossings and incomplete topology may remain. The 72 gameplay polygons are approximate, non-official boundaries.","attribution":"© OpenStreetMap contributors (ODbL 1.0); NASA/NGA SRTM1"}
    fc={"type":"FeatureCollection","name":"libreville_stories_playable_junction_candidates","metadata":meta_out,"features":features}
    (OUT/"intersections_candidates.geojson").write_text(json.dumps(fc,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    with (OUT/"intersections_candidates.csv").open("w",newline="",encoding="utf-8-sig") as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]) if rows else ["reference_id"]); w.writeheader(); w.writerows(rows)
    report={**meta_out,"first_north_to_south":[f["properties"]["reference_id"] for f in features[:10]],"last_south_to_north":[f["properties"]["reference_id"] for f in features[-10:]]}
    (OUT/"report.json").write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    (OUT/"README.md").write_text("# Inventaire SIG des carrefours candidats\n\nGénéré par tools/gis/build_carrefour_reference.py. Le GeoJSON et le CSV recensent les intersections OSM à trois branches ou plus dans l'union des 72 polygones de gameplay. Les POI à 65 m sont des indices, pas une preuve de visibilité. Altitudes et pentes issues du SRTM1 30 m : elles décrivent le relief général, pas la chaussée ni les tabliers. Les croisements à niveau différent sans tags OSM peuvent subsister ; contrôle QGIS/Godot et visuel obligatoire. Attribution : © OpenStreetMap contributors (ODbL 1.0), NASA/NGA SRTM1.\n",encoding="utf-8")
    print(json.dumps(report,ensure_ascii=False,indent=2))
if __name__=="__main__": main()
