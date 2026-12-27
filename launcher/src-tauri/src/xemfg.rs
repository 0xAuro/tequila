//! "XeMFG standalone" of dashdogy's MFG Unlocker: it makes the pictures between two with Intel's XeSS, 2x to 6x or as
//! many as a frame rate needs. It has to find two things, and gets them only from a player who switched the option on:
//!
//! - Intel's `libxess_fg.dll` and `libxell.dll` in a folder `RTXMFG-XeSS` beside its own DLL. That they are there is
//!   not without effect while it is off: 1.8.2 then puts its hooks for a switch in the middle of a game (in Reflex's
//!   sleep and the swap chain) into every start with DLSS frame generation.
//! - `"xemfgStandalone": 1` in its settings, `MFG-Unlocker\RTXMFG-Universal.json` beside the program that loads it. A
//!   number and not `true`, with which it would pass over the whole file.
//!
//! What this module puts there it marks, and takes back when the option is off again. What a player set up without it,
//! in the unlocker's own menu or by hand, has no mark and stays.

use std::{
    ffi::OsString,
    fs,
    io::{ErrorKind, Write},
    path::{Path, PathBuf},
};

use anyhow::{Context, Result, bail, ensure};
use serde_json::{Map, Value};
use tempfile::NamedTempFile;

use crate::config::LaunchOptions;
use crate::settings::Values;

pub const PAIR: [&str; 2] = ["libxess_fg.dll", "libxell.dll"];
const PAIR_FOLDER: &str = "RTXMFG-XeSS";
const PAIR_MARK: &str = "copied-by-tequila.txt";
const FOLDER: &str = "MFG-Unlocker";
const CONTROL: &str = "RTXMFG-Universal.json";
const CONTROL_MARK: &str = "xemfg-by-tequila.txt";
const SWITCH: &str = "xemfgStandalone";
/// The unlocker reads no more of its settings than this.
const CONTROL_MOST: usize = 4096;
/// The unlocker's own defaults, for a player without settings of theirs: it reads no file without a `multiplier`.
const CONTROL_NEW: &str = r#"{"followGame":true,"mode":"follow","multiplier":2,"dlssgDefaults":1,"version":13}"#;

/// Whether a start is to have it: the option is on, and nothing else makes the pictures between two. DLSS INT8 does
/// that itself (the two crash together), and with FSR's or XeSS's own frame generation there would be two at once.
pub fn wanted(launch: &LaunchOptions, settings: &Values) -> bool {
    let value = |key: &str| settings.get(key).map(String::as_str);
    let generates = !matches!(value("frame_generation"), None | Some("off" | "default"));
    let other = matches!(value("frame_generator"), Some("fsr" | "xess"));
    launch.xemfg_standalone && launch.use_mfg_unlocker && launch.dlss_int8 == "off" && !(generates && other)
}

/// How many times the frames the player asks for in Frame Generation, for a first start with it.
pub fn multiplier(settings: &Values) -> Option<u32> {
    let times = settings.get("frame_generation")?.strip_suffix('x')?.parse().ok()?;
    (2..=6).contains(&times).then_some(times)
}

fn whole(dir: &Path) -> bool {
    PAIR.iter().all(|name| dir.join(name).is_file())
}

/// The folder with Intel's files for `unlocker`: the first of `xess` that has both, or else those already beside it.
pub fn source(unlocker: &Path, xess: impl IntoIterator<Item = PathBuf>) -> Option<PathBuf> {
    xess.into_iter().chain([unlocker.with_file_name(PAIR_FOLDER)]).find(|dir| whole(dir))
}

fn same(a: &Path, b: &Path) -> bool {
    let len = |path: &Path| fs::metadata(path).map(|file| file.len()).ok();
    len(a).is_some() && len(a) == len(b) && matches!((fs::read(a), fs::read(b)), (Ok(a), Ok(b)) if a == b)
}

fn put(path: &Path, bytes: &[u8]) -> Result<()> {
    let dir = path.parent().context("a file without a folder")?;
    fs::create_dir_all(dir)?;
    let mut file = NamedTempFile::new_in(dir)?;
    file.write_all(bytes)?;
    file.persist(path).with_context(|| format!("Writing {}", path.display()))?;
    Ok(())
}

