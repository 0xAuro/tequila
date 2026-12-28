//! `LARP_RT_STEADY_OBJECTS` (on unless `0`): cars and people at the edge of the ray-traced reflections no longer drop out and come back.
//!
//! The engine's scan for what is visible has one size test that only the ray-traced scene uses ([`TEST`]): the angle an object's radius fills from
//! the camera, against one number for its kind. Below it the object leaves the ray-traced scene, all of it and from one frame to the next, while the
//! picture itself still shows it. There is no fading and no tolerance, and the distance is from the camera as it is in that frame. A standing
//! player's camera sways: through binoculars the distance to a parked car changed by 3 to 4 percent, over and over. A car that stands where its angle
//! is just the number lost its reflection on the wet road for a second or so, and got it back, with nothing passing by.
//!
//! Here an object that was in the ray-traced scene a moment ago stays until its angle is [`STAY`] of the number. To come in it needs the whole number,
//! as before, so nothing comes in earlier or farther away than the engine has it. What the engine leaves out for any other reason stays out.
//!
//! Only what moves is held ([`KINDS`]), which is a few objects at a time. Houses, trees and the like have the same test, and holding those would
//! put many more into a scene that small cards have no room for.
use std::sync::atomic::{AtomicU64, AtomicUsize, Ordering::*};

use super::image;

/// The test: `(phase, batch, distances, groups of four)`. It sets the phase's bit for each object of the batch that is too small.
const TEST: usize = 0x55A_B4F0;
/// Its two calls, both in the scan: with the distance from the camera, and with the way through the openings of an interior.
const CALLS: [(usize, [u8; 5]); 2] = [
    (0x0A_8AE7, [0xe8, 0x04, 0x2a, 0x50, 0x05]),
    (0x0A_8B7C, [0xe8, 0x6f, 0x29, 0x50, 0x05]),
];
/// The engine counts its frames here.
const FRAME: usize = 0x77A_E494;

/// Of a phase: the number of its bit, and an angle in degrees for each kind.
const PHASE_BIT: usize = 0x718;
const PHASE_ANGLES: usize = 0x7A0;
/// Of a batch, each the address of a list with one entry per object: the objects, their kinds (one bit each, from [`KIND_BIT`] on), their radii, the
/// bits of the phases that leave them out, and which of the distances is theirs (those are in another order).
const OBJECTS: usize = 0x08;
const KIND_BITS: usize = 0x28;
const RADII: usize = 0x68;
const LEFT_OUT: usize = 0xB0;
const PLACES: usize = 0xC0;

const KIND_BIT: u32 = 12;
const KIND_MASK: u32 = 0x7FF_F000;
/// People and vehicles, as their constructors number them.
const KINDS: [usize; 2] = [1, 4];

/// How much of the engine's angle is enough to stay: 15 percent less, about 18 percent farther away. The sway needs 4 percent.
const STAY: f32 = 0.85;
/// For how many frames an object counts as having been there a moment ago.
const MOMENT: u64 = 8;

