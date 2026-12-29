// Adapted from larp-more-better v0.9.0, GPL-3.0-or-later
pub fn needed() -> bool {
    super::switches::pt_sun_enabled()
}

pub const MAIN_DEPTH_ENTRY: u32 = 37;

// Tiled sun shadow passes (CS_ShadowRenderTiledCascades and CS_ShadowRenderTiledMisc)
// always run on Series X / Series S and bind the global cloud shadow map (table 0, entry 39),
// cloud parameters (table 0, entry 9), and world-space cloud projection (table 1, entry 7).
const TILED_HASHES: [u64; 3] = [
    0x191ecaed66eea3b1,
    0x65de113e23fa4fdd,
    0x804b342cb4b9d1e9,
];

const HASHES: [u64; 28] = [
    0x1250dc0656b3c091,
    0x17829ac71aab4e8d,
    0x221925bf9ed4e06e,
    0x22f3f0f74693bff9,
    0x43ce3255529b200a,
    0x534b3645dd344ab2,
    0x693d1d787d4a22eb,
    0x7ec122fc9eedf367,
    0x813783478ebb80e6,
    0x881646f629ed5b13,
    0x9701445db7a7e2f9,
    0x9ad3577822ed8af2,
    0xa0544eac81df1fc8,
    0xa1b20bc47e3c9597,
    0xa41f0b553a07e79d,
    0xa96bb7e19625fc8d,
    0xafeea48bbb9913ad,
    0xb1e1f8b58b12a8bb,
    0xba263b6ab4b6d619,
    0xc2d3fdeffa839418,
    0xd4c32d1ea3b676be,
    0xd50c03da6d935d87,
    0xe8c962358d862e3f,
    0xe9c39e7efe3c508d,
    0xf656e96a62bb116b,
    0xfb515ca95d694c18,
    0xff6a098566877642,
    0xffd9788ba9fec033,
];

pub fn trace(hash: &str) -> Option<&str> {
    let key = u64::from_str_radix(hash, 16).ok()?;
    HASHES.binary_search(&key).ok().map(|_| hash)
}

use crate::render::{
    engine::Pipe,
    frames, hooks,
    recorder::{Recorder, Renderer},
    records::Says,
    textures::Tex,
};
use std::sync::{Arc, Mutex};

// The four distant shadow trace variants do not bind the local cloud shadow
// projection or map. Preserve cloud inputs captured by the main RT shadow pass.
const DISTANT_HASHES: [u64; 4] = [
    0x17829ac71aab4e8d,
    0xa1b20bc47e3c9597,
    0xafeea48bbb9913ad,
    0xe8c962358d862e3f,
];

#[derive(Default, Clone, Copy)]
struct CloudInputs {
    buffers: [(u64, u64); 2],
    texture: u32,
    bounce9: u32,
}

#[derive(Default, Clone, Copy)]
pub(super) struct Inputs {
    pub buffers: [(u64, u64); 4],
    pub textures: [u32; 3],
    pub cloud_buffers: [(u64, u64); 2],
    pub cloud_texture: u32,
    pub cloud_world: bool,
    pub bounce: [u32; 10],
}
static INPUTS: Mutex<[Option<(u32, u64, Inputs)>; 2]> = Mutex::new([None; 2]);
static WORLD_CLOUDS: Mutex<Option<(u64, CloudInputs)>> = Mutex::new(None);
static IC: Mutex<Option<(u64, [u32; 4])>> = Mutex::new(None);

