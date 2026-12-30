//! nx pkgs: my own packages (pkgs/): list, bump to the newest release, start a new one.

use crate::sh::{self, Paths, cmd};
use crate::ui;
use anyhow::{Context, Result, bail};
use clap::Subcommand;

#[derive(Subcommand)]
pub enum Action {
    /// each package and its version (default)
    List,
    /// newest release of one package, then build it; extra args go to nix-update
    /// (`--version=branch` for one that follows a branch)
    Bump {
        name: String,
        #[arg(trailing_var_arg = true, allow_hyphen_values = true)]
        extra: Vec<String>,
    },
    /// write pkgs/<name>/default.nix by answering nix-init's questions
    New { name: String },
}

/// Packages that come from upstream: (name, version). nx and nx-sh are my own code.
fn list(p: &Paths) -> Result<Vec<(String, String)>> {
    let mut out = vec![];
    for e in std::fs::read_dir(p.dots.join("pkgs"))
        .context("reading pkgs/")?
        .flatten()
    {
        let name = e.file_name().to_string_lossy().into_owned();
        let Ok(text) = std::fs::read_to_string(e.path().join("default.nix")) else {
            continue;
        };
        if name.starts_with("nx") {
            continue;
        }
        out.push((name, version(&text).unwrap_or("?").to_string()));
    }
    out.sort();
    Ok(out)
}

/// The first `version = "…";` of a package file.
fn version(text: &str) -> Option<&str> {
    text.lines()
        .find_map(|l| l.trim().strip_prefix("version = \"")?.strip_suffix("\";"))
}

pub fn run(p: &Paths, action: Action) -> Result<()> {
    match action {
        Action::List => {
            ui::step("My packages (nx pkgs bump <name>)");
            for (name, version) in list(p)? {
                println!("  {}{name:<16}{} {version}", ui::bold(), ui::reset());
            }
        }
        Action::Bump { name, extra } => {
            if !list(p)?.iter().any(|(n, _)| *n == name) {
                bail!("no package {name} in pkgs/");
            }
            if name == "claude-desktop" {
                bail!(
                    "claude-desktop comes from an apt repo nix-update can't read; see the comment in its default.nix"
                );
            }
            ui::step(&format!("Bumping {name}"));
            sh::run_or_exit(
                cmd("nix-update")
                    .args(["-f", "pkgs/update.nix", "--build", &name])
                    .args(extra)
                    .current_dir(&p.dots),
            )?;
            sh::run(
                cmd("git")
                    .args(["--no-pager", "diff", "--"])
                    .arg(format!("pkgs/{name}"))
                    .current_dir(&p.dots),
            )?;
        }
        Action::New { name } => {
            let dir = p.dots.join("pkgs").join(&name);
            if dir.exists() {
                bail!("pkgs/{name} already exists");
            }
            std::fs::create_dir_all(&dir)?;
            let done = sh::run(cmd("nix-init").arg(dir.join("default.nix")))?;
            if !done || !dir.join("default.nix").exists() {
                // only goes when empty
                let _ = std::fs::remove_dir(&dir);
                bail!("nothing written");
            }
            ui::good(&format!("pkgs/{name}/default.nix written"));
            ui::note(&format!(
                "add `{name} = final.callPackage ./{name} {{}};` to pkgs/default.nix, then git add it"
            ));
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::version;

    #[test]
    fn version_is_read_from_the_package_file() {
        assert_eq!(
            version("{\n  pname = \"a\";\n    version = \"1.2-unstable-2026\";\n}"),
            Some("1.2-unstable-2026")
        );
        assert_eq!(version("version = finalAttrs.x;"), None);
    }
}