/// What must be there as well: how the test and the scan read all of the above, the frame's count, the two kinds, and that a vehicle's angle in the
/// ray-traced scene's phase is the fifth of the table.
const GUARDS: &[(usize, &[u8])] = &[
    (
        TEST,
        &[
            0x41, 0x57, 0x41, 0x56, 0x41, 0x55, 0x41, 0x54, 0x56, 0x57, 0x55, 0x53, 0x48, 0x81,
            0xec, 0x78, 0x01, 0x00, 0x00,
        ],
    ),
    (0x55A_B5BF, &[0x8a, 0x80, 0x18, 0x07, 0x00, 0x00]),
    (0x55A_B600, &[0x48, 0x8b, 0x87, 0xb0, 0x00, 0x00, 0x00]),
    (0x55A_B61F, &[0x4c, 0x8b, 0x47, 0x28]),
    (
        0x55A_B73B,
        &[
            0xc5, 0x7a, 0x10, 0xa4, 0x8a, 0xa0, 0x07, 0x00, 0x00, 0x48, 0x8b, 0x4f, 0x68, 0x48,
            0x8b, 0x97, 0xc0, 0x00, 0x00, 0x00, 0xc5, 0xfa, 0x10, 0x34, 0x81, 0x48, 0x8b, 0x44,
            0x24, 0x48, 0x48, 0x8b, 0x4c, 0x24, 0x38, 0x8b, 0x04, 0x82, 0xc5, 0xfa, 0x10, 0x0c,
            0x81,
        ],
    ),
    // (The scan packs a batch into another: an object, its radius and its kind go to one place, and where they were goes to the last list.)
    (0x009_75F9, &[0x49, 0x8b, 0x74, 0x24, 0x68]),
    (0x009_7636, &[0x49, 0x8b, 0x5c, 0x24, 0x08]),
    (
        0x009_76B0,
        &[0x49, 0x8b, 0xbc, 0x24, 0xc0, 0x00, 0x00, 0x00],
    ),
    (0x0A_5DD8, &[0x4d, 0x8b, 0x85, 0x90, 0x00, 0x00, 0x00]),
    (0x267_86C9, &[0xff, 0x05, 0xc5, 0x5d, 0x13, 0x05]),
    (
        0x0B4_A348,
        &[0x66, 0xc7, 0x81, 0x9a, 0x00, 0x00, 0x00, 0x01, 0x00],
    ),
    (
        0x0F3_DF05,
        &[0x66, 0xc7, 0x86, 0x9a, 0x00, 0x00, 0x00, 0x04, 0x00],
    ),
    (0x0A1_EEB5, &[0x80, 0x8e, 0x0d, 0x07, 0x00, 0x00, 0x10]),
    (
        0x0A1_EF43,
        &[
            0xc5, 0xfa, 0x10, 0x57, 0x10, 0xc5, 0xea, 0x59, 0x15, 0xf0, 0x9f, 0x12, 0x0a,
        ],
    ),
    (
        0x0A1_EF5D,
        &[0xc5, 0xfa, 0x11, 0x96, 0xb0, 0x07, 0x00, 0x00],
    ),
];

const SETS: usize = 1024;
const WAYS: usize = 4;
/// The low bits of an entry are the frame, the others say whose it is.
const FRAME_BITS: u32 = 14;
const FRAMES: u64 = (1 << FRAME_BITS) - 1;

/// Who was in the ray-traced scene, and in which frame last. The scan runs on many threads at once, each with objects of its own. If two want the
/// same place, one of them goes unnoted for a frame, which leaves that object to the engine's test.
struct Memory([AtomicU64; SETS * WAYS]);

/// One object, in one phase, at one of the calls.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
struct Who(u64);

impl Who {
    /// (Addresses have 47 bits and the engine's objects are aligned to 16 bytes.)
    fn new(object: usize, call: usize, phase_bit: u32) -> Self {
        let whose = (object as u64 >> 4) << 7 | (call as u64 & 1) << 6 | u64::from(phase_bit & 63);
        Self(whose << FRAME_BITS)
    }

    /// (Objects lie at even distances in the engine's pools, which one multiplication leaves in heaps. The mixing is MurmurHash3's.)
    fn set(self) -> usize {
        let mut mixed = self.0 ^ self.0 >> 33;
        mixed = mixed.wrapping_mul(0xFF51_AFD7_ED55_8CCD);
        mixed ^= mixed >> 33;
        mixed = mixed.wrapping_mul(0xC4CE_B9FE_1A85_EC53);
        (mixed ^ mixed >> 33) as usize % SETS
    }
}

fn age(entry: u64, now: u64) -> u64 {
    now.wrapping_sub(entry) & FRAMES
}

impl Memory {
    const fn new() -> Self {
        Self([const { AtomicU64::new(0) }; SETS * WAYS])
    }

    fn places(&self, who: Who) -> &[AtomicU64] {
        &self.0[who.set() * WAYS..][..WAYS]
    }

    fn was_there(&self, who: Who, now: u64) -> bool {
        self.places(who)
            .iter()
            .map(|place| place.load(Relaxed))
            .any(|entry| entry & !FRAMES == who.0 && age(entry, now) <= MOMENT)
    }