/// Intel's two files from `xess` beside `unlocker`, where they are missing or are older copies of ours. A whole pair
/// the player put there is theirs. (The unlocker takes no single file, so half of one is made whole.)
pub fn copy_pair(unlocker: &Path, xess: &Path) -> Result<()> {
    let dir = unlocker.with_file_name(PAIR_FOLDER);
    let mark = dir.join(PAIR_MARK);
    if whole(&dir) && !mark.is_file() {
        return Ok(());
    }
    ensure!(whole(xess), "{} has no {} and {}", xess.display(), PAIR[0], PAIR[1]);
    if !mark.is_file() {
        put(&mark, b"TEQUILA copied the two DLLs here from its folder xess, for \"XeMFG standalone\". It removes them when that is off.\r\n")?;
    }
    for name in PAIR {
        let (from, to) = (xess.join(name), dir.join(name));
        if !same(&from, &to) {
            put(&to, &fs::read(&from)?)?;
        }
    }
    Ok(())
}

fn remove(path: &Path) -> Result<()> {
    match fs::remove_file(path) {
        Err(error) if error.kind() != ErrorKind::NotFound => {
            Err(error).with_context(|| format!("Removing {}", path.display()))
        }
        _ => Ok(()),
    }
}

/// Takes back what [`copy_pair`] did. The mark goes last: until then the next start tries again.
fn remove_pair(unlocker: &Path) -> Result<()> {
    let dir = unlocker.with_file_name(PAIR_FOLDER);
    if !dir.join(PAIR_MARK).is_file() {
        return Ok(());
    }
    for name in PAIR.into_iter().chain([PAIR_MARK]) {
        remove(&dir.join(name))?;
    }
    // (Not if anything else lies in it.)
    let _ = fs::remove_dir(&dir);
    Ok(())
}

/// The settings the unlocker will read in a program in `dir`: those `said` (`RTX_MFG_CONFIG_PATH`) names, or those in
/// its folder. An older version's beside the program go before them, for it moves them over its own at its start.
fn control(dir: &Path, said: Option<OsString>) -> PathBuf {
    if let Some(path) = said.filter(|path| !path.is_empty()) {
        return dir.join(path);
    }
    let beside = dir.join(CONTROL);
    if beside.is_file() { beside } else { dir.join(FOLDER).join(CONTROL) }
}

fn parsed(text: &str) -> Result<Map<String, Value>> {
    match serde_json::from_str(text) {
        Ok(Value::Object(map)) => Ok(map),
        Ok(_) => bail!("not an object"),
        Err(error) => Err(error.into()),
    }
}

/// `text` with `value` for `key`, and every other character as it was.
fn with(text: &str, key: &str, value: impl Into<Value>) -> Result<String> {
    let value = value.into();
    let mut wanted = parsed(text)?;
    wanted.insert(key.into(), value.clone());
    let name = format!("\"{key}\"");
    let found = text.find(&name).and_then(|at| {
        let colon = at + name.len() + text[at + name.len()..].find(':')? + 1;
        let start = colon + text[colon..].find(|c: char| !c.is_whitespace())?;
        let end = start + text[start..].find(|c: char| c == ',' || c == '}' || c.is_whitespace())?;
        Some(start..end)
    });
    let new = if let Some(range) = found {
        format!("{}{value}{}", &text[..range.start], &text[range.end..])
    } else {
        let end = text.rfind('}').context("not an object")?;
        let comma = if parsed(text)?.is_empty() { "" } else { "," };
        format!("{}{comma}{name}:{value}{}", text[..end].trim_end(), &text[end..])
    };
    ensure!(parsed(&new).ok() == Some(wanted), "{key} cannot be set");
    Ok(new)
}

/// The settings switched on. Those that say no count for XeMFG get `times`.
fn switched_on(text: &str, times: Option<u32>) -> Result<String> {
    let mut text = text.to_owned();
    if !parsed(&text)?.contains_key("multiplier") {
        // (A file with a line or two from a guide, which the unlocker would pass over.)
        for (key, value) in parsed(CONTROL_NEW)? {
            if !parsed(&text)?.contains_key(&key) {
                text = with(&text, &key, value)?;
            }
        }
    }
    if let Some(times) = times
        && !parsed(&text)?.contains_key("xemfgFrames")
    {
        text = with(&text, "xemfgFrames", times)?;
    }
    with(&text, SWITCH, 1)
}

