// Read previously solved switching study node and branch currents without adding probes.
use runmat_circuit::runtime::{design_and_pool, CompileOptions, Files};
use runmat_circuit_spice::study;
use std::{
    error::Error,
    fs,
    io::{BufWriter, Write},
    path::Path,
};
fn main() -> Result<(), Box<dyn Error>> {
    let a: Vec<_> = std::env::args().skip(1).collect();
    let case = Path::new(&a[0]);
    let id = &a[1];
    let src = fs::read_to_string(case.join("cell.circuit"))?;
    let lib = fs::read_to_string(case.join("cell.lib"))?;
    let files = Files::from([("cell.lib".into(), lib.clone())]);
    let (d, p) = design_and_pool("cell.circuit", &src, &files, &CompileOptions::default())
        .map_err(|e| format!("{e:?}"))?;
    let r = study::run(&d, &p, "switching", &|s| files.get(s).cloned(), None)?;
    let w = r.results["edge"].real().unwrap();
    let v = |name: &str| w.get(&format!("v(xu1.{name})")).unwrap();
    let br = |name: &str| w.get(&format!("i(xu1.{name})")).unwrap();
    let active_high = lib.contains("RGATE GF GHPIN ");
    let cmd = w.get(&format!("v({})", r.deck.node_of["CMD"])).unwrap();
    let (pmax, off) = cmd
        .iter()
        .fold((f64::NEG_INFINITY, f64::INFINITY), |(a, b), &v| {
            (a.max(v), b.min(v))
        });
    let (pk, ps, dk, ds, qp, qs, qd, qds, m) = if active_high {
        (
            "ghpin", "sw", "ghi", "shi", "glpin", "sext", "glo", "sl", "mhi",
        )
    } else {
        (
            "glpin", "sext", "glo", "sl", "ghpin", "sw", "ghi", "shi", "mlo",
        )
    };
    let (pk, ps, dk, ds, qp, qs, qd, qds, m) = (
        v(pk),
        v(ps),
        v(dk),
        v(ds),
        v(qp),
        v(qs),
        v(qd),
        v(qds),
        br(m),
    );
    let (idrv, inq, ina, ic) = (br("lgate"), br("vneg"), br("vnl"), br("llocal"));
    let width: f64 = src.split("width = ").nth(1).ok_or("missing pulse width")?.split(" us").next().unwrap().trim().parse()?;
    let t_f = 0.212 + width;
    let t_r = 0.204;
    let mut crossings = [f64::NAN; 3];
    let mut last_current = 0.;
    let mut vth = 0.;
    let mut v05 = 0.;
    let mut up45 = f64::NAN;
    let mut up90 = f64::NAN;
    let mut pg = f64::NEG_INFINITY;
    let mut ng = f64::NEG_INFINITY;
    let mut pci: f64 = 0.;
    let mut ghi: f64 = 0.;
    let mut qmax=f64::NEG_INFINITY;let mut qmin=f64::INFINITY;
    let mut qpos = 0.;
    let mut qneg = 0.;
    let mut zprev = [0.; 2];
    let mut f = BufWriter::new(fs::File::create(
        Path::new("waveforms").join(format!("{id}.csv")),
    )?);
    writeln!(f,"time_us,HS_pos_draw_A,HS_neg_receive_A,LS_pos_draw_A,LS_neg_receive_A,HS_OUT_to_gate_A,LS_OUT_to_gate_A,HS_gate_to_clamp_A,LS_gate_to_clamp_A,HS_CLAMP_fraction,LS_CLAMP_fraction,HS_gate_pin_V,LS_gate_pin_V,HS_gate_die_V,LS_gate_die_V")?;
    for k in 0..w.x.len() {
        let t = w.x[k] * 1e6;
        let u = ((cmd[k] - off) / (pmax - off)).clamp(0., 1.);
        let pos = u * idrv[k];
        let neg = ina[k] - (1. - u) * idrv[k];
        let (active, quiet) = (
            [pos, neg, idrv[k], 0., 0., pk[k] - ps[k], dk[k] - ds[k]],
            [
                0.,
                inq[k],
                -br("lgh")[k],
                ic[k],
                1.,
                qp[k] - qs[k],
                qd[k] - qds[k],
            ],
        );
        let (h, l) = if active_high {
            (active, quiet)
        } else {
            (quiet, active)
        };
        let vals = [
            t, h[0], h[1], l[0], l[1], h[2], l[2], h[3], l[3], h[4], l[4], h[5], l[5], h[6], l[6],
        ];
        for (j, a) in vals.iter().enumerate() {
            if j > 0 {
                write!(f, ",")?;
            }
            write!(f, "{a:.9}")?;
        }
        writeln!(f)?;
        if t < 0.18 {
            continue;
        }
        let gv = pk[k] - ps[k];
        let die = dk[k] - ds[k];
        let atq = qd[k] - qds[k];
        if t >= t_r && t < t_f {
            if up45.is_nan() && die >= 4.5 {
                up45 = (t - t_r) * 1000.;
            }
            if up90.is_nan() && die >= 0.9 * pmax {
                up90 = (t - t_r) * 1000.;
            }
            ghi = ghi.max(die);
        }
        if t >= t_f {
            for (j, threshold) in [1.50, 1.80, 2.1].iter().enumerate() {
                if gv - off >= *threshold {
                    crossings[j] = (t - t_f) * 1000.;
                }
            }
            if m[k].abs() > 0.05 {
                last_current = (t - t_f) * 1000.;
            }
            if die > 1.2 {
                vth = (t - t_f) * 1000.;
            }
            if die > 0.5 {
                v05 = (t - t_f) * 1000.;
            }
        }
        pg = pg.max(pos).max(0.);
        ng = ng.max(neg.max(inq[k]));
        pci = pci.max(ic[k].abs());
        if k > 0 {
            let dt = (w.x[k] - w.x[k - 1]) * 1e6;
            qpos += 0.5 * dt * (pos + zprev[0]);
            qneg += 0.5 * dt * (neg + zprev[1]);
        }
        zprev = [pos, neg];
        qmax=qmax.max(atq);qmin=qmin.min(atq);
    }
    println!("{id},{},{:.2},{:.2},{:.2},{:.2},{:.2},{:.2},{:.2},{:.2},{:.4},{:.4},{:.4},{:.4},{:.5},{:.5},{:.6},{:.6}",if active_high{"HS"}else{"LS"},crossings[0],crossings[1],crossings[2],last_current,vth,v05,up45,up90,ghi,pg,ng,pci,qpos,qneg,qmax,qmin);
    Ok(())
}