    /// Left for being too small: from then on it is one that never was there.
    fn is_gone(&self, who: Who) {
        for place in self.places(who) {
            let entry = place.load(Relaxed);
            if entry & !FRAMES == who.0 {
                let _ = place.compare_exchange(entry, 0, Relaxed, Relaxed);
            }
        }
    }

    fn is_there(&self, who: Who, now: u64) {
        let new = who.0 | now & FRAMES;
        let mut oldest: Option<(&AtomicU64, u64)> = None;
        for place in self.places(who) {
            let entry = place.load(Relaxed);
            if entry & !FRAMES == who.0 {
                return place.store(new, Relaxed);
            }
            // (An empty place is older than any.)
            let older = |than: u64| than != 0 && (entry == 0 || age(entry, now) > age(than, now));
            if oldest.is_none_or(|(_, than)| older(than)) {
                oldest = Some((place, entry));
            }
        }
        if let Some((place, entry)) = oldest {
            let _ = place.compare_exchange(entry, new, Relaxed, Relaxed);
        }
    }
}

static BASE: AtomicUsize = AtomicUsize::new(0);
static MEMORY: Memory = Memory::new();
static HELD: AtomicU64 = AtomicU64::new(0);

/// Whether an object that was there a moment ago may stay, by the engine's angle for its kind.
fn may_stay(radius: f32, distance: f32, angle: f32) -> bool {
    radius > 0.0 && radius.atan2(distance).to_degrees() >= angle * STAY
}

unsafe extern "system" fn from_the_camera(
    phase: usize,
    batch: usize,
    distances: *const f32,
    groups: i32,
) {
    // SAFETY: the engine's own arguments, passed on.
    unsafe { test(0, phase, batch, distances, groups) }
}

unsafe extern "system" fn through_the_openings(
    phase: usize,
    batch: usize,
    distances: *const f32,
    groups: i32,
) {
    // SAFETY: the engine's own arguments, passed on.
    unsafe { test(1, phase, batch, distances, groups) }
}

/// The engine's test, and then those back in that may stay.
///
/// # Safety
/// The arguments are those of a call of [`TEST`], in the program [`install`] was given.
unsafe fn test(call: usize, phase: usize, batch: usize, distances: *const f32, groups: i32) {
    /// More at the edge in one batch than this are left to the engine.
    const MOST: usize = 64;
    let base = BASE.load(Acquire);
    // SAFETY: the function whose calls came here, and what it reads itself: the phase's bit and angles, and the batch's lists, which have four
    // entries for each group. The batch is the calling thread's own.
    unsafe {
        let engines: unsafe extern "system" fn(usize, usize, *const f32, i32) =
            std::mem::transmute(base + TEST);
        let list = |at: usize| ((batch + at) as *const usize).read();
        let entries = usize::try_from(groups).unwrap_or(0) * 4;
        let (objects, kinds) = (list(OBJECTS) as *const usize, list(KIND_BITS) as *const u32);
        let left_out = list(LEFT_OUT) as *mut u64;
        let phase_bit = u32::from(((phase + PHASE_BIT) as *const u8).read()) & 63;
        let bit = 1u64 << phase_bit;
        let now = u64::from(((base + FRAME) as *const u32).read_volatile());
        let ours = |i: usize| {
            let kind = kinds.add(i).read() & KIND_MASK;
            let kind = KINDS
                .into_iter()
                .find(|k| kind == 1 << (KIND_BIT + *k as u32))?;
            let object = objects.add(i).read();
            (object != 0 && left_out.add(i).read() & bit == 0)
                .then(|| (kind, Who::new(object, call, phase_bit)))
        };

        let (mut stay, mut n) = ([0usize; MOST], 0);
        for i in 0..entries {
            let Some((kind, who)) = ours(i) else { continue };
            let angle = ((phase + PHASE_ANGLES) as *const f32).add(kind).read();
            let radius = (list(RADII) as *const f32).add(i).read();
            let place = (list(PLACES) as *const u32).add(i).read();
            let distance = distances.add(place as usize).read();
            if !may_stay(radius, distance, angle) {
                MEMORY.is_gone(who);
            } else if n < MOST && MEMORY.was_there(who, now) {
                stay[n] = i;
                n += 1;
            }
        }
        engines(phase, batch, distances, groups);
        for &i in &stay[..n] {
            let bits = left_out.add(i).read();
            if bits & bit != 0 {
                left_out.add(i).write(bits & !bit);
                let held = HELD.fetch_add(1, Relaxed) + 1;
                if held.is_power_of_two() {
                    tracing::info!(
                        held,
                        "ray tracing: an object at the edge of the reflections stays in them"
                    );
                }
            }
        }
        for i in 0..entries {
            if let Some((_, who)) = ours(i) {
                MEMORY.is_there(who, now);
            }
        }
    }
}

