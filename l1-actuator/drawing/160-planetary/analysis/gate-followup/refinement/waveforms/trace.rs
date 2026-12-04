// Export unmodified native wave-table nodes without adding electrical probes.
use runmat_circuit::runtime::{design_and_pool, CompileOptions, Files};
use runmat_circuit_spice::study;
use std::{
    env,
    error::Error,
    fs,
    io::{self, Write},
    path::PathBuf,
};
fn main() -> Result<(), Box<dyn Error>> {
    let path = PathBuf::from(env::args().nth(1).ok_or("expected native case directory")?);
    let circuit = fs::read_to_string(path.join("cell.circuit"))?;
    let libraries = Files::from([(
        "cell.lib".to_string(),
        fs::read_to_string(path.join("cell.lib"))?,
    )]);
    let (design, pool) = design_and_pool(
        "cell.circuit",
        &circuit,
        &libraries,
        &CompileOptions::default(),
    )
    .map_err(|e| format!("{:?}", e))?;
    let result = study::run(
        &design,
        &pool,
        "switching",
        &|name| libraries.get(name).cloned(),
        None,
    )?;
    if let Some(reason) = result.stopped {
        return Err(reason.into());
    }
    let wave = result.results["edge"]
        .real()
        .ok_or("expected native transient")?;
    let get = |name: &str| wave.get(name).ok_or_else(|| format!("missing {}", name));
    let (gh, sw, gl, sext) = (
        get("v(xu1.ghpin)")?,
        get("v(xu1.sw)")?,
        get("v(xu1.glpin)")?,
        get("v(xu1.sext)")?,
    );
    let (ghi, shi, glo, sl) = (
        get("v(xu1.ghi)")?,
        get("v(xu1.shi)")?,
        get("v(xu1.glo)")?,
        get("v(xu1.sl)")?,
    );
    let dh = get("v(xu1.dh)")?;
    let clamp = get("i(xu1.llocal)")?;
    let mut buffer = io::BufWriter::new(io::stdout().lock());
    writeln!(buffer,"time_us,quiet_package_VGS_V,quiet_die_VGS_V,active_package_VGS_V,active_die_VGS_V,active_package_VDS_V,quiet_package_VDS_V,local_clamp_A")?;
    for (i, t) in wave.x.iter().enumerate() {
        writeln!(
            buffer,
            "{:.9},{:.8},{:.8},{:.8},{:.8},{:.8},{:.8},{:.8}",
            t * 1e6,
            gh[i] - sw[i],
            ghi[i] - shi[i],
            gl[i] - sext[i],
            glo[i] - sl[i],
            sw[i] - sext[i],
            dh[i] - sw[i],
            clamp[i]
        )?;
    }
    buffer.flush()?;
    Ok(())
}
