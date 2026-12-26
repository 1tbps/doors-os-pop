// Gera os temas Alpendre Escuro e Alpendre Claro do COSMIC a partir dos construtores do COSMIC.
// Uso: branding/tema-cosmic/gerar.sh (chama: tema-alpendre <builder escuro> <builder claro> <pasta de saída> <papel de parede>)
use cosmic_config::{Config, CosmicConfigEntry};
use cosmic_theme::{Theme, ThemeBuilder, CosmicPalette};
use palette::{Srgb, Srgba};
use std::{fs, path::PathBuf};

fn hex(s: &str) -> Srgb { let v=u32::from_str_radix(s.trim_start_matches('#'),16).unwrap();
  Srgb::new(((v>>16)&255) as f32/255.,((v>>8)&255) as f32/255.,(v&255) as f32/255.) }
fn hexa(s:&str)->Srgba{ let c=hex(s); Srgba::new(c.red,c.green,c.blue,1.0) }
fn pretty<T: serde::Serialize>(v:&T)->String{ ron::ser::to_string_pretty(v, ron::ser::PrettyConfig::new()).unwrap() }

fn main(){
  let a: Vec<String> = std::env::args().collect();
  let out = PathBuf::from(&a[3]); let wp=&a[4];
  for (arq, slug, nome, id, bg, prim, sec) in [
     (&a[1], "alpendre-dark", "Alpendre Escuro", "Dark", "#0f1b2d", "#14243b", "#1b2f4b"),
     (&a[2], "alpendre-light","Alpendre Claro",  "Light","#f0f4f8", "#ffffff", "#e3eaf2")] {
    let mut b: ThemeBuilder = ron::from_str(&fs::read_to_string(arq).unwrap()).unwrap();
    match &mut b.palette { CosmicPalette::Dark(p)|CosmicPalette::Light(p)|CosmicPalette::HighContrastDark(p)|CosmicPalette::HighContrastLight(p) => p.name = nome.into() }
    b.accent=Some(hex("#2f86cf")); b.bg_color=Some(hexa(bg));
    b.primary_container_bg=Some(hexa(prim)); b.secondary_container_bg=Some(hexa(sec));
    let t: Theme = b.clone().build();
    // pacote de tema (cartão em Área de trabalho > Aparência)
    let base = out.join("cosmic");
    let p = |parte:&str, v:&str| { let d=base.join(format!("com.system76.CosmicThemeBundle.{slug}.{parte}/{v}")); fs::create_dir_all(&d).unwrap(); d };
    fs::write(p("Builder","v2").join("base"), pretty(&b)).unwrap();
    fs::write(p("Theme","v2").join("base"), pretty(&t)).unwrap();
    fs::write(p("Background","v1").join("base"), format!("(\n    output: \"all\",\n    source: Path(\"{wp}\"),\n    filter_by_theme: false,\n    rotation_frequency: 3600,\n    transition_duration: 500,\n    filter_method: Lanczos,\n    scaling_mode: Zoom,\n    sampling_method: Alphanumeric,\n)\n")).unwrap();
    let pk=p("Package","v1");
    fs::write(pk.join("package_id"), format!("\"com.system76.CosmicThemeBundle.{slug}\"")).unwrap();
    fs::write(pk.join("version"), "\"1.0.0\"").unwrap();
    // tema padrão de quem entra pela primeira vez (um arquivo por campo)
    let tid=format!("com.system76.CosmicTheme.{id}");
    t.write_entry(&Config::with_custom_path(&tid, Theme::VERSION, out.clone()).unwrap()).unwrap();
    b.write_entry(&Config::with_custom_path(&format!("{tid}.Builder"), ThemeBuilder::VERSION, out.clone()).unwrap()).unwrap();
  }
}
