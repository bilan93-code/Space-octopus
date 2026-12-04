// Two-channel RunMat SPICE study. Re-solve the same electrical circuit until the
// turn-off clamp commands match the modeled package-gate threshold crossings.
use runmat_circuit::runtime::{design_and_pool, CompileOptions, Files};
use runmat_circuit_spice::study;
use std::{error::Error, fs, path::Path};
type Res<T> = Result<T, Box<dyn Error>>;
const END: f64 = 20500.;
const RAMP: f64 = 8.;
const CLAMP_RAMP: f64 = 8.;
struct Case {
    id: String,
    p: Vec<f64>,
    mode: String,
}
struct Window {
    on: f64,
    off: f64,
}
struct Results {
    ch: [f64; 2],
    cross: [f64; 2],
    line: String,
}
fn pwl(events: &[(f64, f64)]) -> String {
    let mut s = String::from("PWL(");
    for &(t, v) in events {
        s.push_str(&format!("{t:.6}n {v:.6} "));
    }
    s.push(')');
    s
}
fn cmds(wins: &[Window], lo: f64, hi: f64) -> String {
    let mut ev = vec![(0., if wins.first().is_some_and(|w| w.on < 0.) { hi } else { lo })];
    for w in wins {
        if w.on >= 0. { ev.extend([(w.on, lo),(w.on+RAMP,hi)]); }
        ev.extend([(w.off,hi),(w.off+RAMP,lo)]);
    }
    pwl(&ev)
}
fn gate(wins: &[Window], engages: &[f64], lag: f64, mode: &str) -> String {
    if mode=="stuck" || mode.ends_with("_stuck") {
        return "DC 1".into();
    }
    if mode=="open" || mode.ends_with("_open") {
        return "DC 0".into();
    }
    let mut ev = vec![(0., if wins.first().is_some_and(|w| w.on < 0.) { 0. } else { 1. })];
    for (n, w) in wins.iter().enumerate() {
        let release = w.on + lag;
        if w.on >= 0. { ev.extend([(release, 1.), (release + CLAMP_RAMP, 0.)]); }
        let engage = engages[n];
        if w.off < END && engage < END {
            ev.extend([(engage, 0.), (engage + CLAMP_RAMP, 1.)]);
        }
    }
    pwl(&ev)
}
fn replace(s: &mut String, a: &str, b: &str) {
    assert_eq!(s.matches(a).count(), 1, "template token {a}");
    *s = s.replace(a, b);
}
fn runner(case: &Case, seed: [f64; 2], last: bool, root: &Path) -> Res<Results> {
    let p = &case.p;
    let (
        load,
        bus,
        high,
        neg,
        ron,
        roff,
        lbus,
        ls,
        lg,
        cgd,
        rc,
        lc,
        th,
        eng,
        release,
        gap,
        pon,
        poff,
        dt,
        rup,
    ) = (
        p[0], p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8], p[9], p[10], p[11], p[12], p[13],
        p[14], p[15], p[16], p[17], p[18], p[19],
    );
    let offonly = case.mode == "off";
    let kill = case.mode == "kill";
    let kill_low = case.mode == "kill_low";
    let hot_h = case.mode.starts_with("hot_h");
    let hot_l = case.mode.starts_with("hot_l");
    let hot = hot_h || hot_l;
    let initial = || vec![Window{on:-1., off:200.+poff}];
    let incoming = || vec![Window{on:200.+gap+pon, off:30000.}];
    let hi: Vec<Window> = if hot_h {initial()} else if hot_l {incoming()} else if offonly {
        vec![]
    } else if kill {
        vec![Window {
            on: 200. + pon,
            off: 4000. + poff,
        }]
    } else if kill_low {
        vec![Window {
            on: 200. + pon,
            off: 7000. + poff,
        }]
    } else {
        vec![
            Window {
                on: 200. + pon,
                off: 7000. + poff,
            },
            Window {
                on: 15000. + gap + pon,
                off: 22000. + poff,
            },
        ]
    };
    let lo: Vec<Window> = if hot_l {initial()} else if hot_h {incoming()} else if offonly || kill {
        vec![]
    } else {
        vec![Window {
            on: 7000. + gap + pon,
            off: if kill_low {
                12000. + poff
            } else {
                15000. + poff
            },
        }]
    };
    let mut lib = fs::read_to_string("template.lib")?;
    for (a,b) in [("ILOAD BUS SW DC 11.432",format!("ILOAD BUS SW DC {load}")),("LBUS BPRE DH 65n",format!("LBUS BPRE DH {lbus}n")),("LSH SHI SW 8n",format!("LSH SHI SW {ls}n")),("LSL SL SEXT 8n",format!("LSL SL SEXT {ls}n")),("CGDH GHI DHINT 1.5n",format!("CGDH GHI DHINT {cgd}n")),("CGDL GLO DL 1.5n",format!("CGDL GLO DL {cgd}n")),("RHON GHPIN HOUT 180",format!("RHON GHPIN HOUT {ron}")),("RGATE GF GLPIN 180",format!("RGATE GF GLPIN {ron}")),("RHFAST HF HOUT 10",format!("RHFAST HF HOUT {roff}")),("RFAST DFAST GF 10",format!("RFAST DFAST GF {roff}")),("VNEG NEG SW -1.5",format!("VNEG NEG SW -{neg}")),("VNL NLOW SEXT -1.5",format!("VNL NLOW SEXT -{neg}")),("RDRV HOUT GHLEAD 1",String::from("* Main driver output resistance modeled by BPUSH.")),("EHDRV HCOMMAND SW CMDH RET 1",format!("BHDRV SW HCOMMAND I={{limit(max(V(CHIGH,RET)-V(HCOMMAND,SW),0)/{rup}-max(V(HCOMMAND,SW)-V(CHIGH,RET),0)/0.26,-5,5)}}\nRHWEAK HCOMMAND SW 10meg")),("LGH GHLEAD HCOMMAND 65n",format!("LGH HOUT HCOMMAND {lg}n")),("LGATE OUT GF 65n",format!("LGATE OUT GF {lg}n")),("BOUT SEXT OUT I={limit((V(CMD,RET)-V(OUT,SEXT))/1,-6,4)}",format!("BOUT SEXT OUT I={{limit(max(V(CLOW,RET)-V(OUT,SEXT),0)/{rup}-max(V(OUT,SEXT)-V(CLOW,RET),0)/0.26,-5,5)}}"))]{replace(&mut lib,a,&b);}
    // A gate-driver output connected HIGH sinks any returning transient through
    // its high-state impedance. Its control state selects the output device.
    for (line, cmd, out, ret) in [
        ("BHDRV", "CHIGH", "HCOMMAND", "SW"),
        ("BOUT", "CLOW", "OUT", "SEXT"),
    ] {
        let old = lib
            .lines()
            .find(|l| l.starts_with(&format!("{line} ")))
            .unwrap()
            .to_string();
        let span = high + neg;
        let u = format!("limit((V({cmd},RET)+{neg})/{span},0,1)");
        let model=format!("{line} {ret} {out} I={{limit((V({cmd},RET)-V({out},{ret}))*(1/0.26+({u})*(1/{rup}-1/0.26)),-5,5)}}");
        replace(&mut lib, &old, &model);
    }
    let external = case.p.get(21).copied().unwrap_or(0.);
    let cgs_factor = case.p.get(22).copied().unwrap_or(1.);
    let tt = case.p.get(23).copied().unwrap_or(8.);
    if external > 0. {
        replace(
            &mut lib,
            "CADDH GHPIN SW 1f",
            &format!("REXH GHPIN EXH .10\nLEXH EXH EXHC .65n\nCADDH EXHC SW {external}n"),
        );
        replace(
            &mut lib,
            "CADDL GLPIN SEXT 1f",
            &format!("REXL GLPIN EXL .10\nLEXL EXL EXLC .65n\nCADDL EXLC SEXT {external}n"),
        );
    }
    lib = lib
        .replace("11.07n", &format!("{}n", 11.07 * cgs_factor))
        .replace("tt=8n", &format!("tt={tt}n"));
    if hot {
       lib=lib.replace(".10\nLEXH EXH EXHC .65n",".07\nLEXH EXH EXHC 2n").replace(".10\nLEXL EXL EXLC .65n",".07\nLEXL EXL EXLC 2n");
       lib=lib.replace("RGIH GHI GHPIN 2.1","RGIH GHI GHPIN 2.73").replace("RGIL GLPIN GLO 2.1","RGIL GLPIN GLO 2.73")
          .replace("3.65m","5.84m").replace("vto=1.65","vto=1.2").replace("cjo=120p","cjo=350p")
          .replace("LNC NCL GLPIN 2n","LNC NCL GLPIN 5n").replace("LHC HCL GHPIN 2n","LHC HCL GHPIN 5n");
    }
    let end = lib.find("* Ideal differential monitors,").unwrap();
    let m = lib.find(".model DMOS NMOS").unwrap();
    lib=lib[..end].to_owned()+"EGS VGSLO RET GLO SL 1\nEH VGSHI RET GHI SHI 1\nES VSH RET SEXT RET 1\nRZEROA CSA RET 1\nRZEROB POWER RET 1\n"+&lib[m..];
    let mut add = format!(
        "VCHIGH CHIGH RET {}\nVCLOW CLOW RET {}\n",
        cmds(&hi, -neg, high),
        cmds(&lo, -neg, high)
    );
    let hs = gate(&hi, &[seed[0], 23000.], release, &case.mode);
    let ls = gate(&lo, &[seed[1]], release, &case.mode);
    for (tag, g, n, control) in [("H", "GHPIN", "NEG", hs), ("L", "GLPIN", "NLOW", ls)] {
        let cp = case.p.get(20).copied().unwrap_or(100.);
        let r_switch = rc - 0.08;
        add.push_str(&format!("VC{tag} CS{tag} RET {control}\nLCL{tag} {g} CX{tag} {lc}n\nRTRACE{tag} CX{tag} CL{tag} .08\nBCL{tag} CL{tag} {n} I={{V(CL{tag},{n})*(1e-8+limit(V(CS{tag},RET),0,1)/{r_switch})}}\nCIC{tag} CL{tag} {n} {cp}p\n"));
    }

    if let Some(c8) = case.p.get(24).filter(|v| **v > 0.) {
       let lead_nh=case.p[25];
       for (tag,vee) in [("H","NEG"),("L","NLOW")] {
           add.push_str(&format!("RC8{tag} CL{tag} XC8{tag} .07\nLC8{tag} XC8{tag} Y8{tag} {lead_nh}n\nCC8{tag} Y8{tag} {vee} {c8}p\n"));
       }
       lib=lib.replace(".07\nLEXH EXH EXHC 2n", ".15\nLEXH EXH EXHC 8n").replace(".07\nLEXL EXL EXLC 2n", ".15\nLEXL EXL EXLC 8n");
    }
    replace(&mut lib, ".ends switchcell", &(add + ".ends switchcell"));
    let mut src =
        fs::read_to_string("template.circuit")?.replace("dc = 54 V", &format!("dc = {bus} V"));
    src+=&format!("        source LOW = {{ p = net.CMD, dc = 0 V }}\n        source HIGH = {{ p = net.CMDH, dc = 0 V }}\n        analysis edge = tran {{ stop = 20.5 us, step = {dt} ns, max_step = {dt} ns }}\n        probe = [net.VGSHI,net.VGSLO,net.VSH]\n    }}\n}}\n");
    if hot {
       src=src.replace("stop = 20.5 us",if gap>2400. {"stop = 6.1 us"} else {"stop = 5.2 us"});
       if hot_h { src=src.replace("simulation switching {","simulation switching {\n        option itl1 = 300\n        option itl4 = 100\n        option method = gear\n        option abstol = 1e-8\n        option vntol = 0.00001\n        option rshunt = 1e8"); }
    }
    lib = format!(".options method=gear\n{lib}");
    if let Ok(test)=std::env::var("CLAMP_OPTIONS"){
      lib=lib.replace(".options method=gear",&format!(".options {test}"));
    }
    if let Ok(mode)=std::env::var("CLAMP_LINEAR") {
       for (name,cmd,out,ret,extra) in [("BHDRV","CHIGH","HCOMMAND","SW","H"),("BOUT","CLOW","OUT","SEXT","L")]{
          let old=lib.lines().find(|l|l.starts_with(&format!("{name} "))).unwrap().to_string();
          replace(&mut lib,&old,&format!("EDRV{extra} DRV{extra} {ret} {cmd} RET 1\nRDRV{extra} DRV{extra} {out} 0.26"));
       }
       replace(&mut lib,&format!("RHON GHPIN HOUT {ron}"),&format!("RHON GHPIN HOUT {}",ron+rup-0.26));
       replace(&mut lib,&format!("RGATE GF GLPIN {ron}"),&format!("RGATE GF GLPIN {}",ron+rup-0.26));
       if mode.contains("switch"){
          for (tag,n) in [("H","NEG"),("L","NLOW")]{
             let old=lib.lines().find(|l|l.starts_with(&format!("BCL{tag} "))).unwrap().to_string();
             replace(&mut lib,&old,&format!("SCL{tag} CL{tag} {n} CS{tag} RET CLMOD"));
          }
          replace(&mut lib,".ends switchcell",&format!(".model CLMOD SW(ron={} roff=100meg vt=0.5 vh=.01)\n.ends switchcell",rc-0.08));
       }
       if mode.contains("noesl"){
          for (line,node) in [("LEXH EXH EXHC .65n","REH EXH EXHC .001"),("LEXL EXL EXLC .65n","REL EXL EXLC .001")] {lib=lib.replace(line,node);}
       }
    }
    let files = Files::from([("cell.lib".into(), lib.clone())]);
    let (design, pool) = design_and_pool("cell.circuit", &src, &files, &CompileOptions::default())
        .map_err(|d| format!("{d:?}"))?;
    let result = study::run(
        &design,
        &pool,
        "switching",
        &|name| files.get(name).cloned(),
        None,
    )?;
    if last {
        fs::write(root.join("cell.circuit"), src)?;
        fs::write(root.join("cell.lib"), lib)?;
    }
    let w = result.results["edge"].real().unwrap();
    let node = |n: &str| w.get(&format!("v(xu1.{n})")).unwrap();
    let br = |n: &str| w.get(&format!("i(xu1.{n})")).unwrap();
    let (gh, gl, sw, ss, ghi, shi, glo, sl, dh, dhint, dl) = (
        node("ghpin"),
        node("glpin"),
        node("sw"),
        node("sext"),
        node("ghi"),
        node("shi"),
        node("glo"),
        node("sl"),
        node("dh"),
        node("dhint"),
        node("dl"),
    );
    let (ch, cl, ih, il, osh, osl) = (
        node("csh"),
        node("csl"),
        br("lclh"),
        br("lcll"),
        node("chigh"),
        node("clow"),
    );
    let hsense = node("clh");
    let lsense = node("cll");
    let hn = node("neg");
    let ln = node("nlow");

    let mut upper_lead: f64 = -100.;
    let mut clamp_at_cross = [f64::NAN; 2];
    let idh = br("dhi");
    let idl = br("dlo");
    let imh = br("mhi");
    let iml = br("mlo");
    let mut diode = [0.; 2];
    let mut prevdiode = [0.; 2];
    let mut rise45 = [f64::NAN; 3];
    let mut rise90 = [f64::NAN; 3];
    let mut q_after = f64::NEG_INFINITY;
    let mut cross = [f64::NAN; 2];
    let mut settle = [f64::NAN; 2];
    let mut quiet_die = f64::NEG_INFINITY;
    let mut quiet_pin = f64::NEG_INFINITY;
    let mut qmin = f64::INFINITY;
    let mut vdsmax: f64 = 0.;
    let mut clampcur: f64 = 0.;
    let mut conflict: f64 = 0.;
    let mut overlap: f64 = 0.;
    let mut fully_on = f64::NEG_INFINITY;
    let mut on_loss = 0.;
    let mut prevpower = 0.;
    let mut shut = f64::NAN;
    let mut shutdown165 = f64::NAN;
    let mut shutdown_cur = f64::NAN;
    let mut i_before = f64::NAN;
    for k in 1..w.x.len() {
        let t = w.x[k] * 1e9;
        let prev = w.x[k - 1] * 1e9;
        let dt = t - prev;
        let hi_pin = gh[k] - sw[k];
        let lo_pin = gl[k] - ss[k];
        let hi_die = ghi[k] - shi[k];
        let lo_die = glo[k] - sl[k];
        let hterm = dh[k] - sw[k];
        let lterm = sw[k] - ss[k];
        let h_on = osh[k] > (high - neg) / 2.;
        let l_on = osl[k] > (high - neg) / 2.;
        let hp = idh[k] * (shi[k] - dhint[k]);
        let lp = idl[k] * (sl[k] - dl[k]);
        if hi.len() == 2 && lo.len() == 1 {
            for (ix, w0, w1) in [(0, &hi[0], &lo[0]), (1, &lo[0], &hi[1])] {
                let start = w0.off + RAMP / 2.;
                let finish = w1.on + RAMP / 2.;
                let a = prev.max(start);
                let b = t.min(finish);
                if b > a && dt > 0. {
                    let pa = prevdiode[0] + prevdiode[1];
                    let pb = hp + lp;
                    diode[ix] += (b - a) * (pa + (pb - pa) * ((a + b) * 0.5 - prev) / dt) / 1000.;
                }
            }
            for (ix, win, vd) in [
                (0, &hi[0], hi_die),
                (1, &lo[0], lo_die),
                (2, &hi[1], hi_die),
            ] {
                if t > win.on && t < win.off {
                    if vd >= 4.5 && rise45[ix].is_nan() {
                        rise45[ix] = t - win.on;
                    }
                    if vd >= 0.9 * high && rise90[ix].is_nan() {
                        rise90[ix] = t - win.on;
                    }
                }
            }
        }
        if hot {
           let (out,inc,vg,i,quiet,active) = if hot_h {(&hi[0],&lo[0],lo_die,imh[k].abs(),hi_die,lo_die)} else {(&lo[0],&hi[0],hi_die,iml[k].abs(),lo_die,hi_die)};
           let age=t-inc.on;
           if age>0. && vg>=4.5 && rise45[0].is_nan(){rise45[0]=age;}
           if age>0. && vg>=0.9*high && rise90[0].is_nan(){rise90[0]=age;}
           if t>=out.off && t<inc.on && i>0.05 {shutdown_cur=t-out.off;}
           if t>=out.off && t<inc.on && quiet>0.5 {shut=t-out.off;}
           if t>=inc.on && active>=1.2 {q_after=q_after.max(quiet);}
           let a=prev.max(out.off+RAMP/2.);let b=t.min(inc.on+RAMP/2.);
           if b>a && dt>0.{let pa=prevdiode[0]+prevdiode[1];diode[0]+=(b-a)*(pa+(hp+lp-pa)*((a+b)*0.5-prev)/dt)/1000.;}
        }
        prevdiode = [hp, lp];
        if h_on && !l_on && hi_die > 1.65 {
            q_after = q_after.max(lo_die);
        }
        if l_on && !h_on && lo_die > 1.65 {
            q_after = q_after.max(hi_die);
        }
        for (i, pin, prevpin, wins) in [
            (
                0,
                hsense[k] - hn[k] - neg,
                hsense[k - 1] - hn[k - 1] - neg,
                &hi,
            ),
            (
                1,
                lsense[k] - ln[k] - neg,
                lsense[k - 1] - ln[k - 1] - neg,
                &lo,
            ),
        ] {
            if let Some(win) = wins.first() {
                if t >= win.off && cross[i].is_nan() && pin + neg <= th {
                    clamp_at_cross[i] = if i == 0 { ch[k] } else { cl[k] };
                    let target = th - neg;
                    cross[i] = if prevpin > target && pin != prevpin {
                        (prev + dt * (prevpin - target) / (prevpin - pin)).max(win.off)
                    } else {
                        t.max(win.off)
                    };
                }
            }
        }
        if k > 1 && t > 120. {
            upper_lead = upper_lead.max((hsense[k] - sw[k] - high).max(lsense[k] - ss[k] - high));
            if h_on && !l_on {
                quiet_die = quiet_die.max(lo_die);
                quiet_pin = quiet_pin.max(lo_pin);
            }
            if l_on && !h_on {
                quiet_die = quiet_die.max(hi_die);
                quiet_pin = quiet_pin.max(hi_pin);
            }
            if offonly {
                quiet_die = quiet_die.max(hi_die.max(lo_die));
                quiet_pin = quiet_pin.max(hi_pin.max(lo_pin));
            }
            qmin = qmin.min(hi_die.min(lo_die)).min(hi_pin.min(lo_pin));
            vdsmax = vdsmax.max(hterm.max(lterm));
            clampcur = clampcur.max(ih[k].abs().max(il[k].abs()));
            if h_on && ch[k] > 0.5 {
                conflict = conflict.max(ih[k].abs());
            }
            if l_on && cl[k] > 0.5 {
                conflict = conflict.max(il[k].abs());
            }
            let pd = if h_on {
                ih[k].max(0.) * (high + neg)
            } else {
                0.
            } + if l_on {
                il[k].max(0.) * (high + neg)
            } else {
                0.
            };
            on_loss += (pd + prevpower) * 0.5 * dt / 1000.;
            prevpower = pd;
            overlap = overlap.max(imh[k].min(iml[k]).max(0.));
            if h_on {
                fully_on = fully_on.max(hi_die);
            }
            if l_on {
                fully_on = fully_on.max(lo_die);
            }
            if kill || kill_low {
                let (epoch, v_gate, i_channel) = if kill {
                    (4000., hi_die, imh[k].abs())
                } else {
                    (12000., lo_die, iml[k].abs())
                };
                if t < epoch {
                    i_before = i_channel;
                }
                if t >= epoch && t <= epoch + 1300. {
                    if v_gate > 0.5 {
                        shut = t - epoch + dt;
                    }
                    if v_gate > 1.65 {
                        shutdown165 = t - epoch + dt;
                    }
                    if i_channel > 0.05 {
                        shutdown_cur = t - epoch + dt;
                    }
                }
            }
        }
    }
    let mut ch_new = seed;
    for i in 0..2 {
        if cross[i].is_finite() {
            ch_new[i] = cross[i] + eng;
        }
    }
    if hi.len() == 2 && !lo.is_empty() {
        settle[0] = lo[0].on - (ch_new[0] + CLAMP_RAMP);
        settle[1] = hi[1].on - (ch_new[1] + CLAMP_RAMP);
    }
    if hot_h {settle[0]=lo[0].on-(ch_new[0]+CLAMP_RAMP);}
    if hot_l {settle[1]=hi[0].on-(ch_new[1]+CLAMP_RAMP);}
    if case.mode.ends_with("open") || case.mode.ends_with("stuck"){settle=[f64::NAN;2];}
    if last
        && !case.mode.ends_with("stuck")
        && !case.mode.ends_with("open")
        && clamp_at_cross.iter().any(|v| v.is_finite() && *v > 0.02)
    {
        return Err("noncausal clamp asserted at threshold crossing".into());
    }
    if !q_after.is_finite() {
        q_after = f64::NAN;
    }
    if !fully_on.is_finite() {
        fully_on = f64::NAN;
    }
    let summary=format!("{},{:.3},{:.3},{:.3},{:.3},{:.6},{:.6},{:.6},{:.5},{:.5},{:.5},{:.6},{:.6},{:.3},{:.6},{:.6},{:.6},{:.6},{:.3},{:.3},{:.3},{:.3},{:.3},{:.3}",
        case.id,cross[0],cross[1],settle[0],settle[1],quiet_die,quiet_pin,qmin,vdsmax,clampcur,conflict,on_loss,overlap,shut,fully_on,q_after,diode[0],diode[1],rise45[0],rise45[1],rise45[2],rise90[0],rise90[1],rise90[2]);
    Ok(Results {
        ch: ch_new,
        cross,
        line: format!("{summary},{upper_lead:.6},{shutdown165:.3},{shutdown_cur:.3},{i_before:.3}"),
    })
}
fn main() -> Res<()> {
    let id = std::env::args().nth(1).ok_or("case id")?;
    let txt = fs::read_to_string("cases.csv")?;
    let mut lines = txt.lines();
    lines.next();
    let row = lines
        .find(|r| r.split(',').next() == Some(id.as_str()))
        .ok_or("case missing")?;
    let a: Vec<_> = row.split(',').collect();
    let mut case = Case {
        id: id.clone(),
        p: a[1..a.len() - 1]
            .iter()
            .map(|s| s.parse().unwrap())
            .collect(),
        mode: a.last().unwrap().to_string(),
    };
    let dir = Path::new("cases").join(&id);
    fs::create_dir_all(&dir)?;
    let nominal = case.p[18];
    let mut failures = Vec::new();
    for factor in [1., 0.5, 0.75, 0.25] {
        case.p[18] = nominal * factor;
        match solve(&case, &dir) {
            Ok(line) => {
                println!("{line},{:.3}", case.p[18]);
                return Ok(());
            }
            Err(e) => failures.push(e.to_string()),
        }
    }
    Err(failures.join(" | ").into())
}
fn solve(case: &Case, dir: &Path) -> Res<String> {
    let mut seed = [
        case.p[17] + if case.mode == "kill" { 4000. } else { 7000. } + 400.,
        15000. + case.p[17] + 400.,
    ];
    if case.mode.starts_with("hot_") {seed=[200.+case.p[17]+1500.;2];}
    for it in 1..=12 {
        let r = runner(&case, seed, false, &dir)?;
        let diff = (seed[0] - r.ch[0]).abs().max((seed[1] - r.ch[1]).abs());
        if diff < 1. || case.mode.ends_with("stuck") || case.mode.ends_with("open") {
            let final_r = runner(&case, r.ch, true, &dir)?;
            if final_r.cross[0].is_nan() && case.mode != "off" && case.mode != "stuck" && !case.mode.starts_with("hot_l") {
                return Err("missing high-side gate threshold crossing".into());
            }
            return Ok(format!("{},{},{:.3}", final_r.line, it, diff));
        }
        seed = r.ch;
    }
    Err("clamp engagement times failed to converge to 1 ns".into())
}
