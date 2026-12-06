# EEVEE-Game — Experimental

**EEVEE-Game** is a new real-time render engine for UPBGE, derived from EEVEE and built for games. It reuses EEVEE's shader library (G-Buffer, materials, nodes) and adds its own pipeline on top, aimed at a stable per-frame cost: aggressive culling, tiled lighting, cached shadows, dynamic global illumination and temporal post-processing.

This release covers all the work on the `eevee-game` branch (137 commits on top of `master`).

> Performance figures were measured on a GTX 1660 at 720p unless stated otherwise.

---

## Contents

- [A render engine of its own](#a-render-engine-of-its-own)
- [Performance and culling](#performance-and-culling)
- [Anti-aliasing and upscaling](#anti-aliasing-and-upscaling)
- [Direct and world lighting](#direct-and-world-lighting)
- [Light probes](#light-probes)
- [Global illumination](#global-illumination)
- [Reflections and ambient occlusion](#reflections-and-ambient-occlusion)
- [Shadows](#shadows)
- [Transparency, hair and materials](#transparency-hair-and-materials)
- [Volumes and fog](#volumes-and-fog)
- [Camera and post-processing](#camera-and-post-processing)
- [Projected decals](#projected-decals)
- [User interface](#user-interface)
- [UPBGE fixes](#upbge-fixes)
- [Known limitations](#known-limitations)

---

## A render engine of its own

- **EEVEE Game** is listed among the render engines next to EEVEE and Workbench (`BLENDER_EEVEE_GAME`).
- The viewport (*Rendered* shading), F12 renders and the game all use EEVEE-Game. *Material Preview* and material previews stay on EEVEE.
- The scene's render engine selects the game renderer: EEVEE plays with EEVEE, any other engine plays with EEVEE-Game.
- F12 waits for the material shaders to compile and writes an opaque image.
- The world background (sky) is drawn, and the viewport receives the depth when presenting.

## Performance and culling

- **CPU culling gate**: before the depsgraph is evaluated, it decides which objects are evaluated and drawn: objects inside the frustum, potential shadow casters projecting into the visible area (sun and visible local lights), and local lights whose radius reaches the frustum.
- **Hi-Z GPU occlusion culling**, including occlusion of sun shadow casters. Disabled for F12 so renders are always complete.
- **GPU tiled light culling**: 16 px tiles with a light bitmask; the deferred and forward passes only loop over the lights active in each tile.
- **Static batching**: objects flagged *Static Batch* are merged per material and per grid cell (`Batch Cell Size`) at scene start, keeping their logic and physics. In a 7200-object scene: 9.4 ms → 4.6 ms (128 m cells) → 3.7 ms (one batch per material).
- **Incremental depsgraph flush** in the game only: flushing and evaluation walk just the operations of the update instead of the whole graph.
- **Dual shadow atlas (static / dynamic)** with dirty-flag redraws; cached maps are redrawn once shaders finish compiling.
- Per-object velocity written by the depth prepass (object id + velocity) for the temporal filters.

## Anti-aliasing and upscaling

Methods selectable from the render panel:

| Method | Description |
|---|---|
| **FXAA** | Fast post-process AA |
| **SMAA** | Morphological post-process AA |
| **HWTAA** | Temporal anti-aliasing and upscaling developed for UPBGE: still pixels blend a recursive history validated by object identity and depth; moving pixels gather the exact samples of the last frames from a ring buffer. Quality similar to FSR. |
| **FSR 3.1** | Native port of the FidelityFX 3.1 upscaler to Blender compute shaders, **working on every GPU backend** (no longer tied to the Vulkan SDK). |

HWTAA and FSR offer the same quality levels (from *Native* to *Performance*).

## Direct and world lighting

- **World IBL**: the world shader is captured into a cubemap, with L1 spherical harmonics for diffuse and 6 prefiltered GGX mips for specular. Rebuilt only when the world changes.
- **Sun extracted from the world**: as with EEVEE's *Sun Threshold*, radiance above the threshold is clamped out of the sky and added back as a sun light with its own angle and shadow.
- Point, spot and area lights with shadows (cubemaps for area lights), directional emission, and intensities matching EEVEE.
- Legacy light shadow bias and the light's clip start for punctual shadows.
- Stabilized sun cascades with cascade blending; specular widening.

## Light probes

Support for **volume probes** (irradiance grids baked with *Bake Light Caches*, loaded into the same atlas with the same biases as EEVEE, with grid nesting and noise-free blending at the borders) and **sphere probes** for reflections.

![Volume probe (left) and sphere probe with reflections (right)](images/01_light_probes_volume_sphere.png)
*Volume probe (left) and sphere probe with reflections (right).*

## Global illumination

New **Global Illumination** panel with a single method selector:

| Method | Diffuse base | Near field |
|---|---|---|
| Probes | Light probes / world | — |
| Probes + SSGI | Light probes / world | SSGI |
| DDGI | DDGI | — |
| DDGI + SSGI | DDGI | SSGI |
| Radiosity | Radiosity | — |
| Radiosity + SSGI | Radiosity | SSGI |

The header checkbox turns all indirect diffuse lighting off (world and probe specular is kept).

![Global Illumination panel](images/06_ui_global_illumination_panel.png)

### Patch radiosity (recommended)

- Static geometry is baked in the editor (**Bake Radiosity**, multithreaded) into surface patches with their form factors, plus a sparse volume of L1 probes. The bake is stored in the scene.
- In game, a **CPU solver** updates the lighting on its own thread while the frame is drawn: per-patch shadow visibility of the lights, direct and sky irradiance, bounces and probes. Lights can move.
- Static surfaces read their patch through a hash of their position (no leaks through walls); dynamic and transparent objects read the probe volume.
- Incremental solver plus **Update Rate** (Hz) and **Probe Refresh** settings to bound its cost. City scene with 1 m patches and 24 moving lights: ~7.8 ms per frame.
- Energy validated against a Monte Carlo reference: within ~10% in the test room.

### DDGI (Dynamic Diffuse Global Illumination)

- A 32×32×16 probe grid follows the camera; the scene is voxelized every frame, so **no bake is needed** and fully dynamic geometry is supported.
- **3 cascades** (doubling spacing), staggered refresh of one cascade per frame and alternating visibility blending keep the cost down (~8 ms in the city scene, the same as before cascades).
- F12 fully converges before writing the image.

![DDGI before and after cascades](images/02_ddgi_cascades_before_after.png)
*DDGI without cascades (left) and with cascades (right): the blotches on the ground are gone.*

![DDGI vs Radiosity](images/03_gi_ddgi_vs_radiosity.png)
*The same room with DDGI (left) and Radiosity (right).*

### SSGI

- Rewritten: rays that hit replace the world light they occlude, radiance is reprojected with the previous camera, misses fall back to the world, and fireflies are clamped.
- **Temporal accumulation** at half resolution with depth-based rejection; the noise rotates every frame. F12 accumulates up to 64 samples.

![SSGI without and with temporal accumulation](images/04_ssgi_temporal_accumulation.png)
*SSGI without temporal accumulation (top) and with it (bottom).*

![GI modes](images/05_gi_modes_comparison.png)
*Radiosity + SSGI, Radiosity only, and GI disabled.*

## Reflections and ambient occlusion

- Half-resolution **screen-space reflections** for deferred and forward surfaces, driven by the scene's *Screen Trace* settings. **Reflections** panel with a master switch (turns off probes, world, refraction and SSR) and SSR as a subpanel.
- **Refraction** in deferred and forward surfaces, lit by the world.
- **GTAO** with a configurable radius (`AO Radius`) in its own panel.
- Inputs of the *Bump*, *Ambient Occlusion* and *Raycast* nodes are supported.

## Shadows

### Filters

- **PCF** at 3×3, 5×5, 7×7 or 9×9 (`Shadow Filter Size`).
- **PCSS soft shadows** for the sun and local lights, with an exact perspective receiver plane and a 5×5 bilateral denoise.
- **Contact shadows** (depth buffer march) for the sun and local lights.

![PCF shadows](images/07_shadows_pcf_hard.png)
![PCSS shadows with contact shadows](images/08_shadows_pcss_contact.png)
*PCF (top) vs PCSS + contact shadows (bottom): the penumbra widens with the distance to the caster.*

### Per-light filter

Each light (and the world sun) picks its own filter, quality (Low / Medium / High) and softness:

| Filter | Technique |
|---|---|
| **Hard (PCF)** | Fixed kernel |
| **Sampled (PCSS)** | Blocker search + Vogel disk taps |
| **Variance (PCSS + EVSM)** | Mipmapped EVSM moments, noise-free; map size 1024 / 2048 / 4096; correct reads across cubemap face seams |
| **Raytraced (PCSS + Raytrace)** | Rays only on penumbra pixels, against a software BVH |

![Per-light shadow filters](images/09_shadow_filters_per_light.png)
*A point light with the four filters: Hard, Sampled, Variance and Raytraced.*

### Ray traced shadows

- **Two-level BVH**: one static BLAS in world space and one BLAS per physics object (dynamic, rigid body, soft body, character).
- **Deforming and skinned meshes**: the BVH is refitted on the GPU every frame; with GPU skinning it reads the deformed positions straight from the batch cache.
- Local light soft shadows run in their own compute pass (up to 8 shadowed lights per tile) with their own denoise.

![Sun Sampled vs Raytraced](images/10_shadows_sun_sampled_vs_raytraced.png)
*Sun with the Sampled filter (top) and Raytraced (bottom).*

![Skinned mesh with ray traced shadows](images/11_shadows_raytraced_skinned_mesh.png)
*An animated skinned mesh casting a ray traced shadow.*

![Ray traced local lights](images/12_shadows_local_lights_raytraced.png)
*Spot light (left) and area light (right) with ray traced shadows.*

## Transparency, hair and materials

- **Forward pass** for transparent materials, with fog, SSR and refraction.
- **Hair curves, point clouds and particle hair** in every pass (prepass, G-Buffer or forward, shadows).
- Forward surfaces use 3×3 PCF.

## Volumes and fog

- Analytic constant volumes for the world and for box meshes (with partial froxel coverage).
- **Froxel voxelization** reusing EEVEE's shaders: volume meshes, VDB objects, smoke domains and non-constant world volumes.
- Local lights and sun cascades in volumes; per-channel RGB extinction and transmittance.
- **Temporal accumulation** of volumes.
- Segment fog on opaque and transparent passes.

## Camera and post-processing

### Automatic exposure

- **Manual / Auto** mode in *Color Management* (EEVEE-Game only). In Auto, the view exposure acts as exposure compensation.
- Histogram metered after depth of field and before AA, targeting 18% middle grey, with `Min` / `Max` limits in stops and independent speed-up / speed-down rates.
- Hybrid adaptation (linear far from the target, exponential near it) and a 0.5 s instant warm-up when the game starts.

![Manual vs automatic exposure](images/13_auto_exposure_manual_vs_auto.png)
*Lights ×0.05, ×1 and ×20: manual exposure (top) and automatic (bottom).*

![Adaptation curve](images/14_auto_exposure_adaptation_chart.png)
*Mean brightness in the player when lights are multiplied by 1000 and back: Manual (grey) vs Auto (blue).*

### Bokeh depth of field

- Replaces the fast DoF: every pixel spreads as the disk of its circle of confusion, in background and foreground layers at half resolution.
- Camera aperture shape: **blades, rotation and anamorphic ratio**.
- Energy-conserving: bright spots produce bokeh shapes at the correct brightness.
- Cost: ~0.35 ms at 720p, ~0.8 ms at 1080p.

![Bokeh DoF: EEVEE-Game vs EEVEE](images/15_dof_bokeh_vs_eevee.png)
*EEVEE-Game (left) and EEVEE (right): circular, 6 blades at 15°, and anamorphic ratio 2.*

![Hexagonal bokeh detail](images/16_dof_bokeh_hexagonal_detail.png)
*6-blade bokeh detail: EEVEE-Game (left) and EEVEE (right).*

### Other effects

- EEVEE's **motion blur** on EEVEE-Game's motion buffer, with shutter and position relative to the frame.
- **Bloom** with the legacy algorithm and settings (files from before EEVEE Next keep their values).
- **Mist pass** for the viewport compositor.

## Projected decals

A mesh flagged as a decal (*Object Properties → Decal*) projects its first material along its local −Z onto the opaque surfaces inside its box, right after the G-Buffer pass.

- The full node tree is evaluated on the surface: *Generated*, *UV*, *Object* and *Tangent* coordinates of the box; *Bump* and texture derivatives work at the edges.
- Settings: **Opacity**, **Max Angle**, **Depth Fade**, and what it affects: **Color, Normal, Roughness, Emission**.
- Works with the camera inside the box. Decals cast no shadows.

![Decals in game](images/17_decals_in_game.png)
*Decals on the wall, the floor and a sphere in the player.*

![Decal panel](images/18_ui_decal_panel.png)

## User interface

- EEVEE-Game panels show only the settings the engine reads, grouped by type: Render, Object, Material, Light, World and Camera.
- **Global Illumination**, **Reflections**, **Ambient Occlusion (GTAO)** and **Shadows** panels with per-method subpanels.
- Per-light shadow settings in the light and world properties.

## UPBGE fixes

- Objects culled by the CPU gate no longer vanish after `addOverlayCollection()`.
- Fixed a crash in `scene.addOverlayCollection()` with an invalid camera.
- Every shadow caster of a local light is kept relevant in the culling gate.
- Common multi-functions are registered in the blenderplayer.
- The per-object evaluated transform update receives the depsgraph.

## Known limitations

- Transparent (forward) surfaces always use 3×3 PCF, without soft shadows.
- DDGI shows slight stair-stepping at floor/wall contacts.
- Radiosity uploads the whole patch buffer on each update (~0.8 ms in the city scene).
- GPU particles live on a separate branch (`eevee-game-particulas`).