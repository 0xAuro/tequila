//! Darner cd1ef4b, 637c992 and f45d664 (GPL-3.0-or-later).
//! Programs of ours that were put right after packs with them were made.
//!
//! A pack is made once on the player's PC, which takes minutes, and has our own programs (`shaders/replace`) as they were then. A newer one of these
//! runs in the place of the pack's without a new pack: it binds what the pack's own binds ([`declared`]), so the pack's binding data holds for it.
//! Where the pack's code declares anything else, the pack's runs. Tequila keeps the original shader sources unchanged.
//!
//! What was put right:
//! * the sorting of tiles for projected decals, translated: with waves of 32 a tile of two objects, one in its upper and one in its lower half,
//!   was taken for one, and whole squares of 8 by 8 pixels lost their stains. Ours; its source is beside it in `shaders/programs`;
//!
//! and these, from `shaders/replace` (all from VODKA 0.9.0 and 0.9.1, GPL-3.0-or-later):
//! * the shadows of local lights (VODKA #1601, adapted from hodenbaer #2460), five programs: a tile's entry in the atlas and its flags reached half of the tile's pixels by luck;
//! * their two filters (Zedjones, VODKA #4057): the sum of nine values, where their mean was meant, does not fit the atlas's byte.
//!
//! Note: `f0c91b4d2578f5bf` (VODKA #4684 material masks) is intentionally excluded here because Tequila's `shaders/replace/f0c91b4d2578f5bf.compute.hlsl`
//! already includes VODKA #4684 and uses Tequila's own `.tsrvs` slot layout (`t4=Texture2D`, `t17=Buffer`, vs Darner's swapped layout).
//!
//! They are made with `dxc -T cs_6_6 -E main -HV 2021 -O3 -Qstrip_reflect -Qstrip_debug -DDARNER_VIEW_HEAP_SIZE=1000000u -I shaders/replace`
//! from `shaders/replace/<hash>.compute.hlsl`, those with `.tabled` with `-DDARNER_PACK_TABLES` too, as `crates/darner-pack/build.rs` makes them.
use super::desc::Stage;

/// Compute programs by hash, each in the forms a pack may have it in.
static RENEWED: [(u64, &[&[u8]]); 8] = [
    (0x002e_93a6_cc2a_a355, &[include_bytes!("../../shaders/programs/002e93a6cc2aa355.dxil")]),
    (0x07c9_3bfb_77fe_cebb, &[include_bytes!("../../shaders/programs/07c93bfb77fecebb.dxil")]),
    (0x0e64_f14f_ae06_0d04, &[include_bytes!("../../shaders/programs/0e64f14fae060d04.dxil")]),
    (0x0e90_505e_ff27_4aa4, &[include_bytes!("../../shaders/programs/0e90505eff274aa4.dxil")]),
    (0x96cc_b14e_f981_fd85, &[include_bytes!("../../shaders/programs/96ccb14ef981fd85.dxil")]),
    (0xdbdb_f362_9872_7135, &[include_bytes!("../../shaders/programs/dbdbf36298727135.dxil")]),
    (0xb1eb_5db3_61c1_0621, &[include_bytes!("../../shaders/programs/b1eb5db361c10621.tabled.dxil"), include_bytes!("../../shaders/programs/b1eb5db361c10621.dxil")]),
    (0xc078_2359_1d4c_66c0, &[include_bytes!("../../shaders/programs/c07823591d4c66c0.tabled.dxil"), include_bytes!("../../shaders/programs/c07823591d4c66c0.dxil")]),
];

fn word(bytes: &[u8], at: usize) -> Option<u32> {
    Some(u32::from_le_bytes(bytes.get(at..at.checked_add(4)?)?.try_into().ok()?))
}

/// A part of a program's container.
fn part<'a>(code: &'a [u8], name: &[u8; 4]) -> Option<&'a [u8]> {
    let parts = word(code, 28)?.min(64) as usize;
    let part = (0..parts).filter_map(|i| word(code, 32 + 4 * i)).map(|at| at as usize).find(|&at| code.get(at..at + 4) == Some(name))?;
    code.get(part + 8..part + 8 + word(code, part + 4)? as usize)
}

/// Whether a program wants a card that traces rays out of it (`D3D_SHADER_REQUIRES_RAYTRACING_TIER_1_1`). A pack for a card without has none.
fn traces(code: &[u8]) -> bool {
    part(code, b"SFI0").and_then(|wants| word(wants, 0)).is_some_and(|wants| wants & 0x10_0000 != 0)
}

