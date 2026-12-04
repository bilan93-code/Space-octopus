// RunMat 0.7.2 artwork coverage adapter. All polygon geometry uses its native nm kernel.
// Input dialect is intentionally restricted to the affirmative dark-only frozen export.
use runmat_circuit::geom::poly::{area2, capsule_ring, circle_ring, rect_ring, Ring};
use runmat_circuit::geom::{mm, to_mm, Point, Rect};
use std::collections::BTreeMap;
use std::fs::{read_to_string, File};
use std::io::{BufWriter, Write};
use std::path::Path;

const LAYERS: [&str; 6] = ["F", "In1", "In2", "In3", "In4", "B"];
const N: usize = 37;
const LO: f64 = -74.;
const HI: f64 = 74.;

#[derive(Clone, Copy)]
enum Tool {
    Circle(i64),
    Rect(i64, i64),
    Oval(i64, i64),
}
impl Tool {
    fn flash(self, p: Point, tol: i64) -> Ring {
        match self {
            Tool::Circle(d) => circle_ring(p, d / 2, tol),
            Tool::Rect(w, h) => rect_ring(Rect::new(
                Point::new(p.x - w / 2, p.y - h / 2),
                Point::new(p.x + w / 2, p.y + h / 2),
            )),
            Tool::Oval(w, h) => {
                let (dx, dy) = ((w - h).max(0) / 2, (h - w).max(0) / 2);
                capsule_ring(
                    Point::new(p.x - dx, p.y - dy),
                    Point::new(p.x + dx, p.y + dy),
                    w.min(h) / 2,
                    tol,
                )
            }
        }
    }
}

fn position(s: &str) -> (Point, &str) {
    let (x, yd) = s.strip_prefix('X').unwrap().split_once('Y').unwrap();
    let (y, d) = yd.split_once('D').unwrap();
    (Point::new(x.parse().unwrap(), y.parse().unwrap()), d)
}
fn orient(r: &mut Ring, positive: bool) {
    let area = area2(r);
    assert_ne!(area, 0, "degenerate polygon");
    if (area > 0) != positive {
        r.reverse();
    }
}
fn read_gerber(path: &Path) -> String {
    let s = read_to_string(path).unwrap();
    for token in [
        "%FSLAX46Y46*%",
        "%MOMM*%",
        "%LPD*%",
        "%TF.FilePolarity,Positive*%",
        "M02*",
    ] {
        assert!(s.lines().any(|l| l == token), "missing {}", token);
    }
    s
}
fn artwork(path: &Path, tol: i64) -> Vec<Ring> {
    let src = read_gerber(path);
    let mut tools = BTreeMap::new();
    let mut tool = 0;
    let mut out = Vec::new();
    let mut region: Option<Ring> = None;
    let mut p = Point::ORIGIN;
    for s in src.lines() {
        if let Some(a) = s.strip_prefix("%ADD") {
            let (id, vals) = a.strip_suffix("*%").unwrap().split_once(',').unwrap();
            let kind = id.as_bytes()[id.len() - 1];
            let ds: Vec<_> = vals.split('X').map(|v| mm(v.parse().unwrap())).collect();
            let aperture = match (kind, ds.as_slice()) {
                (b'C', [d]) => Tool::Circle(*d),
                (b'R', [w, h]) => Tool::Rect(*w, *h),
                (b'O', [w, h]) => Tool::Oval(*w, *h),
                _ => panic!("aperture {s}"),
            };
            tools.insert(id[..id.len() - 1].parse::<usize>().unwrap(), aperture);
        } else if s == "G36*" {
            assert!(region.replace(Vec::new()).is_none());
        } else if s == "G37*" {
            let mut r = region.take().unwrap();
            assert_eq!(r.first(), r.last());
            r.pop();
            orient(&mut r, true);
            out.push(r);
        } else if let Some(n) = s.strip_prefix('D') {
            tool = n.strip_suffix('*').unwrap().parse().unwrap();
            assert!(tools.contains_key(&tool));
        } else if s.starts_with('X') {
            let (q, op) = position(s);
            if let Some(ref mut r) = region {
                assert!(
                    (r.is_empty() && op == "02*") || (!r.is_empty() && op == "01*"),
                    "region {s}"
                );
                r.push(q);
            } else {
                match op {
                    "02*" => (),
                    "03*" => out.push(tools[&tool].flash(q, tol)),
                    "01*" => {
                        let Tool::Circle(d) = tools[&tool] else {
                            panic!("non-circular line")
                        };
                        out.push(capsule_ring(p, q, d / 2, tol));
                    }
                    _ => panic!("operation {s}"),
                }
            }
            p = q;
        } else {
            assert!(
                s.starts_with("%T")
                    || matches!(
                        s,
                        "%FSLAX46Y46*%" | "%MOMM*%" | "%LPD*%" | "G01*" | "M02*" | ""
                    ),
                "unexpected {s}"
            );
        }
    }
    assert!(region.is_none());
    out
}
fn board_profile(path: &Path) -> Vec<Ring> {
    let src = read_gerber(path);
    let mut rings: Vec<Ring> = Vec::new();
    for s in src.lines().filter(|s| s.starts_with('X')) {
        let (p, d) = position(s);
        if d == "02*" {
            rings.push(vec![p]);
        } else {
            assert_eq!(d, "01*");
            rings.last_mut().unwrap().push(p);
        }
    }
    assert_eq!(rings.len(), 13);
    rings.sort_by_key(|r| std::cmp::Reverse(area2(r).abs()));
    for (i, r) in rings.iter_mut().enumerate() {
        assert_eq!(r.first(), r.last());
        r.pop();
        orient(r, i == 0);
    }
    rings
}
fn drills(path: &Path, tol: i64) -> Vec<Ring> {
    let s = read_to_string(path).unwrap();
    assert!(
        s.contains("METRIC") && s.contains("G90") && s.contains("TF.FileFunction,Plated,1,6,PTH")
    );
    let mut tools = BTreeMap::new();
    let mut active = 0;
    let mut hits = Vec::new();
    for l in s.lines() {
        if let Some(t) = l.strip_prefix('T') {
            if let Some((id, d)) = t.split_once('C') {
                tools.insert(id.parse::<usize>().unwrap(), mm(d.parse().unwrap()));
            } else {
                active = t.parse().unwrap();
            }
        } else if let Some(xy) = l.strip_prefix('X') {
            let (x, y) = xy.split_once('Y').unwrap();
            hits.push(circle_ring(
                Point::mm(x.parse().unwrap(), y.parse().unwrap()),
                tools[&active] / 2,
                tol,
            ));
        } else {
            assert!(
                l.starts_with(';')
                    || matches!(
                        l,
                        "M48" | "FMAT,2" | "METRIC" | "G90" | "%" | "G05" | "M30" | ""
                    ),
                "unrecognized drill {l}"
            );
        }
    }
    hits
}

