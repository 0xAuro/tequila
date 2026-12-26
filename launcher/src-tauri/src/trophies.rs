//! The Trophies page's commands: how far the player is, from the file both
//! engines keep (`<data>/7952987A/achievements.json`), and the sound of an
//! unlock (`<data>/achievement-sound.wav`, which both play in place of ours).

use std::{
    fs, io,
    path::{Path, PathBuf},
};

use anyhow::{Context, Result, ensure};
use serde::Serialize;
use tauri::ipc::Response;

use crate::{Reply, config::Config, reply};

const TITLE: &str = "7952987A";
const SOUND: &str = "achievement-sound.wav";
/// What the engines take.
const MOST_WAV: usize = 4 * 1024 * 1024;
/// What is read of a file the player picks.
const MOST_PICKED: u64 = 64 * 1024 * 1024;
const PICKED: [&str; 6] = ["wav", "mp3", "ogg", "flac", "m4a", "aac"];

#[derive(Debug, PartialEq, Eq, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct Trophy {
    id: u32,
    percent: u8,
    /// Seconds since 1970; none if it was in the save before anybody looked.
    unlocked_at: Option<u64>,
}

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct Trophies {
    /// The game has written its trophies down at least once.
    recorded: bool,
    trophies: Vec<Trophy>,
    own_sound: bool,
}

fn data(config: &Config) -> Result<&Path> {
    let dir = config.paths.data_dir.as_path();
    ensure!(!dir.as_os_str().is_empty(), "Choose the data folder first.");
    Ok(dir)
}

fn parse(text: &str) -> Option<Vec<Trophy>> {
    let root: serde_json::Value = serde_json::from_str(text.trim_start_matches('\u{feff}')).ok()?;
    let mut all: Vec<Trophy> = root
        .get("entries")?
        .as_object()?
        .iter()
        .filter_map(|(id, entry)| {
            Some(Trophy {
                id: id.parse().ok()?,
                percent: entry.get("percent")?.as_u64()?.min(100) as u8,
                unlocked_at: entry
                    .get("unlocked_at")
                    .and_then(|at| at.as_u64())
                    .filter(|&at| at > 0),
            })
        })
        .collect();
    all.sort_by_key(|trophy| trophy.id);
    Some(all)
}

fn list(dir: &Path) -> Result<Trophies> {
    let file = dir.join(TITLE).join("achievements.json");
    let found = match fs::read_to_string(&file) {
        Ok(text) => {
            Some(parse(&text).with_context(|| format!("{} cannot be read", file.display()))?)
        }
        Err(error) if error.kind() == io::ErrorKind::NotFound => None,
        Err(error) => return Err(error).with_context(|| file.display().to_string()),
    };
    Ok(Trophies {
        recorded: found.is_some(),
        trophies: found.unwrap_or_default(),
        own_sound: dir.join(SOUND).is_file(),
    })
}

/// A plain RIFF/WAVE file with 16-bit samples, which is what the page makes.
fn is_wav(bytes: &[u8]) -> bool {
    let size = |at: usize| u32::from_le_bytes(bytes[at..at + 4].try_into().unwrap()) as usize;
    bytes.len() > 44
        && bytes.starts_with(b"RIFF")
        && &bytes[8..16] == b"WAVEfmt "
        && size(4) == bytes.len() - 8
        && bytes[20..22] == [1, 0]
        && bytes[34..36] == [16, 0]
        && &bytes[36..40] == b"data"
        && size(40) == bytes.len() - 44
}

fn save_sound(dir: &Path, bytes: Option<&[u8]>) -> Result<()> {
    let file = dir.join(SOUND);
    let Some(bytes) = bytes else {
        // (It may be the player's only copy.)
        return match fs::rename(&file, dir.join("achievement-sound.old.wav")) {
            Err(error) if error.kind() != io::ErrorKind::NotFound => {
                Err(error).with_context(|| file.display().to_string())
            }
            _ => Ok(()),
        };
    };
    ensure!(
        bytes.len() <= MOST_WAV && is_wav(bytes),
        "This sound cannot be used."
    );
    fs::create_dir_all(dir)?;
    let new = dir.join("achievement-sound.wav.new");
    fs::write(&new, bytes)
        .and_then(|()| fs::rename(&new, &file))
        .inspect_err(|_| _ = fs::remove_file(&new))
        .with_context(|| format!("Writing {}", file.display()))
}

