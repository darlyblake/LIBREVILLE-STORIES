#!/usr/bin/env python3
"""Validate the generated Libreville pedestrian graph used by Godot AStar2D."""

import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NETWORK = ROOT / "data" / "simulation" / "pedestrian_network.json"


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
    visited = bytearray(len(nodes))
    component_sizes = []
    for start in range(len(nodes)):
        if visited[start]:
            continue
        stack = [start]
        visited[start] = 1
        size = 0
        while stack:
            current = stack.pop()
            size += 1
            for neighbour in adjacency[current]:
                if not visited[neighbour]:
                    visited[neighbour] = 1
                    stack.append(neighbour)
        component_sizes.append(size)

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
        f"{len(links)} documented proximity links"
    )


if __name__ == "__main__":
    main()
