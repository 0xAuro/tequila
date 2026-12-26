//! Adapter selection and CPU-visible VRAM checks shared by the isolated native-card
//! process and Native's render/cvv.rs. This module must have no launcher or game state.
//! From Darner's native/card.rs and nvapi.rs (GPL-3.0-or-later).

use std::ffi::c_void;
use std::sync::OnceLock;

use windows::Win32::Graphics::Direct3D12::*;
use windows::Win32::Graphics::Dxgi::*;
use windows::core::{GUID, Interface};

pub(crate) const NVIDIA: u32 = 0x10de;

/// The two choices needed before a device exists. Match Native settings' last valid
/// value and environment precedence without initializing the game or writing a profile.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub(crate) struct Options {
    pub(crate) cvv: bool,
    pub(crate) adapter: Option<usize>,
}

fn toggle(value: &str) -> Option<bool> {
    match value.trim().to_ascii_lowercase().as_str() {
        "on" => Some(true),
        "off" => Some(false),
        n => {
            let n = n.parse::<f64>().ok()?;
            [0.0, 1.0].into_iter().find(|v| (v - n).abs() < 1e-4).map(|v| v == 1.0)
        }
    }
}

fn number(value: &str, max: usize) -> Option<usize> {
    let n = value.trim().trim_start_matches('#').parse::<f64>().ok()?;
    (1..=max).find(|&i| (i as f64 - n).abs() < 1e-4)
}

pub(crate) fn options(text: &str, cvv: Option<&str>, adapter: Option<&str>) -> Options {
    let mut out = Options::default();
    let text = if text.contains('\0') { "" } else { text };
    for line in text.trim_start_matches('\u{feff}').lines() {
        let Some((key, value)) = line.split_once('=') else { continue };
        let key = key.trim();
        // In "adapter = #2" the first hash belongs to the choice.
        let value = value.trim_start();
        let value = if key == "adapter" { value.strip_prefix('#').unwrap_or(value) } else { value };
        let value = value.split([';', '#']).next().unwrap_or_default().trim();
        let reset = value.eq_ignore_ascii_case("default");
        match key {
            "nvapi_cvv" if reset => out.cvv = false,
            "nvapi_cvv" => out.cvv = toggle(value).unwrap_or(out.cvv),
            "adapter" if reset => out.adapter = None,
            "adapter" => out.adapter = number(value, 4).or(out.adapter),
            _ => {}
        }
    }
    if let Some(value) = cvv {
        out.cvv = match value.trim().to_ascii_lowercase().as_str() {
            "yes" | "true" => true,
            "no" | "false" => false,
            _ => toggle(value).unwrap_or(out.cvv),
        };
    }
    out.adapter = adapter.and_then(|v| number(v, 16)).or(out.adapter);
    out
}

/// Boot-local identity. Never put this in a persistent pipeline/cache key.
pub(crate) const ADAPTER_LUID: &str = "LARP_PC_ADAPTER_LUID";

pub(crate) fn luid(id: windows::Win32::Foundation::LUID) -> u64 {
    (id.HighPart as u64) << 32 | u64::from(id.LowPart)
}

pub(crate) fn parse_luid(text: &str) -> Result<u64, String> {
    let text = text.trim();
    if text.len() == 16 && text.bytes().all(|c| c.is_ascii_hexdigit()) {
        return u64::from_str_radix(text, 16).map_err(|e| e.to_string());
    }
    Err(format!("invalid {ADAPTER_LUID} (expected 16 hex digits)"))
}

/// Of cards with these names and this much memory, the places of those a player can choose: each name once, and none that has next to nothing of its
/// own while another has. (From Darner's `adapter.rs`, GPL-3.0-or-later.)
pub(crate) fn listed(cards: &[(String, u64)]) -> Vec<usize> {
    const ENOUGH: u64 = 2 << 30;
    let first = |i: usize| cards[..i].iter().all(|(name, _)| *name != cards[i].0);
    let large: Vec<_> = (0..cards.len()).filter(|&i| cards[i].1 >= ENOUGH && first(i)).collect();
    if large.is_empty() { (0..cards.len()).filter(|&i| first(i)).collect() } else { large }
}