#[tauri::command]
pub fn list_trophies(config: Config) -> Reply<Trophies> {
    reply(data(&config).and_then(list))
}

/// The player's own sound for an unlock.
#[tauri::command]
pub fn trophy_sound(config: Config) -> Reply<Response> {
    reply(data(&config).and_then(|dir| {
        let file = dir.join(SOUND);
        ensure!(
            fs::metadata(&file)?.len() <= MOST_WAV as u64,
            "{} is too large.",
            file.display()
        );
        Ok(Response::new(fs::read(&file)?))
    }))
}

/// A sound file the player picked, for the page to decode.
#[tauri::command]
pub fn read_picked_sound(path: PathBuf) -> Reply<Response> {
    reply((|| {
        let kind = path
            .extension()
            .and_then(|e| e.to_str())
            .unwrap_or_default()
            .to_ascii_lowercase();
        ensure!(PICKED.contains(&kind.as_str()), "Choose a sound file.");
        ensure!(
            fs::metadata(&path)?.len() <= MOST_PICKED,
            "This file is too large."
        );
        Ok(Response::new(fs::read(&path)?))
    })())
}

/// Keeps the sound for both engines; without one, Tequila's plays again.
#[tauri::command]
pub fn save_trophy_sound(config: Config, wav: Option<Vec<u8>>) -> Reply<Trophies> {
    reply(data(&config).and_then(|dir| {
        save_sound(dir, wav.as_deref())?;
        list(dir)
    }))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn wav(samples: usize) -> Vec<u8> {
        let mut out = b"RIFF".to_vec();
        out.extend((36 + samples as u32 * 2).to_le_bytes());
        out.extend(b"WAVEfmt \x10\0\0\0\x01\0\x01\0");
        out.extend(44_100u32.to_le_bytes());
        out.extend(88_200u32.to_le_bytes());
        out.extend(b"\x02\0\x10\0data");
        out.extend((samples as u32 * 2).to_le_bytes());
        out.resize(44 + samples * 2, 0);
        out
    }

    #[test]
    fn the_file_of_both_engines_is_read() {
        let dir = tempfile::tempdir().unwrap();
        let none = list(dir.path()).unwrap();
        assert!(!none.recorded && none.trophies.is_empty() && !none.own_sound);
        fs::create_dir(dir.path().join(TITLE)).unwrap();
        let file = dir.path().join(TITLE).join("achievements.json");
        let text = r#"{ "schema": 1, "title_id": "7952987A", "seeded_quiet_import": true, "entries": {
            "19": { "percent": 100, "unlocked_at": 1798310619, "imported": false },
            "2": { "percent": 100, "unlocked_at": null, "imported": true },
            "34": { "percent": 21, "unlocked_at": null, "imported": false } } }"#;
        fs::write(&file, text).unwrap();
        let some = list(dir.path()).unwrap();
        assert!(some.recorded);
        let of = |id, percent, unlocked_at| Trophy {
            id,
            percent,
            unlocked_at,
        };
        assert_eq!(
            some.trophies,
            [
                of(2, 100, None),
                of(19, 100, Some(1_798_310_619)),
                of(34, 21, None)
            ]
        );
        fs::write(&file, "{ half").unwrap();
        assert!(
            list(dir.path()).is_err(),
            "a broken file is not no trophies"
        );
    }

    #[test]
    fn a_sound_is_kept_and_put_back() {
        let dir = tempfile::tempdir().unwrap();
        save_sound(dir.path(), None).unwrap();
        assert!(save_sound(dir.path(), Some(b"no sound")).is_err());
        let mut lies = wav(100);
        lies.pop();
        assert!(save_sound(dir.path(), Some(&lies)).is_err());
        assert!(save_sound(dir.path(), Some(&wav(MOST_WAV / 2))).is_err());
        save_sound(dir.path(), Some(&wav(100))).unwrap();
        assert!(list(dir.path()).unwrap().own_sound);
        save_sound(dir.path(), Some(&wav(200))).unwrap();
        assert_eq!(fs::read(dir.path().join(SOUND)).unwrap(), wav(200));
        save_sound(dir.path(), None).unwrap();
        assert!(!list(dir.path()).unwrap().own_sound);
        let old = dir.path().join("achievement-sound.old.wav");
        assert_eq!(fs::read(old).unwrap(), wav(200));
    }
}
