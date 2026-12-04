// Read completed native waveforms. The circuit, model library, solver options,
// original measurement ports and time stepping are left exactly as supplied.
use runmat_circuit::runtime::{design_and_pool, CompileOptions, Files};
use runmat_circuit_spice::study;
use std::error::Error;
use std::fs;
use std::path::Path;
const START: f64 = 0.18e-6;
const STOP: f64 = 9.8e-6;
const HEADER: &str = "id,steps,pin_off_max_V,pin_off_min_V,pin_on_min_V,pin_on_max_V,quiet_drain_max_V,quiet_drain_min_V,clamp_max_A,clamp_min_A,off_max_V,off_min_V,active_die_max_V,active_die_min_V,active_Vds_peak_V,terminal_uJ,shunt_peak_A,csa_peak_V,settled_gate_V,sampled_csa_V,positive_quiet_channel_peak_A";
type Result<T> = std::result::Result<T, Box<dyn Error>>;
#[derive(Default)]
struct Range {
    min: f64,
    max: f64,
    valid: bool,
}
impl Range {
    fn add(&mut self, v: f64) {
        assert!(v.is_finite());
        if self.valid {
            self.min = self.min.min(v);
            self.max = self.max.max(v);
        } else {
            self.min = v;
            self.max = v;
            self.valid = true;
        }
    }
}

fn run(path: &Path) -> Result<()> {
    let source = fs::read_to_string(path.join("cell.circuit"))?;
    let lib = fs::read_to_string(path.join("cell.lib"))?;
    let files = Files::from([("cell.lib".into(), lib.clone())]);
    let (design, pool) =
        design_and_pool("cell.circuit", &source, &files, &CompileOptions::default())
            .map_err(|d| format!("circuit compile {d:?}"))?;
    let result = study::run(
        &design,
        &pool,
        "switching",
        &|name| files.get(name).cloned(),
        None,
    )?;
    if let Some(reason) = result.stopped {
        return Err(reason.into());
    }
    let wave = result.results["edge"].real().ok_or("missing transient")?;
    let get = |name: &str| {
        wave.get(name)
            .ok_or_else(|| format!("{} missing from {:?}", name, wave.names))
    };
    let volt = |name: &str| get(&format!("v(xu1.{})", name));
    let gh = volt("ghpin")?;
    let sw = volt("sw")?;
    let gl = volt("glpin")?;
    let sext = volt("sext")?;
    let dh = volt("dh")?;
    let ghi = volt("ghi")?;
    let shi = volt("shi")?;
    let dhint = volt("dhint")?;
    let clamp = wave.get("i(xu1.llocal)");
    let local_line = lib.lines().find(|line| line.starts_with("RLOCAL "));
    let observed_clamp = local_line
        .map(|l| -> Result<_> {
            let mut words = l.split_whitespace();
            if words.next() != Some("RLOCAL")
                || words.next() != Some("GHPIN")
                || words.next() != Some("CCLAMP")
            {
                return Err("unexpected local clamp".into());
            }
            let ohms = words
                .next()
                .ok_or("clamp lacks resistance")?
                .parse::<f64>()?;
            Ok((volt("cclamp")?, ohms))
        })
        .transpose()?;
    assert_eq!(clamp.is_some(), observed_clamp.is_some());
    // Forward channel current from the unchanged NMOS model and its simultaneous
    // intrinsic voltages. Excludes explicitly parallel body diode and capacitances.
    if !lib.contains("MHI DHINT GHI SHI SHI DMOS L=1u W=1u") {
        return Err("unsupported quiet MOSFET terminals or W/L".into());
    }
    let model = lib
        .lines()
        .find(|line| line.starts_with(".model DMOS NMOS("))
        .ok_or("missing DMOS")?;
    let threshold = model
        .strip_prefix(".model DMOS NMOS(level=1 vto=")
        .and_then(|value| value.strip_suffix(" kp=465 lambda=0)"))
        .ok_or("unsupported channel model or coefficients")?
        .parse::<f64>()?;
    let mut ranges: [Range; 5] = std::array::from_fn(|_| Range::default());
    let last = *wave.x.last().ok_or("empty time axis")?;
    if (last - STOP).abs() > 1e-14 {
        return Err(format!("incomplete transient: {last}").into());
    }
    let mut clamp_kcl: f64 = 0.;
    for (k, time) in wave.x.iter().enumerate() {
        if *time < START || *time > STOP {
            continue;
        }
        ranges[0].add(gh[k] - sw[k]);
        ranges[1].add(gl[k] - sext[k]);
        ranges[2].add(dh[k] - sw[k]);
        if let (Some(branch), Some((c, ohms))) = (clamp, observed_clamp) {
            let ic = branch[k];
            ranges[3].add(ic);
            clamp_kcl = clamp_kcl.max((ic - (gh[k] - c[k]) / ohms).abs());
        }
        let vds = (dhint[k] - shi[k]).max(0.);
        let ov = (ghi[k] - shi[k] - threshold).max(0.);
        let ids = if vds < ov {
            465. * vds * (ov - 0.5 * vds)
        } else {
            0.5 * 465. * ov * ov
        };
        ranges[4].add(ids);
    }
    assert!(
        clamp_kcl < 1e-5,
        "local clamp current disagrees with resistor current by {clamp_kcl} A"
    );
    let measure = |name: &str| -> Result<f64> {
        result
            .measures
            .get(name)
            .and_then(|m| m.value)
            .ok_or_else(|| format!("missing CLI measure {name}").into())
    };
    let mut row = vec![
        ranges[0].max,
        ranges[0].min,
        ranges[1].min,
        ranges[1].max,
        ranges[2].max,
        ranges[2].min,
    ];
    if ranges[3].valid {
        row.extend([ranges[3].max, ranges[3].min]);
    } else {
        row.extend([f64::NAN, f64::NAN]);
    }
    for key in [
        "offgate_max",
        "offgate_min",
        "lowgate_max",
        "lowgate_min",
        "drain_peak",
    ] {
        row.push(measure(key)?);
    }
    row.extend([
        9.8 * measure("avg_terminal_power")?,
        100. * measure("rawpeak")?,
        measure("csa_peak")?,
        measure("on_gate")?,
        measure("sampled_csa")?,
        ranges[4].max,
    ]);
    print!(
        "{},{}",
        path.file_name().unwrap().to_string_lossy(),
        wave.x.len()
    );
    for x in row {
        print!(",{x:.12}");
    }
    println!();
    Ok(())
}
fn main() -> Result<()> {
    let arg = std::env::args()
        .nth(1)
        .ok_or("supply a case directory or --header")?;
    if arg == "--header" {
        println!("{HEADER}");
    } else {
        run(Path::new(&arg))?;
    }
    Ok(())
}