// Signed contour intersections preserve cut-in antipads and overlap. Horizontal extent
// is integrated continuously between events. Y is midpoint-quadrature with explicit refinement.
#[derive(Clone, Copy)]
struct Crossing {
    x: f64,
    group: usize,
    change: i32,
}
fn events(rows: &mut [Vec<Crossing>], rings: &[Ring], group: usize, dy: f64) {
    for r in rings {
        for (&p, &q) in r.iter().zip(r.iter().cycle().skip(1)) {
            if p.y == q.y {
                continue;
            }
            let (x, y, x2, y2) = (to_mm(p.x), to_mm(p.y), to_mm(q.x), to_mm(q.y));
            let start = (((y.min(y2) - LO) / dy - 0.5).ceil() as i32).max(0) as usize;
            let end =
                ((((y.max(y2) - LO) / dy - 0.5).ceil() as i32).max(0) as usize).min(rows.len());
            assert!(start <= end);
            for (i, row) in rows[start..end].iter_mut().enumerate() {
                let yy = LO + (0.5 + (start + i) as f64) * dy;
                row.push(Crossing {
                    x: x + (yy - y) * (x2 - x) / (y2 - y),
                    group,
                    change: if q.y < p.y { 1 } else { -1 },
                });
            }
        }
    }
}
fn deposit(cells: &mut [f64], iy: usize, mut x: f64, end: f64, dy: f64) {
    assert!(x >= LO && end <= HI);
    while x < end {
        let ix = (((x - LO) / 4.).floor() as usize).min(N - 1);
        let right = end.min(LO + 4. * (ix + 1) as f64);
        assert!(right > x);
        cells[ix * N + iy] += (right - x) * dy;
        x = right;
    }
}
#[derive(Default)]
struct Areas {
    profile: f64,
    board: f64,
    raw: f64,
    net: f64,
}
fn integrate(rows: &mut [Vec<Crossing>], per_cell: usize) -> (Areas, Vec<f64>, Vec<f64>) {
    let dy = 4. / per_cell as f64;
    let mut a = Areas::default();
    let mut board = vec![0.; N * N];
    let mut copper = board.clone();
    for (i, row) in rows.iter_mut().enumerate() {
        row.sort_unstable_by(|a, b| a.x.total_cmp(&b.x));
        let mut w = [0; 3];
        let mut prev = LO;
        for e in row.iter() {
            let area = (e.x - prev) * dy;
            if w[2] > 0 {
                a.raw += area;
            }
            if w[0] > 0 {
                a.profile += area;
                if w[1] == 0 {
                    a.board += area;
                    deposit(&mut board, i / per_cell, prev, e.x, dy);
                    if w[2] > 0 {
                        a.net += area;
                        deposit(&mut copper, i / per_cell, prev, e.x, dy);
                    }
                }
            }
            w[e.group] += e.change;
            prev = e.x;
        }
        assert_eq!(w, [0; 3]);
    }
    assert!((copper.iter().sum::<f64>() - a.net).abs() < 0.00001);
    assert!((board.iter().sum::<f64>() - a.board).abs() < 0.00001);
    for (&c, &b) in copper.iter().zip(&board) {
        assert!(c >= -1e-8 && c <= b + 1e-8 && b <= 16. + 1e-8);
    }
    (a, board, copper)
}
fn main() {
    let args: Vec<_> = std::env::args().skip(1).collect();
    assert_eq!(
        args.len(),
        4,
        "coverage <review-exports> <outdir> <rows-per-4mm> <curve-tolerance-nm>"
    );
    let src = Path::new(&args[0]);
    let out = Path::new(&args[1]);
    let steps = args[2].parse::<usize>().unwrap();
    let tol = args[3].parse::<i64>().unwrap();
    assert!(steps > 0 && tol > 0);
    let dy = 4. / steps as f64;
    let profile = board_profile(&src.join("gerber/controller-Edge_Cuts.gbr"));
    let hits = drills(&src.join("drill/controller-PTH-1-6.drl"), tol);
    let mut baseline = vec![Vec::new(); steps * N];
    events(&mut baseline, &profile, 0, dy);
    events(&mut baseline, &hits, 1, dy);
    let mut layers = Vec::new();
    let mut substrate = vec![];
    let mut summary = BufWriter::new(File::create(out.join("copper-layer-areas.csv")).unwrap());
    writeln!(summary,"layer,foil_um,profile_mm2,board_after_bores_mm2,as_plotted_copper_mm2,physical_copper_mm2,physical_fraction").unwrap();
    for (index, l) in LAYERS.iter().enumerate() {
        let r = artwork(&src.join(format!("gerber/controller-{l}_Cu.gbr")), tol);
        let mut rows = baseline.clone();
        events(&mut rows, &r, 2, dy);
        let (a, board, cells) = integrate(&mut rows, steps);
        let foil = if index == 0 || index == 5 { 70 } else { 35 };
        writeln!(
            summary,
            "{l}_Cu,{foil},{:.9},{:.9},{:.9},{:.9},{:.9}",
            a.profile,
            a.board,
            a.raw,
            a.net,
            a.net / a.board
        )
        .unwrap();
        eprintln!(
            "{l} {} primitives, {} PTH; raw {:.4}, net {:.4}, board {:.4}",
            r.len(),
            hits.len(),
            a.raw,
            a.net,
            a.board
        );
        if substrate.is_empty() {
            substrate = board;
        }
        layers.push(cells);
    }
    let mut file = BufWriter::new(File::create(out.join("copper-grid-4mm.csv")).unwrap());
    writeln!(
        file,
        "x_mm,y_mm,board_area_mm2,F_Cu_mm2,In1_Cu_mm2,In2_Cu_mm2,In3_Cu_mm2,In4_Cu_mm2,B_Cu_mm2"
    )
    .unwrap();
    for n in 0..N * N {
        write!(
            file,
            "{},{},{:.9}",
            4 * (n / N) as i32 - 72,
            4 * (n % N) as i32 - 72,
            substrate[n]
        )
        .unwrap();
        for l in &layers {
            write!(file, ",{:.9}", l[n]).unwrap();
        }
        writeln!(file).unwrap();
    }
}
