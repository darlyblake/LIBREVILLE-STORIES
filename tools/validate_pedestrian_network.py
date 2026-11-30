#!/usr/bin/env python3
"""Validate the generated Libreville pedestrian graph used by Godot AStar2D."""

import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NETWORK = ROOT / "data" / "simulation" / "pedestrian_network.json"
CATALOG = ROOT / "data" / "simulation" / "location_catalog.json"


def fail(message: str) -> None:
    print(f"ERROR: {message}", file=sys.stderr)
    raise SystemExit(1)


def main() -> None:
    try:
        graph = json.loads(NETWORK.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        fail(f"cannot read pedestrian network: {exc}")

    nodes = graph.get("nodes")
    adjacency = graph.get("adjacency")
    if not isinstance(nodes, list) or not isinstance(adjacency, list):
        fail("nodes and adjacency must be arrays")
    if len(nodes) < 1000 or len(nodes) != len(adjacency):
        fail(f"unexpected graph size: {len(nodes)} nodes / {len(adjacency)} adjacency lists")

    bounds = graph.get("bounds", {})
    west, east = float(bounds["west"]), float(bounds["east"])
    south, north = float(bounds["south"]), float(bounds["north"])
    for node_id, coordinate in enumerate(nodes):
        if not isinstance(coordinate, list) or len(coordinate) < 2:
            fail(f"node {node_id} has invalid coordinates")
        lon, lat = float(coordinate[0]), float(coordinate[1])
        if not math.isfinite(lon) or not math.isfinite(lat):
            fail(f"node {node_id} has non-finite coordinates")
        if not (west <= lon <= east and south <= lat <= north):
            fail(f"node {node_id} lies outside the declared Libreville bounds")

    edge_count = 0
    for node_id, neighbours in enumerate(adjacency):
        if not isinstance(neighbours, list):
            fail(f"adjacency[{node_id}] is not an array")
        if len(neighbours) != len(set(neighbours)):
            fail(f"adjacency[{node_id}] contains duplicate links")
        for neighbour in neighbours:
            if not isinstance(neighbour, int) or neighbour < 0 or neighbour >= len(nodes):
                fail(f"adjacency[{node_id}] contains invalid node id {neighbour!r}")
            if neighbour == node_id:
                fail(f"node {node_id} links to itself")
            if node_id not in adjacency[neighbour]:
                fail(f"asymmetric connection {node_id} -> {neighbour}")
            if neighbour > node_id:
                edge_count += 1

    if edge_count < 1000:
        fail(f"too few edges: {edge_count}")

    # Connectivity is reported for diagnostics; OSM may legitimately contain
    # isolated pedestrian networks, gated compounds, or disconnected areas.
    component_by_node = [-1] * len(nodes)
    component_sizes = []
    for start in range(len(nodes)):
        if component_by_node[start] >= 0:
            continue
        component_id = len(component_sizes)
        stack = [start]
        component_by_node[start] = component_id
        size = 0
        while stack:
            current = stack.pop()
            size += 1
            for neighbour in adjacency[current]:
                if component_by_node[neighbour] < 0:
                    component_by_node[neighbour] = component_id
                    stack.append(neighbour)
        component_sizes.append(size)

    try:
        catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        fail(f"cannot read location catalog: {exc}")
    locations = catalog.get("locations")
    if not isinstance(locations, list) or not locations:
        fail("location catalog has no locations")

    # Spatial grid: check POI snapping without an all-pairs nearest-node scan.
    cell_size = 35.0
    node_grid = {}
    world_nodes = []
    for lon, lat in nodes:
        x = (lon - 9.4475) * 111320.0 * math.cos(math.radians(0.400))
        z = (0.400 - lat) * 111320.0
        world_nodes.append((x, z))
        cell = (math.floor(x / cell_size), math.floor(z / cell_size))
        node_grid.setdefault(cell, []).append(len(world_nodes) - 1)

    def nearest_network_node(x, z):
        gx, gz = math.floor(x / cell_size), math.floor(z / cell_size)
        best_id, best_distance = -1, float("inf")
        for dx in (-1, 0, 1):
            for dz in (-1, 0, 1):
                for node_id in node_grid.get((gx + dx, gz + dz), []):
                    nx, nz = world_nodes[node_id]
                    distance = math.hypot(nx - x, nz - z)
                    if distance < best_distance:
                        best_id, best_distance = node_id, distance
        return best_id, best_distance

    reachable_by_category = {}
    for location in locations:
        if not isinstance(location, dict):
            continue
        try:
            lon, lat = float(location["longitude"]), float(location["latitude"])
        except (KeyError, TypeError, ValueError):
            continue
        if not math.isfinite(lon) or not math.isfinite(lat):
            continue
        x = (lon - 9.4475) * 111320.0 * math.cos(math.radians(0.400))
        z = (0.400 - lat) * 111320.0
        node_id, distance = nearest_network_node(x, z)
        if node_id >= 0 and distance <= 35.0:
            category = str(location.get("category", ""))
            reachable_by_category[category] = reachable_by_category.get(category, 0) + 1

    required_categories = {"work", "school", "food", "nightlife", "leisure"}
    missing_categories = sorted(category for category in required_categories if reachable_by_category.get(category, 0) == 0)
    if missing_categories:
        fail("no POIs within 35 m of pedestrian network for: " + ", ".join(missing_categories))

    links = graph.get("proximity_links", [])
    for link in links:
        a, b = int(link["from_node"]), int(link["to_node"])
        if b not in adjacency[a] or a not in adjacency[b]:
            fail(f"documented proximity link {a}<->{b} is absent")

    print(
        "Pedestrian network OK | "
        f"{len(nodes)} nodes | {edge_count} edges | "
        f"{len(component_sizes)} components | "
        f"largest component {max(component_sizes)} | "
        f"{len(links)} documented proximity links | "
        f"reachable POIs {reachable_by_category}"
    )


if __name__ == "__main__":
    main()
