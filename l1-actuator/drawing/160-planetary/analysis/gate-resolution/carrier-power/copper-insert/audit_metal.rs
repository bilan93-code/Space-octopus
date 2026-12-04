// Independent geometry audit of the mechanical conductor itself, using RunMat's parser,
// zone solver, pad transforms and exact geometric gap primitives. Coordinates in inserts.csv.
use runmat_circuit::{
    board_rules::{BoardGraph, BoardRules},
    geom::{mm, shape::Prim, Point},
    syntax::board::parse_board,
    zone::fill_zones,
};
use std::collections::BTreeSet;
use std::fs;
use std::process::ExitCode;
struct Obstacle {
    net: String,
    id: String,
    layer: usize,
    shape: Prim,
}
fn rectangle(x: f64, y: f64, w: f64, h: f64) -> Prim {
    let corners = [(-w, -h), (w, -h), (w, h), (-w, h)];
    let ring = corners
        .iter()
        .map(|(dx, dy)| Point::new(mm(x + dx / 2.), mm(y + dy / 2.)))
        .collect();
    Prim::polygon(vec![ring])
}
fn layers(name: &str) -> &'static [usize] {
    if name.starts_with("sh") && name.ends_with("core") {
        return &[0, 1, 2, 3, 4, 5];
    }
    if name.starts_with("sh") {
        return &[3, 4, 5];
    }
    if name.ends_with("_4") {
        return &[0, 1, 2, 4, 5];
    }
    if name.ends_with("_5") {
        return &[3];
    }
    &[0, 1, 2]
}
fn main() -> ExitCode {
    let board_path = "power_carrier.circuit.layout";
    let source = fs::read_to_string(board_path).unwrap();
    let mut board = parse_board(board_path, &source).board.unwrap();
    let (mut rules, _) = BoardRules::for_board(&board);
    rules.rebuild(&BoardGraph::new(&board, &[]));
    fill_zones(&mut board, &rules, &[]);
    let name = |n| board.net_name(n).to_owned();
    let mut obstacles = vec![];
    for t in board.tracks.values() {
        for shape in t.prims() {
            obstacles.push(Obstacle {
                net: name(t.net.unwrap()),
                id: format!("track_{}", t.id.0),
                layer: t.layer as usize,
                shape,
            });
        }
    }
    for v in board.vias.values() {
        for l in v.from..=v.to {
            obstacles.push(Obstacle {
                net: name(v.net.unwrap()),
                id: format!("via_{}", v.id.0),
                layer: l as usize,
                shape: Prim::circle(v.at, v.diameter / 2),
            });
        }
    }
    for p in board.all_pads() {
        let reference = &board.footprints[&p.footprint].reference;
        for l in p.layers {
            obstacles.push(Obstacle {
                net: p.net.map(name).unwrap_or_default(),
                id: format!("{}.{}", reference, p.name),
                layer: l as usize,
                shape: p.prim.clone(),
            });
        }
    }
    for z in board.zones.values() {
        for (l, filled) in &z.fill {
            if !filled.polys.is_empty() {
                obstacles.push(Obstacle {
                    net: name(z.net.unwrap()),
                    id: z.name.clone(),
                    layer: *l as usize,
                    shape: Prim::polygon(filled.rings()),
                });
            }
        }
    }
    let mut hole_pairs = 0;
    let mut min_other_drill = f64::MAX;
    let mut accepted_lead_bores = BTreeSet::new();
    let pads = board.all_pads();
    let mut results = String::from(
        "piece,net,min_foreign_gap_mm,nearest_foreign_object,layer_F0_B5,comparisons\n",
    );
    let mut failures = BTreeSet::new();
    let mut comparisons = 0;
    let mut worst = f64::MAX;
    for line in fs::read_to_string("inserts.csv").unwrap().lines().skip(1) {
        let col: Vec<_> = line.split(',').collect();
        let piece = col[0];
        let net = col[1];
        let v: Vec<f64> = col[2..6].iter().map(|s| s.parse().unwrap()).collect();
        let shape = rectangle(v[0], v[1], v[2], v[3]);
        let mut nearest = (f64::MAX, String::new(), 0);
        let mut count = 0;
        for via in board.vias.values() {
            let gap = shape.gap(&Prim::circle(via.at, via.drill / 2)) / 1e6;
            hole_pairs += 1;
            min_other_drill = min_other_drill.min(gap);
            if gap < 0.25 {
                failures.insert(format!(
                    "{piece} through-via {} / {:.4} mm drill clearance",
                    via.id.0, gap
                ));
            }
        }
        for pad in &pads {
            if let Some(drill) = pad.drill {
                let reference = &board.footprints[&pad.footprint].reference;
                if piece.split('_').next() == Some(reference.as_str()) && pad.name == "2" {
                    accepted_lead_bores.insert(reference.clone());
                    continue;
                }
                let gap = shape.gap(&Prim::circle(pad.center, drill / 2)) / 1e6;
                hole_pairs += 1;
                min_other_drill = min_other_drill.min(gap);
                if gap < 0.25 {
                    failures.insert(format!(
                        "{piece} through-pad {reference}.{} / {:.4} mm drill clearance",
                        pad.name, gap
                    ));
                }
            }
        }
        for o in &obstacles {
            if !layers(piece).contains(&o.layer) || o.net == net {
                continue;
            }
            let gap = shape.gap(&o.shape) / 1e6;
            count += 1;
            if gap < nearest.0 {
                nearest = (gap, o.id.clone(), o.layer);
            }
            if gap < 0.249999 {
                failures.insert(format!(
                    "{piece} {net} {} L{} {} / {:.4} mm",
                    o.net, o.layer, o.id, gap
                ));
            }
        }
        comparisons += count;
        worst = worst.min(nearest.0);
        results.push_str(&format!(
            "{piece},{net},{:.6},{},{},{}\n",
            nearest.0, nearest.1, nearest.2, count
        ));
    }
    fs::write("metal-clearances.csv", results).unwrap();
    println!("{} unique cross-net gap findings below 0.250 mm (1 nm numeric tolerance) on {} primitive comparisons, minimum {:.6} mm.",failures.len(),comparisons,worst);
    println!("{hole_pairs} independent drill-to-metal checks, clearance to other drills {:.6} mm, {} aligned Q drain lead bores.", min_other_drill,accepted_lead_bores.len());
    for err in &failures {
        println!("{err}");
    }
    if !failures.is_empty() {
        ExitCode::FAILURE
    } else {
        ExitCode::SUCCESS
    }
}