pub(crate) fn named(cards: &[(IDXGIAdapter1, DXGI_ADAPTER_DESC1)]) -> Vec<(String, u64)> {
    cards.iter().map(|(_, said)| (name_of(said), said.DedicatedVideoMemory as u64)).collect()
}

pub(crate) fn name_of(said: &DXGI_ADAPTER_DESC1) -> String {
    String::from_utf16_lossy(&said.Description).trim_end_matches('\0').trim().to_owned()
}

/// Keep the menu's numbering in DXGI order. A preference is a first try, while
/// a LUID from a successful preflight is binding, even if enumeration changed.
fn order(cards: &[(String, u64)], ids: &[u64], which: Option<usize>, pin: Option<u64>) -> Result<Vec<usize>, String> {
    if let Some(id) = pin {
        return ids.iter().position(|&found| found == id).map(|i| vec![i])
            .ok_or_else(|| format!("the selected adapter (LUID {id:016x}) is no longer available"));
    }
    let mut order: Vec<_> = (0..cards.len()).collect();
    // Prefer substantial dedicated memory, preserving Windows' ordering within each group.
    order.sort_by_key(|&i| cards[i].1 < 2 << 30);
    if let Some(n) = which {
        let choice = n.checked_sub(1).and_then(|i| listed(cards).get(i).copied());
        match choice.and_then(|choice| order.iter().position(|&i| i == choice)) {
            Some(i) => order[..=i].rotate_right(1),
            None => tracing::warn!("PC renderer: no card #{n} on this PC, trying the available adapters"),
        }
    }
    Ok(order)
}

/// The cards of this PC, the one Windows (or the player, in its settings) wants for a game first.
pub(crate) fn cards() -> Result<Vec<(IDXGIAdapter1, DXGI_ADAPTER_DESC1)>, String> {
    // SAFETY: plain creations and queries.
    unsafe {
        let factory: IDXGIFactory6 = CreateDXGIFactory2(DXGI_CREATE_FACTORY_FLAGS(0)).map_err(|e| format!("the list of graphics cards: {e}"))?;
        let all = (0..).map_while(|i| factory.EnumAdapterByGpuPreference::<IDXGIAdapter1>(i, DXGI_GPU_PREFERENCE_HIGH_PERFORMANCE).ok());
        Ok(all
            .filter_map(|card| card.GetDesc1().ok().map(|said| (card, said)))
            // (Windows lists a program that draws on the processor among them.)
            .filter(|(_, said)| said.Flags & DXGI_ADAPTER_FLAG_SOFTWARE.0 as u32 == 0)
            .collect())
    }
}

pub(crate) fn in_turn(which: Option<usize>) -> Result<Vec<(IDXGIAdapter1, DXGI_ADAPTER_DESC1)>, String> {
    let all = cards()?;
    let ids: Vec<_> = all.iter().map(|(_, desc)| luid(desc.AdapterLuid)).collect();
    let pin = std::env::var_os(ADAPTER_LUID).map(|s| parse_luid(&s.to_string_lossy())).transpose()?;
    let order = order(&named(&all), &ids, which, pin)?;
    Ok(order.into_iter().map(|i| all[i].clone()).collect())
}

