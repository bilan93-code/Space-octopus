// Additional readback of a finalized event schedule. No new SPICE stamps.
use runmat_circuit::runtime::{design_and_pool, CompileOptions, Files};
use runmat_circuit_spice::study;
use std::{
    error::Error,
    fs,
    io::{BufWriter, Write},
    path::Path,
};
fn main() -> Result<(), Box<dyn Error>> {
    let id = std::env::args().nth(1).ok_or("case ID")?;
    let dir = Path::new("cases").join(&id);
    let src = fs::read_to_string(dir.join("cell.circuit"))?;
    let lib = fs::read_to_string(dir.join("cell.lib"))?;
    let files = Files::from([("cell.lib".into(), lib)]);
    let (d, p) = design_and_pool("cell.circuit", &src, &files, &CompileOptions::default())
        .map_err(|e| format!("{e:?}"))?;
    let r = study::run(&d, &p, "switching", &|s| files.get(s).cloned(), None)?;
    let w = r.results["edge"].real().unwrap();
    let v = |name: &str| w.get(&format!("v(xu1.{name})")).unwrap();
    let i = |name: &str| w.get(&format!("i(xu1.{name})")).unwrap();
    let (cmdh, cmdl, hs, ls, hn, ln, hi, lo, gp, gq) = (
        v("chigh"),
        v("clow"),
        v("sw"),
        v("sext"),
        v("neg"),
        v("nlow"),
        v("csh"),
        v("csl"),
        v("ghpin"),
        v("glpin"),
    );
    let (gh, gl, sh, sl) = (v("ghi"), v("glo"), v("shi"), v("sl"));
    let (hg, lg, hcl, lcl, hrail, lrail) = (
        i("lgh"),
        i("lgate"),
        i("lclh"),
        i("lcll"),
        i("vneg"),
        i("vnl"),
    );
    let pset = cmdh
        .iter()
        .chain(cmdl.iter())
        .copied()
        .fold(f64::NEG_INFINITY, f64::max);
    let mut f: Box<dyn Write> = if std::env::var_os("RUNMAT_SUMMARY_ONLY").is_some(){Box::new(std::io::sink())}else{Box::new(BufWriter::new(fs::File::create(Path::new("waveforms").join(format!("{id}.csv")))?))};
    writeln!(f,"time_us,HS_pos_draw_A,HS_neg_receive_A,LS_pos_draw_A,LS_neg_receive_A,HS_OUT_to_gate_A,LS_OUT_to_gate_A,HS_gate_to_clamp_A,LS_gate_to_clamp_A,HS_CLAMP_fraction,LS_CLAMP_fraction,HS_gate_pin_V,LS_gate_pin_V,HS_gate_die_V,LS_gate_die_V,HS_CLAMP_minus_VEE_V,LS_CLAMP_minus_VEE_V,HS_CLAMP_minus_VCC_V,LS_CLAMP_minus_VCC_V")?;
    let mut extrema=[f64::INFINITY,f64::NEG_INFINITY,f64::INFINITY,f64::NEG_INFINITY,f64::INFINITY,f64::NEG_INFINITY,f64::INFINITY,f64::NEG_INFINITY];
    for k in 0..w.x.len() {
        let vh = hn[k] - hs[k];
        let vl = ln[k] - ls[k];
        let uh = ((cmdh[k] - vh) / (pset - vh)).clamp(0., 1.);
        let ul = ((cmdl[k] - vl) / (pset - vl)).clamp(0., 1.);
        let hdrive = -hg[k];
        let ldrive = lg[k];
        let vals = [
            w.x[k] * 1e6,
            uh * hdrive,
            hrail[k] - (1. - uh) * hdrive,
            ul * ldrive,
            lrail[k] - (1. - ul) * ldrive,
            hdrive,
            ldrive,
            hcl[k],
            lcl[k],
            hi[k],
            lo[k],
            gp[k] - hs[k],
            gq[k] - ls[k],
            gh[k] - sh[k],
            gl[k] - sl[k],
            v("clh")[k]-hn[k],v("cll")[k]-ln[k],v("clh")[k]-hs[k]-pset,v("cll")[k]-ls[k]-pset,
        ];
        let lower = vals[15].min(vals[16]); let upper=vals[17].max(vals[18]);
        let outlo=(v("hcommand")[k]-hn[k]).min(v("out")[k]-ln[k]);
        let outhi=(v("hcommand")[k]-hs[k]-pset).max(v("out")[k]-ls[k]-pset);
        extrema[0]=extrema[0].min(lower);extrema[1]=extrema[1].max(upper);
        extrema[2]=extrema[2].min(outlo);extrema[3]=extrema[3].max(outhi);
        extrema[4]=extrema[4].min(vals[1].min(vals[3]));extrema[5]=extrema[5].max(vals[1].max(vals[3]));
        extrema[6]=extrema[6].min(vals[2].min(vals[4]));extrema[7]=extrema[7].max(vals[2].max(vals[4]));
        for (j, a) in vals.iter().enumerate() {
            if j > 0 {
                write!(f, ",")?;
            }
            write!(f, "{a:.9}")?;
        }
        writeln!(f)?;
    }
    print!("{id}");for e in extrema {print!(",{e:.9}");}println!();
    Ok(())
}
