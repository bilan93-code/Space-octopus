// Inspect unaltered RunMat 0.7.2 SPICE wave tables. All case voltages and
// currents come from the native engine, with no added electrical probes.
use runmat_circuit::runtime::{design_and_pool, CompileOptions, Files};
use runmat_circuit_spice::study;
use std::{env, error::Error, fs, path::PathBuf};
const HEADER:&str="id,steps,active_dir,quiet_die_max,quiet_die_min,quiet_pin_max,quiet_pin_min,active_die_max,active_die_min,active_pin_max,active_pin_min,hard_VDS_peak,quiet_VDS_peak,quiet_channel_peak_A,overlap_peak_A,clamp_peak_A,clamp_min_A,hard_on_positive_uJ,hard_off_positive_uJ,quiet_on_positive_uJ,quiet_off_positive_uJ,hard_on_raw_uJ,hard_off_raw_uJ,quiet_on_raw_uJ,quiet_off_raw_uJ,active_steady_A,quiet_freewheel_A,raw_hard_on_positive_uJ,raw_hard_off_positive_uJ,raw_quiet_on_positive_uJ,raw_quiet_off_positive_uJ,gate_4p5_us,gate_6_us,hard_steady_V,shunt_min_A,shunt_max_A,quiet_freewheel_V,clamp_pin_to_VEE_min_V,clamp_pin_to_VEE_max_V";
fn id_forward(vgs: f64, vds: f64, vth: f64) -> f64 {
    let vd = vds.max(0.);
    let ov = (vgs - vth).max(0.);
    if vd < ov {
        465. * vd * (ov - 0.5 * vd)
    } else {
        232.5 * ov * ov
    }
}
fn main() -> Result<(), Box<dyn Error>> {
    let arg = env::args().nth(1).ok_or("case directory or --header")?;
    if arg == "--header" {
        println!("{HEADER}");
        return Ok(());
    }
    let dir = PathBuf::from(&arg);
    let src = fs::read_to_string(dir.join("cell.circuit"))?;
    let lib = fs::read_to_string(dir.join("cell.lib"))?;
    let scalar = |prefix: &str, suffix: &str| -> Result<f64, Box<dyn Error>> {
        let line = lib
            .lines()
            .find(|x| x.starts_with(prefix))
            .ok_or_else(|| prefix.to_string())?;
        let word = line
            .strip_prefix(prefix)
            .unwrap()
            .split_whitespace()
            .next()
            .unwrap()
            .trim_end_matches(suffix);
        Ok(word.parse()?)
    };
    let high = lib.contains("ILOAD SW RET DC");
    let rd = scalar("RHD DH DHINT ", "m")? * 0.001;
    let vt = scalar(".model DMOS NMOS(level=1 vto=", "")?;
    let files = Files::from([("cell.lib".to_string(), lib)]);
    let (d, p) = design_and_pool("cell.circuit", &src, &files, &CompileOptions::default())
        .map_err(|e| format!("{e:?}"))?;
    let result = study::run(&d, &p, "switching", &|n| files.get(n).cloned(), None)?;
    if let Some(reason) = result.stopped {
        return Err(reason.into());
    }
    let w = result.results["edge"].real().ok_or("missing waveform")?;
    let get = |name: &str| {
        w.get(&format!("v(xu1.{name})"))
            .ok_or_else(|| name.to_string())
    };
    let (dh, di, sw, dl, shir, slo, ext, ghi, glo, ghp, glp) = (
        get("dh")?,
        get("dhint")?,
        get("sw")?,
        get("dl")?,
        get("shi")?,
        get("sl")?,
        get("sext")?,
        get("ghi")?,
        get("glo")?,
        get("ghpin")?,
        get("glpin")?,
    );
    let cl = w.get("i(xu1.llocal)");
    let mut hi = [f64::NEG_INFINITY; 8];
    let mut lo = [f64::INFINITY; 8];
    let mut peak = [0f64; 4];
    let mut steady = [0f64; 4];
    let mut count = [0; 2];
    let mut previous = [0f64; 16];
    let mut en = [0f64; 16];
    let mut t45 = None;
    let mut t6 = None;
    let mut trace: Vec<[f64; 11]> = Vec::with_capacity(w.x.len());
    for (i, tsec) in w.x.iter().enumerate() {
        let t = tsec * 1e6;
        let highvals = [
            ghi[i] - shir[i],
            ghp[i] - sw[i],
            dh[i] - sw[i],
            (dh[i] - di[i]) / rd,
            id_forward(ghi[i] - shir[i], di[i] - shir[i], vt),
        ];
        let lowvals = [
            glo[i] - slo[i],
            glp[i] - ext[i],
            sw[i] - ext[i],
            (sw[i] - dl[i]) / rd,
            id_forward(glo[i] - slo[i], dl[i] - slo[i], vt),
        ];
        let (h, q) = if high {
            (highvals, lowvals)
        } else {
            (lowvals, highvals)
        };
        let ic = cl.map(|c| c[i]).unwrap_or(0.);
        let sh = ext[i] / 0.01;
        let a = [q[0], q[1], h[0], h[1], h[2], q[2], ic, sh];
        if t >= 0.18 {
            for j in 0..8 {
                hi[j] = hi[j].max(a[j]);
                lo[j] = lo[j].min(a[j]);
            }
            peak[0] = peak[0].max(q[4]);
            peak[1] = peak[1].max(q[4].min(h[4]));
        }
        if t >= 0.2 && t < 5.2 {
            if t45.is_none() && h[0] >= 4.5 {
                t45 = Some(t - 0.2);
            }
            if t6.is_none() && h[0] >= 6.0 {
                t6 = Some(t - 0.2);
            }
        }
        if (0.04..=0.14).contains(&t) {
            steady[2] += q[2];
            steady[3] += q[3];
            count[1] += 1;
        }
        if (4.8..=5.2).contains(&t) {
            steady[0] += h[2];
            steady[1] += h[3];
            count[0] += 1;
        }
        trace.push([t, h[2], h[3], q[2], q[3], h[0], q[0], h[1], q[1], sh, ic]);
    }
    if let Some(path) = env::var_os("LOCAL_TILE_WAVE_OUT") {
        use std::io::Write;
        let mut writer = std::io::BufWriter::new(fs::File::create(path)?);
        writeln!(writer,"time_us,hard_VDS_V,hard_D_A,quiet_VDS_V,quiet_D_A,hard_die_VGS_V,quiet_die_VGS_V,hard_lead_VGS_V,quiet_lead_VGS_V,low_shunt_A,quiet_clamp_A")?;
        for row in &trace {
            for (n, item) in row.iter().enumerate() {
                if n > 0 {
                    write!(writer, ",")?;
                }
                write!(writer, "{item:.9}")?;
            }
            writeln!(writer)?;
        }
        writer.flush()?;
    }
    assert!(count[0] > 2 && count[1] > 2);
    for j in 0..4 {
        steady[j] /= count[j / 2] as f64;
    }
    // Only remove demonstrably steady channel/diode power. V and I must both
    // remain within the declared steady window with the commanded gate settled.
    // Retain full positive recovery and capacitive power while outside the band.
    let mut prev_time = 0.;
    for (i, a) in trace.iter().enumerate() {
        let [t, hv, hi_, qv, qi, hg, qg, _, _, _, _] = *a;
        let ph = hv * hi_;
        let pq = qv * qi;
        let hard_is_on = (hv - steady[0]).abs() <= 0.015
            && (hi_ - steady[1]).abs() <= 0.020 + 0.01 * steady[1].abs()
            && hg > 4.5;
        let quiet_is_free = (qv - steady[2]).abs() <= 0.025
            && (qi - steady[3]).abs() <= 0.020 + 0.015 * steady[3].abs()
            && qg < 0.5;
        let hard_net = if hard_is_on {
            (ph.max(0.) - (steady[0] * steady[1]).max(0.)).max(0.)
        } else {
            ph.max(0.)
        };
        let quiet_net = if quiet_is_free {
            (pq.max(0.) - (steady[2] * steady[3]).max(0.)).max(0.)
        } else {
            pq.max(0.)
        };
        let mut val = [0f64; 16];
        let hh = if t < 5.2 { 0 } else { 1 };
        val[hh] = hard_net;
        val[2 + hh] = quiet_net;
        val[4 + hh] = ph;
        val[6 + hh] = pq;
        val[8 + hh] = ph.max(0.);
        val[10 + hh] = pq.max(0.);
        if i > 0 {
            let dt = t - prev_time;
            for j in 0..12 {
                en[j] += dt * (val[j] + previous[j]) / 2.;
            }
        }
        prev_time = t;
        previous = val;
    }
    let mut chip_min = f64::INFINITY;
    let mut chip_max = f64::NEG_INFINITY;
    if let (Some(pin7), Some(pin8)) = (w.get("v(xu1.clpin7)"), w.get("v(xu1.clpin8)")) {
        for (i, t) in w.x.iter().enumerate() {
            if *t > 0.18e-6 {
                let delta = pin7[i] - pin8[i];
                chip_min = chip_min.min(delta);
                chip_max = chip_max.max(delta);
            }
        }
    } else {
        chip_min = 0.;
        chip_max = 0.;
    }
    let mut row = vec![
        hi[0], lo[0], hi[1], lo[1], hi[2], lo[2], hi[3], lo[3], hi[4], hi[5], peak[0], peak[1],
        hi[6], lo[6],
    ];
    row.extend_from_slice(&en[0..8]);
    row.extend_from_slice(&[steady[1], steady[3]]);
    row.extend_from_slice(&en[8..12]);
    row.extend_from_slice(&[
        t45.unwrap_or(f64::NAN),
        t6.unwrap_or(f64::NAN),
        steady[0],
        lo[7],
        hi[7],
        steady[2],
    ]);
    row.extend_from_slice(&[chip_min, chip_max]);
    print!(
        "{},{},{}",
        dir.file_name().unwrap().to_string_lossy(),
        w.x.len(),
        if high { 1 } else { 0 }
    );
    for v in row {
        print!(",{v:.10}")
    }
    println!();
    Ok(())
}