/// RtlGetVersion reports the installed build even without a compatibility manifest.
fn windows_build() -> Option<u32> {
    use windows_sys::Win32::System::SystemInformation::OSVERSIONINFOW;
    #[link(name = "ntdll")]
    unsafe extern "system" {
        fn RtlGetVersion(version: *mut OSVERSIONINFOW) -> i32;
    }
    let mut version = OSVERSIONINFOW { dwOSVersionInfoSize: size_of::<OSVERSIONINFOW>() as u32, ..Default::default() };
    // SAFETY: a writable, sized OSVERSIONINFOW for the duration of the call.
    (unsafe { RtlGetVersion(&mut version) } >= 0).then_some(version.dwBuildNumber)
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum WindowsUpload {
    Supported,
    Missing,
    QueryFailed(i32),
    Masked,
}

pub(crate) fn windows_upload(device: &ID3D12Device) -> WindowsUpload {
    static MASKED: OnceLock<bool> = OnceLock::new();
    if *MASKED.get_or_init(|| std::env::var("LARP_PC_RENDER_GPU_UPLOAD").is_ok_and(|v| matches!(v.trim(), "0" | "off"))) {
        return WindowsUpload::Masked;
    }
    let mut said = D3D12_FEATURE_DATA_D3D12_OPTIONS16::default();
    // SAFETY: the size and type match OPTIONS16.
    match unsafe { device.CheckFeatureSupport(D3D12_FEATURE_D3D12_OPTIONS16, (&raw mut said).cast(), size_of_val(&said) as u32) } {
        Err(e) => WindowsUpload::QueryFailed(e.code().0),
        Ok(()) if said.GPUUploadHeapSupported.as_bool() => WindowsUpload::Supported,
        Ok(()) => WindowsUpload::Missing,
    }
}

#[derive(Debug, PartialEq, Eq)]
pub(crate) enum Refusal {
    OtherVendor,
    NotRequested,
    Driver(String),
    Status(i32),
    Small(u64),
}

fn visible(status: i32, bytes: u64) -> Result<u64, Refusal> {
    match status {
        0 if bytes > LITTLE => Ok(bytes),
        0 => Err(Refusal::Small(bytes)),
        code => Err(Refusal::Status(code)),
    }
}

fn diagnostic(build: Option<u32>, windows: WindowsUpload, why: Refusal) -> String {
    let mut text = String::new();
    if let Some(build @ ..26080) = build {
        text.push_str(&format!("Windows build {build} is below the required build 26080 for native GPU upload heaps. "));
    }
    match windows {
        WindowsUpload::Missing => text.push_str("The device reports no GPU_UPLOAD support. "),
        WindowsUpload::QueryFailed(hr) => text.push_str(&format!("The GPU_UPLOAD feature query failed (OPTIONS16, {hr:#010x}). ")),
        WindowsUpload::Masked => text.push_str("GPU_UPLOAD is disabled by LARP_PC_RENDER_GPU_UPLOAD. "),
        WindowsUpload::Supported => unreachable!(),
    }
    match why {
        Refusal::OtherVendor => text.push_str("Check Resizable BAR in the firmware and the graphics driver."),
        Refusal::NotRequested => text.push_str("NVIDIA CPU-visible VRAM was not requested. Check nvapi_cvv in settings.ini and any LARP_CVV override."),
        Refusal::Driver(error) => text.push_str(&format!("nvapi_cvv is enabled but NVAPI is unavailable ({error}).")),
        Refusal::Status(-104) => text.push_str("nvapi_cvv is enabled but the NVIDIA driver returned NVAPI_NOT_SUPPORTED (-104) for CPU-visible VRAM."),
        Refusal::Status(code) => text.push_str(&format!("nvapi_cvv is enabled but NvAPI_D3D12_QueryCpuVisibleVidmem returned {code}.")),
        Refusal::Small(bytes) => text.push_str(&format!("nvapi_cvv is enabled but NVIDIA reports only {} MiB visible (more than 256 MiB required). Check whether Resizable BAR is off in the firmware.", bytes >> 20)),
    }
    text.push_str(" You can continue in Classic.");
    text
}

const QUERY: u32 = 0x2632_2bc3;
const CREATE_HEAP: u32 = 0x924b_e9d6;
/// A card shows as much without Resizable BAR.
const LITTLE: u64 = 256 << 20;

/// `NV_HEAP_PARAMS_V1`.
#[repr(C)]
pub(crate) struct Params {
    pub(crate) version: u32,
    pub(crate) flags: u32,
}

pub(crate) const VERSION: u32 = size_of::<Params>() as u32 | 1 << 16;
const _: () = assert!(VERSION == 0x0001_0008);

type Query = unsafe extern "C" fn(*mut c_void, *mut u64, *mut u64) -> i32;
pub(crate) type CreateHeap = unsafe extern "C" fn(*mut c_void, *const D3D12_HEAP_DESC, *const Params, *const GUID, *mut *mut c_void) -> i32;

/// Keep the module loaded, but only resolve the creator after a successful query.
pub(crate) fn seen(device: &ID3D12Device) -> Result<(u64, CreateHeap), Refusal> {
    use windows_sys::Win32::System::LibraryLoader::{GetProcAddress, LOAD_LIBRARY_SEARCH_SYSTEM32, LoadLibraryExW};
    type InterfaceFn = unsafe extern "C" fn(u32) -> *const c_void;
    type Initialize = unsafe extern "C" fn() -> i32;
    // SAFETY: the system DLL stays loaded. The entry point IDs and signatures
    // come from nvapi_interface.h and nvapi.h. Check every address before use.
    unsafe {
        let dll = LoadLibraryExW(windows_sys::w!("nvapi64.dll"), std::ptr::null_mut(), LOAD_LIBRARY_SEARCH_SYSTEM32);
        if dll.is_null() {
            return Err(Refusal::Driver(format!("nvapi64.dll: {}", std::io::Error::last_os_error())));
        }
        let get = GetProcAddress(dll, c"nvapi_QueryInterface".as_ptr().cast()).ok_or_else(|| Refusal::Driver("no nvapi_QueryInterface".into()))?;
        let get = std::mem::transmute::<unsafe extern "system" fn() -> isize, InterfaceFn>(get);
        let init = get(0x0150_e828);
        if init.is_null() {
            return Err(Refusal::Driver("no NvAPI_Initialize".into()));
        }
        let status = std::mem::transmute::<*const c_void, Initialize>(init)();
        if status != 0 {
            return Err(Refusal::Driver(format!("NvAPI_Initialize returned {status}")));
        }
        let query = get(QUERY);
        if query.is_null() {
            return Err(Refusal::Driver("no NvAPI_D3D12_QueryCpuVisibleVidmem".into()));
        }
        let query = std::mem::transmute::<*const c_void, Query>(query);
        let (mut all, mut free) = (0, 0);
        let status = query(device.as_raw(), &mut all, &mut free);
        let bytes = visible(status, all)?;
        let create = get(CREATE_HEAP);
        if create.is_null() {
            return Err(Refusal::Driver("no NvAPI_D3D12_CreateHeap2".into()));
        }
        Ok((bytes, std::mem::transmute::<*const c_void, CreateHeap>(create)))
    }
}

pub(crate) enum Upload {
    Windows,
    Nvidia((u64, CreateHeap)),
    Shared,
}

impl Upload {
    pub(crate) fn description(&self) -> String {
        match self {
            Self::Windows => "Windows GPU_UPLOAD".into(),
            Self::Nvidia((bytes, _)) => format!("NVIDIA CPU-visible VRAM ({} MiB)", bytes >> 20),
            Self::Shared => "shared system memory (slower, LARP_PC_RENDER_SHARED=0 disables)".into(),
        }
    }
}

// Automatic L0 fallback from Ememas07/tequila (GPL-3.0-or-later). Both adapter probes use this policy.
fn shared_fallback_allowed(value: Option<&str>) -> bool {
    !value.is_some_and(|v| matches!(v.trim().to_ascii_lowercase().as_str(), "0" | "off" | "false" | "no"))
}

pub(crate) fn shared() -> bool {
    static SHARED: OnceLock<bool> = OnceLock::new();
    *SHARED.get_or_init(|| shared_fallback_allowed(std::env::var("LARP_PC_RENDER_SHARED").ok().as_deref()))
}

fn probe(windows: WindowsUpload, vendor: u32, asked: bool, query: impl FnOnce() -> Result<(u64, CreateHeap), Refusal>) -> Result<Upload, Refusal> {
    if windows == WindowsUpload::Supported {
        return Ok(Upload::Windows);
    }
    if vendor != NVIDIA {
        return Err(Refusal::OtherVendor);
    }
    if !asked {
        return Err(Refusal::NotRequested);
    }
    query().map(Upload::Nvidia)
}

fn upload(device: &ID3D12Device, vendor: u32, asked: bool) -> Result<Upload, String> {
    let windows = windows_upload(device);
    match probe(windows, vendor, asked, || seen(device)) {
        Ok(method) => Ok(method),
        Err(why) => {
            let why = diagnostic(windows_build(), windows, why);
            if shared() {
                tracing::warn!("PC renderer: {why} Falling back to slower shared system memory (LARP_PC_RENDER_SHARED=0 disables this)");
                Ok(Upload::Shared)
            } else {
                Err(why)
            }
        }
    }
}

/// Preflight and both renderer modes apply exactly the same requirements. Never
/// accept a redirected device or publish a creator from a rejected candidate.
pub(crate) fn check(device: &ID3D12Device, desc: &DXGI_ADAPTER_DESC1, asked: bool) -> Result<(Can, Upload), String> {
    let expected = luid(desc.AdapterLuid);
    // SAFETY: a plain query on the device created for this adapter.
    let actual = luid(unsafe { device.GetAdapterLuid() });
    if expected != actual {
        return Err(format!("Direct3D opened LUID {actual:016x} instead of the selected LUID {expected:016x}"));
    }
    let upload = upload(device, desc.VendorId, asked);
    let can = Can::of(device, upload.is_ok());
    let lacks = can.lacks();
    if !lacks.is_empty() {
        let detail = upload.err().map_or(String::new(), |why| format!(". {why}"));
        return Err(format!("lacks {}{detail}", lacks.join(", ")));
    }
    Ok((can, upload?))
}

/// What this renderer cannot do without, as far as a device says it can.
#[derive(Clone, Copy, Debug, Default)]
pub(crate) struct Can {
    /// Shader models, 0x66 and so on; the tiers of the rest.
    model: i32,
    binding: i32,
    tiles: i32,
    mesh: i32,
    rays: i32,
    barriers: bool,
    in_place: bool,
}

/// What the device says about one group of what it can; noughts if it does not know the group.
///
/// # Safety
/// `T` is the structure for `group`.
unsafe fn asked<T: Default>(device: &ID3D12Device, group: D3D12_FEATURE) -> T {
    let mut said = T::default();
    // SAFETY: the caller's: a structure of the size the query writes.
    let known = unsafe { device.CheckFeatureSupport(group, (&raw mut said).cast(), size_of::<T>() as u32) }.is_ok();
    if known { said } else { T::default() }
}

impl Can {
    pub(crate) fn of(device: &ID3D12Device, in_place: bool) -> Can {
        // (This one says how much of what it is asked for there is.)
        let mut model = D3D12_FEATURE_DATA_SHADER_MODEL { HighestShaderModel: D3D_SHADER_MODEL_6_6 };
        // SAFETY: plain queries, each with the structure it is for.
        unsafe {
            let known = device.CheckFeatureSupport(D3D12_FEATURE_SHADER_MODEL, (&raw mut model).cast(), size_of_val(&model) as u32).is_ok();
            let plain: D3D12_FEATURE_DATA_D3D12_OPTIONS = asked(device, D3D12_FEATURE_D3D12_OPTIONS);
            Can {
                model: if known { model.HighestShaderModel.0 } else { 0 },
                binding: plain.ResourceBindingTier.0,
                tiles: plain.TiledResourcesTier.0,
                mesh: asked::<D3D12_FEATURE_DATA_D3D12_OPTIONS7>(device, D3D12_FEATURE_D3D12_OPTIONS7).MeshShaderTier.0,
                rays: asked::<D3D12_FEATURE_DATA_D3D12_OPTIONS5>(device, D3D12_FEATURE_D3D12_OPTIONS5).RaytracingTier.0,
                barriers: asked::<D3D12_FEATURE_DATA_D3D12_OPTIONS12>(device, D3D12_FEATURE_D3D12_OPTIONS12).EnhancedBarriersSupported.as_bool(),
                in_place,
            }
        }
    }

    // Darner f45d664 (GPL-3.0-or-later). The launcher and renderer share this probe.
    pub(crate) fn traces(&self) -> bool {
        self.rays >= D3D12_RAYTRACING_TIER_1_1.0
    }

    pub(crate) fn lacks(&self) -> Vec<&'static str> {
        [
            (self.model >= D3D_SHADER_MODEL_6_6.0, "programs of shader model 6.6"),
            (self.binding >= D3D12_RESOURCE_BINDING_TIER_3.0, "room for a million views at once (resource binding tier 3)"),
            (self.tiles >= D3D12_TILED_RESOURCES_TIER_2.0, "memory filled in piece by piece (tiled resources tier 2)"),
            (self.mesh >= D3D12_MESH_SHADER_TIER_1.0, "mesh shaders"),
            (self.barriers, "enhanced barriers"),
            (self.in_place, "memory the processor writes in place (GPU upload heaps)"),
        ]
        .into_iter()
        .filter(|(can, _)| !can)
        .map(|(_, what)| what)
        .collect()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn shared_fallback_defaults_on_and_opts_out() {
        for value in [None, Some(""), Some("on"), Some("1")] {
            assert!(shared_fallback_allowed(value));
        }
        for off in ["0", " off ", "FALSE", "No"] {
            assert!(!shared_fallback_allowed(Some(off)));
        }
    }

    #[test]
    fn a_card_that_is_not_enough_is_told_all_it_lacks() {
        assert_eq!(Can::default().lacks().len(), 6);
        let enough = Can { model: 0x66, binding: 3, tiles: 2, mesh: 10, rays: 11, barriers: true, in_place: true };
        assert_eq!(enough.lacks(), Vec::<&str>::new());
        assert!(enough.traces());
        for rays in [0, 10] {
            let card = Can { rays, ..enough };
            assert!(card.lacks().is_empty() && !card.traces());
        }
        assert_eq!(Can { mesh: 0, in_place: false, ..enough }.lacks().iter().map(|l| &l[..6]).collect::<Vec<_>>(), ["mesh s", "memory"]);
    }

    #[test]
    fn opt_in_and_adapter_use_the_last_valid_entry_and_explicit_overrides() {
        assert_eq!(options("", None, None), Options::default());
        let text = "\u{feff}nvapi_cvv = On ; opt in\r\nadapter = #2 # second\r\nnvapi_cvv = invalid\nadapter = 99";
        assert_eq!(options(text, None, None), Options { cvv: true, adapter: Some(2) });
        assert_eq!(options(text, Some("garbage"), Some("bad")), options(text, None, None));
        assert_eq!(options(text, Some(" NO "), Some("#1")), Options { cvv: false, adapter: Some(1) });
        assert_eq!(options(&format!("{text}\nnvapi_cvv=default\nadapter=default"), None, None), Options::default());
        for yes in ["true", " YeS ", "ON", "1", "1.0"] {
            assert!(options("nvapi_cvv = off", Some(yes), None).cvv);
        }
        for no in ["false", " No ", "OFF", "0", "0.0"] {
            assert!(!options("nvapi_cvv = on", Some(no), None).cvv);
        }
        assert!(options("nvapi_cvv=1 # yes", Some(""), None).cvv);
        assert!(!options("nvapi_cvv=on\nnvapi_cvv=0", None, None).cvv);
        assert!(!options("; nvapi_cvv=on\n# nvapi_cvv = on\nnvapi_cvv=maybe", None, None).cvv);
    }

    #[test]
    fn only_opted_in_nvidia_without_windows_support_queries_the_driver() {
        let never = || panic!("unexpected NVAPI query");
        for on in [false, true] {
            assert!(matches!(probe(WindowsUpload::Supported, NVIDIA, on, never), Ok(Upload::Windows)));
            assert!(matches!(probe(WindowsUpload::Missing, 0x1002, on, never), Err(Refusal::OtherVendor)));
        }
        assert!(matches!(probe(WindowsUpload::Missing, NVIDIA, false, never), Err(Refusal::NotRequested)));
        for windows in [WindowsUpload::Missing, WindowsUpload::Masked, WindowsUpload::QueryFailed(-1)] {
            let result = probe(windows, NVIDIA, true, || Err(Refusal::Status(-104)));
            assert!(matches!(result, Err(Refusal::Status(-104))));
        }
    }

    #[test]
    fn a_refused_query_or_small_aperture_cannot_supply_a_creator() {
        assert_eq!(visible(-104, 12 << 30), Err(Refusal::Status(-104)));
        for bytes in [0, 200 << 20, 256 << 20] {
            assert_eq!(visible(0, bytes), Err(Refusal::Small(bytes)));
        }
        for bytes in [LITTLE + 1, 12 << 30] {
            assert_eq!(visible(0, bytes), Ok(bytes));
        }
    }

    #[test]
    fn windows_build_and_nvapi_status_are_independent() {
        let why = diagnostic(Some(19045), WindowsUpload::Missing, Refusal::Status(-104));
        assert!(why.contains("Windows build 19045 is below the required build 26080"));
        assert!(why.contains("NVAPI_NOT_SUPPORTED (-104)") && why.contains("Classic"));
        assert!(!why.contains("Resizable BAR") && !why.contains("nvapi_cvv = on"));
        let off = diagnostic(Some(19045), WindowsUpload::Missing, Refusal::NotRequested);
        assert!(off.contains("19045") && off.contains("not requested") && off.contains("LARP_CVV"));
        assert!(!off.contains("-104"));
        for build in [None, Some(26080), Some(26300)] {
            let failed = diagnostic(build, WindowsUpload::QueryFailed(0x80070057_u32 as i32), Refusal::Status(-5));
            assert!(failed.contains("query failed") && failed.contains("0x80070057") && failed.contains("-5"));
            assert!(!failed.contains("below") && !failed.contains("-104") && !failed.contains("nvapi_cvv = on"));
            let little = diagnostic(build, WindowsUpload::Missing, Refusal::Small(LITTLE));
            assert!(little.contains("256 MiB") && little.contains("firmware") && little.contains("Resizable BAR"));
            assert!(!little.contains("query failed") && !little.contains("nvapi_cvv = on"));
        }
        let other = diagnostic(Some(26100), WindowsUpload::Missing, Refusal::OtherVendor);
        assert!(!other.contains("NVIDIA") && !other.contains("nvapi_cvv"));
        let masked = diagnostic(None, WindowsUpload::Masked, Refusal::Driver("no entry point".into()));
        assert!(masked.contains("LARP_PC_RENDER_GPU_UPLOAD") && masked.contains("no entry point"));
        assert!(windows_build().is_some_and(|build| build > 0));
    }

    #[test]
    fn the_selected_luid_survives_reordering_and_duplicate_model_names() {
        let id = luid(windows::Win32::Foundation::LUID { HighPart: -2, LowPart: 0x1234 });
        assert_eq!(format!("{id:016x}"), "fffffffe00001234");
        assert_eq!(parse_luid("FFFFFFFE00001234"), Ok(id));
        for bad in ["", "#2", "1", "000000000000000g", "+000000000000001", "00000000000000000"] {
            assert!(parse_luid(bad).is_err());
        }
        let cards = [("integrated".into(), 128 << 20), ("RTX".into(), 8 << 30), ("RTX".into(), 8 << 30), ("other".into(), 4 << 30)];
        let ids = [1, 2, id, 4];
        assert_eq!(order(&cards, &ids, None, None).unwrap(), [1, 2, 3, 0]);
        assert_eq!(order(&cards, &ids, Some(2), None).unwrap(), [3, 1, 2, 0]);
        assert_eq!(order(&cards, &ids, Some(2), Some(id)).unwrap(), [2]);
        assert_eq!(order(&cards, &[1, id, 2, 4], Some(2), Some(id)).unwrap(), [1]);
        assert!(order(&cards, &ids, Some(1), Some(42)).unwrap_err().contains("no longer available"));
        // A preferred adapter that cannot draw must leave capable alternatives in the search.
        let capable = [false, false, true, false];
        let winner = order(&cards, &ids, Some(2), None).unwrap().into_iter().find(|&i| capable[i]);
        assert_eq!(winner.map(|i| ids[i]), Some(id));
    }
}