/// # Safety
/// The program of this build is mapped at `base` and nothing of it runs yet.
pub(super) unsafe fn install(hash: &str, base: usize) {
    if hash != image::BUILD || !super::enabled("LARP_RT_STEADY_OBJECTS") {
        return;
    }
    let calls = CALLS.iter().map(|(rva, code)| (*rva, &code[..]));
    if let Some((rva, _)) = GUARDS
        .iter()
        .copied()
        .chain(calls)
        .find(|(rva, code)| !image::matches(base, *rva, code))
    {
        tracing::warn!(
            "ray tracing: objects at the edge of the reflections come and go, other code at title+{rva:#x}"
        );
        return;
    }
    BASE.store(base, Release);
    let ours = [
        from_the_camera as *const () as usize,
        through_the_openings as *const () as usize,
    ];
    for ((rva, code), ours) in CALLS.iter().zip(ours) {
        // SAFETY: by contract; both take what the function they stand in for takes, and either works without the other.
        if let Err(why) = unsafe { larp_loader::call_site(base + rva, code, ours) } {
            tracing::warn!(
                "ray tracing: objects at the edge of the reflections come and go, title+{rva:#x}: {why}"
            );
            return;
        }
    }
    tracing::info!("ray tracing: cars and people at the edge of the reflections stay in them");
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn there_a_moment_ago_and_no_longer() {
        let (memory, who) = (Memory::new(), Who::new(0x1_4000_1230, 0, 5));
        assert!(!memory.was_there(who, 0));
        memory.is_there(who, 100);
        assert!(memory.was_there(who, 100) && memory.was_there(who, 100 + MOMENT));
        assert!(!memory.was_there(who, 101 + MOMENT));
        // Noted again, it is there again, and the frame's count may run over.
        memory.is_there(who, FRAMES);
        assert!(memory.was_there(who, FRAMES + 1 + 3));
        assert!(!memory.was_there(who, FRAMES + 1 + MOMENT));
        // Gone is gone, however short ago it was there.
        memory.is_there(who, 200);
        memory.is_gone(who);
        assert!(!memory.was_there(who, 200));
    }

    #[test]
    fn others_are_others() {
        let memory = Memory::new();
        let who = Who::new(0x7FFF_FFFF_FFF0, 0, 5);
        memory.is_there(who, 7);
        for other in [
            Who::new(0x7FFF_FFFF_FFE0, 0, 5),
            Who::new(0x7FFF_FFFF_FFF0, 1, 5),
            Who::new(0x7FFF_FFFF_FFF0, 0, 6),
            Who::new(0x3FFF_FFFF_FFF0, 0, 5),
        ] {
            assert_ne!(other, who);
            assert!(!memory.was_there(other, 7));
        }
        assert!(memory.was_there(who, 7));
    }

    /// As many cars and people as the engine can have at once, and then as many others, all find a place, but for a few: however far apart the
    /// engine's pools have them.
    #[test]
    fn there_is_room() {
        for apart in [0x10, 0x800, 0x1230, 0x1FF0, 0x2B40, 0x3000, 0x8000] {
            let memory = Memory::new();
            for (from, now) in [(0x2_0000_0000, 50), (0x3_0000_0000, 60)] {
                let all: Vec<_> = (0..512).map(|i| Who::new(from + i * apart, 0, 9)).collect();
                all.iter().for_each(|who| memory.is_there(*who, now));
                let there = all.iter().filter(|who| memory.was_there(**who, now));
                let there = there.count();
                assert!(there >= 508, "{there}, {apart:#x} apart");
            }
        }
    }

    #[test]
    fn stays_down_to_its_share_of_the_angle() {
        // Three degrees, a car of 2.3 m: the engine drops it at 43.9 m, and here it goes at 51.7 m.
        let at = |distance| may_stay(2.3, distance, 3.0);
        assert!(at(43.0) && at(44.5) && at(51.5));
        assert!(!at(52.0) && !at(400.0));
        assert!(!may_stay(0.0, 1.0, 3.0) && !may_stay(f32::NAN, 1.0, 3.0));
        assert!(!may_stay(2.3, f32::NAN, 3.0));
    }

    /// The scan's arguments, as large as the engine reads them.
    #[repr(align(64))]
    struct Scan {
        left_out: [u64; 8],
        objects: [usize; 8],
        kinds: [u32; 8],
        others: [u32; 8],
        radii: [f32; 8],
        places: [u32; 8],
        distances: [f32; 8],
        batch: [usize; 0x100 / 8],
        phase: [u32; 0x800 / 4],
    }

    impl Scan {
        const BIT: u8 = 37;

        fn new() -> Box<Self> {
            // SAFETY: numbers alone.
            let mut scan: Box<Self> = Box::new(unsafe { std::mem::zeroed() });
            scan.places = std::array::from_fn(|i| 7 - i as u32);
            scan.phase[PHASE_BIT / 4] = Self::BIT.into();
            // Kind 0 has 1.5 degrees, kind 1 has 2, and so on.
            for kind in 0..15 {
                scan.phase[PHASE_ANGLES / 4 + kind] = (1.5 + 0.5 * kind as f32).to_bits();
            }
            scan.batch[OBJECTS / 8] = scan.objects.as_ptr() as usize;
            scan.batch[0x20 / 8] = scan.others.as_ptr() as usize;
            scan.batch[KIND_BITS / 8] = scan.kinds.as_ptr() as usize;
            scan.batch[RADII / 8] = scan.radii.as_ptr() as usize;
            scan.batch[LEFT_OUT / 8] = scan.left_out.as_ptr() as usize;
            scan.batch[PLACES / 8] = scan.places.as_ptr() as usize;
            scan
        }

        /// One object, with its size as a share of its kind's angle.
        fn put(&mut self, i: usize, object: usize, kind: usize, share: f32) {
            let angle = f32::from_bits(self.phase[PHASE_ANGLES / 4 + kind]) * share;
            self.objects[i] = object;
            self.kinds[i] = 1 << (KIND_BIT + kind as u32) | 0x123;
            self.radii[i] = 2.3;
            self.distances[self.places[i] as usize] = 2.3 / angle.to_radians().tan();
        }

        /// Which of them the ray-traced scene has.
        fn run(&mut self, call: unsafe extern "system" fn(usize, usize, *const f32, i32)) -> u8 {
            // (Another phase's bit is not ours to touch.)
            self.left_out = [1; 8];
            // SAFETY: lists of two groups.
            unsafe {
                call(
                    self.phase.as_ptr() as usize,
                    self.batch.as_ptr() as usize,
                    self.distances.as_ptr(),
                    2,
                )
            };
            let mut there = 0;
            for (i, bits) in self.left_out.iter().enumerate() {
                assert_eq!(bits & !(1 << Self::BIT), 1);
                there |= u8::from(*bits == 1) << i;
            }
            there
        }
    }

    unsafe extern "system" fn atan2(y: f32, x: f32) -> f32 {
        y.atan2(x)
    }

    /// The engine's own test, with a car that stands where its angle is just the number and a camera that sways by two percent each way: the engine
    /// drops the car and takes it back with every sway, and here it stays.
    #[test]
    #[ignore = "needs the game's program (TEQUILA_TEST_PROGRAM)"]
    fn a_swaying_camera_drops_nothing() {
        const ATAN2: usize = 0x679_4620;
        type Test = unsafe extern "system" fn(usize, usize, *const f32, i32);
        let base = super::super::program_tests::lay_out().base;
        // SAFETY: the test's own image; its import of the function is not filled in.
        let engines: Test = unsafe {
            ((base + ATAN2) as *mut usize).write(atan2 as *const () as usize);
            std::mem::transmute(base + TEST)
        };
        // SAFETY: nothing of the image runs.
        unsafe { install("another build", base) };
        assert!(
            CALLS
                .iter()
                .all(|(rva, code)| image::matches(base, *rva, code))
        );
        // SAFETY: the same.
        unsafe { install(image::BUILD, base) };
        // SAFETY: where the two calls go now.
        let [ours, openings]: [Test; 2] = CALLS.map(|(rva, _)| unsafe {
            assert_eq!(((base + rva) as *const u8).read(), 0xe8);
            let to = ((base + rva + 1) as *const i32).read_unaligned();
            std::mem::transmute((base + rva + 5).wrapping_add_signed(to as isize))
        });
        // SAFETY: the test's own image.
        let turn = || unsafe {
            let frame = (base + FRAME) as *mut u32;
            frame.write(frame.read() + 1);
        };
        let (car, person, house) = (0x1_2340_0000, 0x1_2350_0000, 0x1_2360_0000);
        let mut scan = Scan::new();
        let frames = |scan: &mut Scan, call: Test, shares: &[f32]| -> Vec<u8> {
            let run = |share: &f32| {
                turn();
                scan.put(0, car, 4, *share);
                scan.put(5, person, 1, *share);
                scan.put(6, house, 0, *share);
                // (A group's other places: nothing, far away.)
                for i in [1, 2, 3, 4, 7] {
                    scan.put(i, 0, 0, 0.01);
                }
                scan.run(call)
            };
            shares.iter().map(run).collect()
        };
        const ALL: u8 = 1 | 1 << 5 | 1 << 6;
        const MOVING: u8 = 1 | 1 << 5;
        let sway = [1.02, 1.01, 0.99, 0.98, 0.99, 1.01, 1.02, 0.98, 1.02];
        let comes_and_goes = [ALL, ALL, 0, 0, 0, ALL, ALL, 0, ALL];
        assert_eq!(frames(&mut scan, engines, &sway), comes_and_goes);
        let stays = comes_and_goes.map(|there| there | MOVING);
        assert_eq!(frames(&mut scan, ours, &sway), stays);
        assert_eq!(HELD.load(Relaxed), 8);

        // It goes when it is clearly too small, and then needs the whole angle to come back.
        let away = [0.9, 0.86, 0.84, 0.86, 0.84, 0.99, 1.01, 0.99];
        let gone = [MOVING, MOVING, 0, 0, 0, 0, ALL, MOVING];
        assert_eq!(frames(&mut scan, ours, &away), gone);

        // One the engine has not let in never comes in by this, and the two calls do not know of each other.
        (0..=MOMENT).for_each(|_| turn());
        assert_eq!(frames(&mut scan, ours, &[0.99, 0.95, 0.9]), [0, 0, 0]);
        assert_eq!(frames(&mut scan, ours, &[1.01]), [ALL]);
        assert_eq!(
            frames(&mut scan, openings, &[0.99, 1.01, 0.9]),
            [0, ALL, MOVING]
        );

        // What another test has left out stays out.
        turn();
        scan.put(0, car, 4, 1.5);
        scan.left_out = [1 << Scan::BIT; 8];
        // SAFETY: lists of two groups.
        unsafe {
            ours(
                scan.phase.as_ptr() as usize,
                scan.batch.as_ptr() as usize,
                scan.distances.as_ptr(),
                2,
            )
        };
        assert_eq!(scan.left_out, [1 << Scan::BIT; 8]);
        // Nothing to look at is nothing to do.
        // SAFETY: no group.
        unsafe {
            ours(
                scan.phase.as_ptr() as usize,
                scan.batch.as_ptr() as usize,
                scan.distances.as_ptr(),
                0,
            )
        };
    }
}