/// Resource binding signature of everything a program declares to bind (the `PSV0` part of its container), in order:
/// `[ResType, Space, LowerBound, UpperBound, ResKind, ResFlags]` (where `ResKind`/`ResFlags` come from `PSVResourceBindInfo1`
/// when `entry_size >= 24`, preventing a `Texture2D` from ever matching a `TypedBuffer` at the same register/space).
fn declared(code: &[u8]) -> Option<Vec<[u32; 6]>> {
    let data = part(code, b"PSV0")?;
    let list = 4 + word(data, 0)? as usize;
    let count = word(data, list)? as usize;
    if count == 0 {
        return Some(Vec::new());
    }
    let size = word(data, list + 4)? as usize;
    if size < 16 || count > data.len().saturating_sub(list + 8) / size {
        return None;
    }
    let mut all = (0..count)
        .map(|n| {
            let at = list + 8 + n * size;
            let kind = if size >= 20 { word(data, at + 16)? } else { 0 };
            let flags = if size >= 24 { word(data, at + 20)? } else { 0 };
            Some([word(data, at)?, word(data, at + 4)?, word(data, at + 8)?, word(data, at + 12)?, kind, flags])
        })
        .collect::<Option<Vec<_>>>()?;
    all.sort_unstable();
    Some(all)
}

/// The newer code for program `hash`, of which a pack has `code`.
pub(super) fn of(hash: u64, stage: Stage, code: &[u8]) -> Option<&'static [u8]> {
    if stage != Stage::Compute {
        return None;
    }
    let forms = RENEWED.iter().find(|r| r.0 == hash)?.1;
    let there = declared(code)?;
    forms.iter().copied().find(|new| declared(new).as_ref() == Some(&there) && (traces(code) || !traces(new)))
}

#[cfg(test)]
mod tiles;

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_newer_program_takes_the_place_of_one_that_binds_the_same() {
        for (hash, forms) in RENEWED {
            for (n, form) in forms.iter().enumerate() {
                assert!(form.starts_with(b"DXBC") && u32::from_le_bytes(form[24..28].try_into().unwrap()) as usize == form.len(), "{hash:016x}");
                assert!(!declared(form).unwrap().is_empty());
                // Each form for its own kind of pack, whatever else is in the code there.
                assert_eq!(of(hash, Stage::Compute, form).unwrap().as_ptr(), forms[n].as_ptr(), "{hash:016x}");
            }
            assert!(of(hash, Stage::Pixel, forms[0]).is_none());
        }
    }

    /// The shadows of local lights trace. In a pack for a card without rays that program does not, and stays, though it may bind the same.
    #[test]
    fn a_program_that_traces_takes_no_place_of_one_that_does_not() {
        let tracing: Vec<_> = RENEWED.iter().filter(|(_, forms)| traces(forms[0])).collect();
        assert_eq!(tracing.len(), 5);
        for (hash, forms) in tracing {
            let mut without = forms[0].to_vec();
            let wants = part(&without, b"SFI0").unwrap().as_ptr() as usize - without.as_ptr() as usize;
            without[wants + 2] &= !0x10;
            assert!(!traces(&without) && declared(&without) == declared(forms[0]));
            assert!(of(*hash, Stage::Compute, &without).is_none() && of(*hash, Stage::Compute, forms[0]).is_some(), "{hash:016x}");
        }
    }

    #[test]
    fn one_that_binds_anything_else_stays() {
        let (hash, forms) = RENEWED[0];
        let mut other = forms[0].to_vec();
        let part = other.windows(4).position(|w| w == b"PSV0").unwrap() + 8;
        let list = part + 4 + u32::from_le_bytes(other[part..part + 4].try_into().unwrap()) as usize;
        other[list + 8 + 8] ^= 1;
        assert!(of(hash, Stage::Compute, &other).is_none());
        assert!(of(hash, Stage::Compute, b"no container").is_none());
        assert!(of(hash ^ 1, Stage::Compute, forms[0]).is_none());
        for n in 0..forms[0].len().min(4096) {
            let _ = declared(&forms[0][..n]);
        }
    }

    #[test]
    fn one_with_different_resource_kind_stays() {
        let (hash, forms) = RENEWED[0];
        let mut other = forms[0].to_vec();
        let psv = other.windows(4).position(|w| w == b"PSV0").unwrap() + 8;
        let list = psv + 4 + u32::from_le_bytes(other[psv..psv + 4].try_into().unwrap()) as usize;
        let entry_size = u32::from_le_bytes(other[list + 4..list + 8].try_into().unwrap()) as usize;
        assert!(entry_size >= 24, "expected PSVResourceBindInfo1 (24-byte entries)");
        // Flip ResKind (Texture2D vs TypedBuffer) on the first resource binding while keeping ResType/Space/Register identical.
        other[list + 8 + 16] ^= 1;
        assert!(of(hash, Stage::Compute, &other).is_none());
    }

    /// The pack of this PC has every one of them in a form there is a newer one for.
    #[test]
    #[ignore = "needs the pack of the game's programs"]
    fn every_one_has_its_place_in_the_real_pack() {
        let pack = super::super::pack::Pack::open(&super::super::pack::tests::real()).unwrap();
        for (hash, forms) in RENEWED {
            let program = pack.program(hash, Stage::Compute).unwrap();
            assert!(forms.iter().any(|f| **f == program.code[..]), "{hash:016x}");
        }
    }
}