fn read(path: &Path) -> Result<Option<String>> {
    match fs::read_to_string(path) {
        Ok(text) => Ok(Some(text)),
        Err(error) if error.kind() == ErrorKind::NotFound => Ok(None),
        Err(error) => Err(error).with_context(|| format!("Reading {}", path.display())),
    }
}

fn is_on(text: &str) -> bool {
    parsed(text).is_ok_and(|map| map.get(SWITCH).and_then(Value::as_u64) == Some(1))
}

fn switch_on(dir: &Path, said: Option<OsString>, times: Option<u32>) -> Result<()> {
    let path = control(dir, said);
    let old = read(&path)?;
    if old.as_deref().is_some_and(is_on) {
        return Ok(());
    }
    let new = switched_on(old.as_deref().unwrap_or(CONTROL_NEW), times).with_context(|| format!("Changing {}", path.display()))?;
    ensure!(new.len() <= CONTROL_MOST, "{} would be longer than the unlocker reads", path.display());
    let mark = dir.join(FOLDER).join(CONTROL_MARK);
    put(&mark, b"TEQUILA switched \"XeMFG standalone\" on in RTXMFG-Universal.json. It switches it off again when its own option is off.\r\n")?;
    put(&path, new.as_bytes())
}

/// Takes back what [`switch_on`] did: a switch without its mark is the player's own.
fn switch_off(dir: &Path, said: Option<OsString>) -> Result<()> {
    let mark = dir.join(FOLDER).join(CONTROL_MARK);
    if !mark.is_file() {
        return Ok(());
    }
    let path = control(dir, said);
    if let Some(text) = read(&path)?
        && is_on(&text)
    {
        put(&path, with(&text, SWITCH, 0)?.as_bytes())?;
    }
    remove(&mark)
}

/// Before a start of the programs in `dirs` with `unlocker`: with the folder of Intel's files the option is on, without
/// it off. Whether XeMFG is on then. A start never fails for it.
pub fn settle(dirs: &[PathBuf], unlocker: &Path, xess: Option<&Path>, times: Option<u32>) -> bool {
    let said = || std::env::var_os("RTX_MFG_CONFIG_PATH");
    let done = |what: Result<()>| what.map_err(|error| eprintln!("XeMFG standalone: {error:#}")).is_ok();
    if let Some(xess) = xess
        && done(copy_pair(unlocker, xess))
        && dirs.iter().all(|dir| done(switch_on(dir, said(), times)))
    {
        return true;
    }
    for dir in dirs {
        done(switch_off(dir, said()));
    }
    done(remove_pair(unlocker));
    false
}

#[cfg(test)]
mod tests {
    use super::*;

    fn values(pairs: &[(&str, &str)]) -> Values {
        pairs.iter().map(|&(key, value)| (key.to_owned(), value.to_owned())).collect()
    }

    /// Every file below `dir` with what is in it.
    fn files(dir: &Path) -> Vec<(PathBuf, Vec<u8>)> {
        let (mut found, mut folders) = (Vec::new(), vec![dir.to_owned()]);
        while let Some(folder) = folders.pop() {
            for path in fs::read_dir(folder).unwrap().map(|entry| entry.unwrap().path()) {
                if path.is_dir() { folders.push(path) } else { found.push((path.clone(), fs::read(&path).unwrap())) }
            }
        }
        found.sort();
        found
    }

    struct Place {
        temp: tempfile::TempDir,
        unlocker: PathBuf,
        xess: PathBuf,
    }

    impl Place {
        fn new() -> Self {
            let temp = tempfile::tempdir().unwrap();
            let (unlocker, xess) = (temp.path().join("mfg").join("MFGUnlocker.dll"), temp.path().join("xess"));
            fs::create_dir_all(unlocker.parent().unwrap()).unwrap();
            fs::write(&unlocker, b"mfg").unwrap();
            fs::create_dir(&xess).unwrap();
            for name in PAIR {
                fs::write(xess.join(name), format!("new {name}")).unwrap();
            }
            Self { temp, unlocker, xess }
        }

        fn pair(&self) -> PathBuf {
            self.unlocker.with_file_name("RTXMFG-XeSS")
        }

