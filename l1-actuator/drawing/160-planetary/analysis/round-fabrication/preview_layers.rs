// Calls the same RunMat 0.7.2 copper image generator as its Gerber exporter.
// Arguments: board layout, exported gerber directory, output SVG.
use runmat_circuit::{
    board_rules::{BoardGraph, BoardRules},
    fab::{gerber, gerber_layers, preview::layer_svg, GerberLayer},
    syntax::board::parse_board,
    zone::fill_zones,
};
use std::{env, error::Error, fmt::Write, fs, path::Path};

fn artwork(text: &str) -> Vec<&str> {
    text.lines().filter(|l| !l.starts_with("%TF.ProjectId,")).collect()
}

fn main() -> Result<(), Box<dyn Error>> {
    let args: Vec<_> = env::args().skip(1).collect();
    if args.len() != 3 {
        return Err("Supply the layout, gerber directory and output SVG".into());
    }
    let text = fs::read_to_string(&args[0])?;
    let mut board = parse_board(&args[0], &text).board.ok_or("Invalid board")?;
    let (mut rules, _) = BoardRules::for_board(&board);
    rules.rebuild(&BoardGraph::new(&board, &[]));
    fill_zones(&mut board, &rules, &[]);
    let mut svg = String::from(r##"<svg xmlns="http://www.w3.org/2000/svg" width="1350" height="990" viewBox="0 0 1350 990"><rect width="1350" height="990" fill="#faf9f5"/><g font-family="Arial, Helvetica, sans-serif" fill="#19313c"><text x="34" y="46" font-size="29" font-weight="bold">Rear motor and brake controller</text><text x="34" y="73" font-size="16">Ø138 mm • Six copper layers viewed from the component side • Engineering review</text></g>"##);
    let labels = ["L1   Front", "L2   Inner 1", "L3   Inner 2", "L4   Inner 3", "L5   Inner 4", "L6   Back"];
    let mut i=0;
    for (name, layer) in gerber_layers(&board) {
        if !matches!(layer, GerberLayer::Copper(_)) { continue; }
        let exported = fs::read_to_string(Path::new(&args[1]).join(&name))?;
        if artwork(&exported) != artwork(&gerber(&board, layer)) {
            return Err(format!("Artwork differs from CLI export in {name}").into());
        }
        let x=25+(i%3)*440;
        let y=90+(i/3)*445;
        let figure=layer_svg(&board, layer).replacen("<svg ", &format!(r#"<svg x="{x}" y="{}" width="426" height="402" "#,y+28), 1);
        write!(&mut svg,r##"<rect x="{x}" y="{y}" rx="7" width="426" height="433" fill="white" stroke="#cfdbd9"/><text x="{}" y="{}" font-family="Arial, Helvetica, sans-serif" font-size="17" font-weight="bold" fill="#235c57">{}</text><g color="#21645c">{}</g>"##,x+14,y+23,labels[i],figure)?;
        i+=1;
    }
    if i!=6 { return Err("Expected six layers".into()); }
    svg.push_str("</svg>");
    fs::write(&args[2],svg)?;
    println!("All six copper artwork streams match the corresponding RunMat CLI Gerber after excluding the project revision header.");
    Ok(())
}