/// Capture only the verified compute programs. Never alter the title dispatch.
/// # Safety
/// Immediately after the dispatch on its recording thread, like Recorder::says.
pub(in crate::render) unsafe fn capture(rec: &mut Recorder, pipe: Pipe) {
    let Some(hash) = rec.hashes()[0] else { return };
    let cache = hash == 0xb957ea3d24638c72;
    let tiled = TILED_HASHES.binary_search(&hash).is_ok();
    if !cache && !tiled && HASHES.binary_search(&hash).is_err() {
        return;
    }
    if !super::hit_scene_needed() {
        return;
    }
    let r = rec.renderer();
    let slot = |rec: &mut Recorder, table, entry| {
        // SAFETY: the current table remains valid for this call.
        unsafe { rec.record_at(pipe, table, entry) }
            .and_then(hooks::pt_slot)
            .map(|s| r.views.of(s))
            .unwrap_or_default()
    };
    if cache {
        let slots = [20, 22, 8, 65].map(|entry| slot(rec, 0, entry));
        *IC.lock().unwrap_or_else(|e| e.into_inner()) = Some((frames::now(), slots));
        return;
    }
    if tiled {
        let cloud_buf = unsafe { rec.bytes_at(pipe, 0, 9) };
        let cloud_proj = unsafe { rec.bytes_at(pipe, 1, 7) };
        let cloud_tex = slot(rec, 0, 39);
        let bounce9 = slot(rec, 0, 9);
        if let (Some(buf), Some(proj)) = (cloud_buf, cloud_proj)
            && cloud_tex != 0
        {
            *WORLD_CLOUDS.lock().unwrap_or_else(|e| e.into_inner()) = Some((
                frames::now(),
                CloudInputs {
                    buffers: [buf, proj],
                    texture: cloud_tex,
                    bounce9,
                },
            ));
        }
        return;
    }
    let Some(Says::Shader { resource, .. }) = (unsafe { rec.says(pipe, 0, MAIN_DEPTH_ENTRY) }) else {
        return;
    };
    let Some(depth) = r.textures.get(resource.object) else {
        return;
    };
    let now = frames::now();
    let mut slots = INPUTS.lock().unwrap_or_else(|e| e.into_inner());
    let at = slots
        .iter()
        .position(|x| x.is_some_and(|(id, _, _)| id == depth.id))
        .unwrap_or_else(|| usize::from(slots[1].map(|s| s.1) < slots[0].map(|s| s.1)));
    let prev = slots[at]
        .filter(|(id, frame, _)| *id == depth.id && now.abs_diff(*frame) <= 1)
        .map(|(_, _, inputs)| inputs);
    let mut inputs = Inputs::default();
    for (i, entry) in [70, 10, 1, 21].into_iter().enumerate() {
        if let Some((address, bytes)) = unsafe { rec.bytes_at(pipe, 0, entry) } {
            inputs.buffers[i] = (address, bytes);
        }
    }
    inputs.textures = [45, 43, 25].map(|entry| slot(rec, 0, entry));
    if DISTANT_HASHES.binary_search(&hash).is_err() {
        let cloud_buf = unsafe { rec.bytes_at(pipe, 0, 9) };
        let cloud_proj = unsafe { rec.bytes_at(pipe, 1, 15) };
        let cloud_tex = slot(rec, 0, 39);
        if let (Some(buf), Some(proj)) = (cloud_buf, cloud_proj)
            && cloud_tex != 0
        {
            inputs.cloud_buffers = [buf, proj];
            inputs.cloud_texture = cloud_tex;
            inputs.cloud_world = false;
        }
        let bounce9 = slot(rec, 0, 9);
        if bounce9 != 0 {
            inputs.bounce[9] = bounce9;
        }
    }
    if inputs.cloud_texture == 0
        && let Some(prev) = prev
    {
        inputs.cloud_buffers = prev.cloud_buffers;
        inputs.cloud_texture = prev.cloud_texture;
        inputs.cloud_world = prev.cloud_world;
        if inputs.bounce[9] == 0 {
            inputs.bounce[9] = prev.bounce[9];
        }
    }
    slots[at] = Some((depth.id, now, inputs));
}

pub(super) fn for_depth(r: &Renderer, depth: u32, used: &mut Vec<Arc<Tex>>) -> Inputs {
    let now = frames::now();
    let mut live = INPUTS
        .lock()
        .unwrap_or_else(|e| e.into_inner())
        .iter()
        .flatten()
        .find(|(id, frame, _)| *id == depth && now.abs_diff(*frame) <= 1)
        .map(|v| v.2)
        .unwrap_or_default();
    if live.cloud_texture == 0
        && let Some((frame, clouds)) = *WORLD_CLOUDS.lock().unwrap_or_else(|e| e.into_inner())
        && now.abs_diff(frame) <= 2
    {
        live.cloud_buffers = clouds.buffers;
        live.cloud_texture = clouds.texture;
        live.cloud_world = true;
        if live.bounce[9] == 0 {
            live.bounce[9] = clouds.bounce9;
        }
    }
    if let Some((frame, ic)) = *IC.lock().unwrap_or_else(|e| e.into_inner())
        && now.abs_diff(frame) <= 4
    {
        live.bounce[..4].copy_from_slice(&ic);
    }
    let surfaces = used.len();
    for slot in live
        .textures
        .iter_mut()
        .chain([&mut live.cloud_texture, &mut live.bounce[3]])
    {
        if *slot == 0 {
            continue;
        }
        let Some((_, _, tex)) = r.views.texture_shown(*slot) else {
            *slot = 0;
            continue;
        };
        if let Some(tex) = tex {
            if used.iter().take(surfaces).any(|t| t.id == tex.id) {
                *slot = 0;
                continue;
            }
            if !used.iter().any(|t| t.id == tex.id) {
                used.push(tex);
            }
        }
    }
    live
}

pub fn has_cache() -> bool {
    IC.lock()
        .unwrap_or_else(|e| e.into_inner())
        .is_some_and(|(f, slots)| frames::now().abs_diff(f) <= 4 && !slots.contains(&0))
}

pub(super) fn reset() {
    *INPUTS.lock().unwrap_or_else(|e| e.into_inner()) = [None; 2];
    *WORLD_CLOUDS.lock().unwrap_or_else(|e| e.into_inner()) = None;
    *IC.lock().unwrap_or_else(|e| e.into_inner()) = None;
}