        fn json(&self) -> PathBuf {
            self.temp.path().join("MFG-Unlocker").join("RTXMFG-Universal.json")
        }

        fn settle(&self, on: bool, times: Option<u32>) -> bool {
            settle(&[self.temp.path().to_owned()], &self.unlocker, on.then_some(self.xess.as_path()), times)
        }
    }

    #[test]
    fn switched_off_nothing_is_touched() {
        let place = Place::new();
        let before = files(place.temp.path());
        assert!(!place.settle(false, Some(4)));
        assert_eq!(files(place.temp.path()), before);
        assert!(!place.pair().exists() && !place.json().parent().unwrap().exists());

        // A player who set XeMFG up without the launcher keeps every bit of it.
        fs::create_dir_all(place.json().parent().unwrap()).unwrap();
        fs::write(place.json(), "{\"multiplier\":3, \"xemfgStandalone\":1,\n \"xemfgFrames\":5}").unwrap();
        fs::create_dir(place.pair()).unwrap();
        for name in PAIR {
            fs::write(place.pair().join(name), "their own").unwrap();
        }
        let before = files(place.temp.path());
        assert!(!place.settle(false, None));
        assert_eq!(files(place.temp.path()), before);
        // Nor does the option change it, on and off again.
        assert!(place.settle(true, Some(2)));
        assert!(!place.settle(false, None));
        assert_eq!(files(place.temp.path()), before);
    }

    #[test]
    fn switched_on_the_unlocker_finds_both_and_off_again_neither() {
        let place = Place::new();
        assert!(place.settle(true, Some(4)));
        for name in PAIR {
            assert_eq!(fs::read_to_string(place.pair().join(name)).unwrap(), format!("new {name}"));
        }
        let map = parsed(&fs::read_to_string(place.json()).unwrap()).unwrap();
        // The number it reads, not `true`, and the `multiplier` without which it reads nothing.
        assert_eq!(map["xemfgStandalone"], 1);
        assert_eq!((&map["multiplier"], &map["followGame"], &map["xemfgFrames"]), (&2.into(), &true.into(), &4.into()));
        let after = files(place.temp.path());
        assert!(place.settle(true, Some(2)));
        assert_eq!(files(place.temp.path()), after, "a second start has nothing to do");

        assert!(!place.settle(false, None));
        assert!(!place.pair().exists());
        assert!(!is_on(&fs::read_to_string(place.json()).unwrap()));
        assert_eq!(fs::read_dir(place.json().parent().unwrap()).unwrap().count(), 1, "no mark is left");
    }

    #[test]
    fn an_older_copy_is_renewed_and_half_a_pair_made_whole() {
        let place = Place::new();
        copy_pair(&place.unlocker, &place.xess).unwrap();
        fs::write(place.xess.join(PAIR[0]), "newer").unwrap();
        copy_pair(&place.unlocker, &place.xess).unwrap();
        assert_eq!(fs::read_to_string(place.pair().join(PAIR[0])).unwrap(), "newer");
        fs::remove_file(place.pair().join(PAIR[1])).unwrap();
        copy_pair(&place.unlocker, &place.xess).unwrap();
        assert!(whole(&place.pair()));

        let place = Place::new();
        fs::create_dir(place.pair()).unwrap();
        fs::write(place.pair().join(PAIR[1]), "alone").unwrap();
        copy_pair(&place.unlocker, &place.xess).unwrap();
        assert!(PAIR.iter().all(|name| same(&place.pair().join(name), &place.xess.join(name))));
    }

    #[test]
    fn a_players_own_pair_will_do_without_the_xess_runtime() {
        let place = Place::new();
        let xess = || [place.temp.path().join("none"), place.xess.clone()];
        assert_eq!(source(&place.unlocker, xess()), Some(place.xess.clone()));
        fs::remove_file(place.xess.join(PAIR[0])).unwrap();
        assert_eq!(source(&place.unlocker, xess()), None);
        fs::create_dir(place.pair()).unwrap();
        for name in PAIR {
            fs::write(place.pair().join(name), "their own").unwrap();
        }
        let found = source(&place.unlocker, xess());
        assert_eq!(found, Some(place.pair()));
        assert!(settle(&[place.temp.path().to_owned()], &place.unlocker, found.as_deref(), None));
        assert_eq!(fs::read_to_string(place.pair().join(PAIR[0])).unwrap(), "their own");
    }

    #[test]
    fn without_intels_files_it_stays_off_and_leaves_nothing() {
        let place = Place::new();
        fs::remove_file(place.xess.join(PAIR[1])).unwrap();
        let before = files(place.temp.path());
        assert!(!place.settle(true, None));
        assert_eq!(files(place.temp.path()), before);
    }

    #[test]
    fn the_players_other_settings_stay_to_the_letter() {
        let text = "{ \"followGame\": false,\r\n  \"mode\":\"dynamic\", \"multiplier\":4 ,\"dlss5Strength\":0.350, \"xemfgStandalone\" : 0,\r\n \"xemfgFrames\":1, \"later\":\"x\"}\r\n";
        assert_eq!(switched_on(text, Some(3)).unwrap(), text.replace("\" : 0", "\" : 1"));
        assert_eq!(with(&switched_on(text, None).unwrap(), SWITCH, 0).unwrap(), text);
        // One who wrote `true` has a file the unlocker does not read: it gets the number.
        assert!(switched_on(r#"{"multiplier":2,"xemfgStandalone":true}"#, None).unwrap().ends_with(r#""xemfgStandalone":1}"#));
        // As has one with a line from its guide and no `multiplier`.
        let map = parsed(&switched_on(r#"{"xemfgStreamline": 2}"#, None).unwrap()).unwrap();
        assert_eq!((&map["xemfgStreamline"], &map["multiplier"], &map["xemfgStandalone"]), (&2.into(), &2.into(), &1.into()));
        assert_eq!(map["followGame"], true, "or DLSS would stay at 2x once XeMFG is off again");
        for broken in ["", "[]", "{\"multiplier\":2", "\u{feff}{}"] {
            assert!(switched_on(broken, None).is_err(), "{broken:?}");
        }
    }

    #[test]
    fn settings_that_cannot_be_changed_stay_and_the_start_goes_on_without() {
        let place = Place::new();
        fs::create_dir_all(place.json().parent().unwrap()).unwrap();
        let long = format!("{{\"multiplier\":2,\"x\":\"{}\"}}", "y".repeat(CONTROL_MOST - 30));
        for text in ["not json", &long] {
            fs::write(place.json(), text).unwrap();
            assert!(!place.settle(true, None));
            assert_eq!(fs::read_to_string(place.json()).unwrap(), text);
            assert!(!place.pair().exists());
        }
    }

    #[test]
    fn the_settings_are_those_the_unlocker_will_read() {
        let temp = tempfile::tempdir().unwrap();
        let dir = temp.path();
        let own = dir.join("MFG-Unlocker").join("RTXMFG-Universal.json");
        assert_eq!(control(dir, None), own);
        assert_eq!(control(dir, Some("".into())), own);
        assert_eq!(control(dir, Some("other.json".into())), dir.join("other.json"));
        // An older version's are moved over its own at the next start.
        fs::write(dir.join("RTXMFG-Universal.json"), "{}").unwrap();
        assert_eq!(control(dir, None), dir.join("RTXMFG-Universal.json"));
    }

    #[test]
    fn it_is_for_those_who_switched_it_on_and_have_no_other_generator() {
        let mut launch = LaunchOptions::default();
        let dlss = values(&[("frame_generation", "3x"), ("frame_generator", "dlss")]);
        assert!(!wanted(&launch, &dlss), "off by default");
        launch.xemfg_standalone = true;
        assert!(wanted(&launch, &dlss) && wanted(&launch, &Values::new()));
        for other in ["fsr", "xess"] {
            assert!(!wanted(&launch, &values(&[("frame_generation", "2x"), ("frame_generator", other)])));
            assert!(wanted(&launch, &values(&[("frame_generation", "off"), ("frame_generator", other)])));
        }
        launch.dlss_int8 = "m-int8".into();
        assert!(!wanted(&launch, &dlss));
        launch.dlss_int8 = "off".into();
        launch.use_mfg_unlocker = false;
        assert!(!wanted(&launch, &dlss));
        assert_eq!((multiplier(&dlss), multiplier(&Values::new())), (Some(3), None));
        assert_eq!(multiplier(&values(&[("frame_generation", "off")])), None);
    }
}
