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

<table>
<tr>
<td valign="top">
<img height="240" alt="01_light_probes_volume_sphere" src="https://github.com/user-attachments/assets/eb038d48-9200-4f64-9274-d6c8eec23cae" /><br>
<em>Volume probe (left) and sphere probe with reflections (right).</em>
</td>
</tr>
</table>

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

<table>
<tr>
<td valign="top">
<img width="100%" alt="06_ui_global_illumination_panel" src="https://github.com/user-attachments/assets/c5b26faa-15dd-4809-9cee-19abbeb5415c" /><br>
<em>The Global Illumination panel with the Radiosity + SSGI method.</em>
</td>
</tr>
</table>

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

<table>
<tr>
<td valign="top">
<img height="240" alt="02_ddgi_cascades_before_after" src="https://github.com/user-attachments/assets/1fb7c615-8203-4bec-9435-d1a28104d3c1" /><br>
<em>DDGI without cascades (left) and with cascades (right): the blotches on the ground are gone.</em>
</td>
</tr>
<tr>
<td valign="top">
<img height="240" alt="03_gi_ddgi_vs_radiosity" src="https://github.com/user-attachments/assets/c78e06eb-706c-4c0c-9545-769a974cc4de" /><br>
<em>The same room with DDGI (left) and Radiosity (right).</em>
</td>
</tr>
</table>

### SSGI

- Rewritten: rays that hit replace the world light they occlude, radiance is reprojected with the previous camera, misses fall back to the world, and fireflies are clamped.
- **Temporal accumulation** at half resolution with depth-based rejection; the noise rotates every frame. F12 accumulates up to 64 samples.

<table>
<tr>
<td valign="top">
<img height="240" alt="04_ssgi_temporal_accumulation" src="https://github.com/user-attachments/assets/bc253361-2c04-4a7b-8d49-7b510a8dd75b" /><br>
<em>SSGI without temporal accumulation (top) and with it (bottom).</em>
</td>
</tr>
<tr>
<td valign="top">
<img width="100%" alt="05_gi_modes_comparison" src="https://github.com/user-attachments/assets/65817040-b219-4895-b19b-a09e51342d7f" /><br>
<em>Radiosity + SSGI, Radiosity only, and GI disabled.</em>
</td>
</tr>
</table>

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

<table>
<tr>
<td valign="top">
<img height="240" alt="07_shadows_pcf_hard" src="https://github.com/user-attachments/assets/927b3177-7753-4790-86cb-791762a9c97d" /><br>
<em>PCF.</em>
</td>
<td valign="top">
<img height="240" alt="08_shadows_pcss_contact" src="https://github.com/user-attachments/assets/ed660415-37a8-4c7d-a234-c0253951ab66" /><br>
<em>PCSS + contact shadows: the penumbra widens with the distance to the caster.</em>
</td>
</tr>
</table>

### Per-light filter

Each light (and the world sun) picks its own filter, quality (Low / Medium / High) and softness:

| Filter | Technique |
|---|---|
| **Hard (PCF)** | Fixed kernel |
| **Sampled (PCSS)** | Blocker search + Vogel disk taps |
| **Variance (PCSS + EVSM)** | Mipmapped EVSM moments, noise-free; map size 1024 / 2048 / 4096; correct reads across cubemap face seams |
| **Raytraced (PCSS + Raytrace)** | Rays only on penumbra pixels, against a software BVH |

<table>
<tr>
<td valign="top">
<img height="240" alt="09_shadow_filters_per_light" src="https://github.com/user-attachments/assets/4a4054bf-b94f-4fb2-b1ef-0b73d4f7936e" /><br>
<em>A point light with the four filters: Hard, Sampled, Variance and Raytraced.</em>
</td>
</tr>
</table>

### Ray traced shadows

- **Two-level BVH**: one static BLAS in world space and one BLAS per physics object (dynamic, rigid body, soft body, character).
- **Deforming and skinned meshes**: the BVH is refitted on the GPU every frame; with GPU skinning it reads the deformed positions straight from the batch cache.
- Local light soft shadows run in their own compute pass (up to 8 shadowed lights per tile) with their own denoise.

<table>
<tr>
<td valign="top">
<img height="240" alt="10_shadows_sun_sampled_vs_raytraced" src="https://github.com/user-attachments/assets/84856de5-a667-4e21-811f-e6658822bbc6" /><br>
<em>Sun with the Sampled filter (top) and Raytraced (bottom).</em>
</td>
<td valign="top">
<img height="240" alt="11_shadows_raytraced_skinned_mesh" src="https://github.com/user-attachments/assets/1ac60287-429d-43b3-903b-e4848528ea5c" /><br>
<em>An animated skinned mesh casting a ray traced shadow.</em>
</td>
</tr>
<tr>
<td valign="top" colspan="2">
<img height="240" alt="12_shadows_local_lights_raytraced" src="https://github.com/user-attachments/assets/a2bf9ab7-1c29-4bd0-9404-1a1dc392b09c" /><br>
<em>Spot light (left) and area light (right) with ray traced shadows.</em>
</td>
</tr>
</table>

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

<table>
<tr>
<td valign="top">
<img height="240" alt="13_auto_exposure_manual_vs_auto" src="https://github.com/user-attachments/assets/fc9420e1-4140-403e-9ea5-48d43394c4c9" /><br>
<em>Lights ×0.05, ×1 and ×20: manual exposure (top) and automatic (bottom).</em>
</td>
</tr>
<tr>
<td valign="top">
<img height="240" alt="14_auto_exposure_adaptation_chart" src="https://github.com/user-attachments/assets/579b6c43-dff5-47fd-83a9-83211a838287" /><br>
<em>Mean brightness in the player when lights are multiplied by 1000 and back: Manual (grey) vs Auto (blue).</em>
</td>
</tr>
</table>

### Bokeh depth of field

- Replaces the fast DoF: every pixel spreads as the disk of its circle of confusion, in background and foreground layers at half resolution.
- Camera aperture shape: **blades, rotation and anamorphic ratio**.
- Energy-conserving: bright spots produce bokeh shapes at the correct brightness.
- Cost: ~0.35 ms at 720p, ~0.8 ms at 1080p.

<table>
<tr>
<td valign="top">
<img height="240" alt="15_dof_bokeh_vs_eevee" src="https://github.com/user-attachments/assets/5baacc12-8afa-44a6-a850-a84ebb431e3b" /><br>
<em>EEVEE-Game (left) and EEVEE (right): circular, 6 blades at 15°, and anamorphic ratio 2.</em>
</td>
</tr>
<tr>
<td valign="top">
<img width="100%" alt="16_dof_bokeh_hexagonal_detail" src="https://github.com/user-attachments/assets/3deb04db-2594-44c0-b322-8578e5a586d5" /><br>
<em>6-blade bokeh detail: EEVEE-Game (left) and EEVEE (right).</em>
</td>
</tr>
</table>

### Other effects

- EEVEE's **motion blur** on EEVEE-Game's motion buffer, with shutter and position relative to the frame.
- **Bloom** with the legacy algorithm and settings (files from before EEVEE Next keep their values).
- **Mist pass** for the viewport compositor.

## Projected decals

A mesh flagged as a decal (*Object Properties → Decal*) projects its first material along its local −Z onto the opaque surfaces inside its box, right after the G-Buffer pass.

- The full node tree is evaluated on the surface: *Generated*, *UV*, *Object* and *Tangent* coordinates of the box; *Bump* and texture derivatives work at the edges.
- Settings: **Opacity**, **Max Angle**, **Depth Fade**, and what it affects: **Color, Normal, Roughness, Emission**.
- Works with the camera inside the box. Decals cast no shadows.

<table>
<tr>
<td valign="top">
<img height="240" alt="17_decals_in_game" src="https://github.com/user-attachments/assets/a6069ecb-b354-48e2-9a5a-f1a0eae4cad9" /><br>
<em>Decals on the wall, the floor and a sphere in the player.</em>
</td>
<td valign="top">
<img height="240" alt="18_ui_decal_panel" src="https://github.com/user-attachments/assets/eaa9c5a4-5f09-48ad-a65f-a666b9e763d4" /><br>
<em>The Decal panel in the object properties.</em>
</td>
</tr>
</table>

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

# EEVEE-Game Particles — Experimental

The `eevee-game-particles` branch adds a **real-time particle system for the game engine** to UPBGE, rendered by EEVEE-Game. Particles are set up from Blender's usual particle system and simulated on the **CPU**, on the **GPU** (compute shaders, no readback) or in a **Mixed** mode where game logic spawns them and the GPU simulates them.

The branch is built on top of EEVEE-Game (up to motion blur and light probes) and adds 73 particle commits.

<img width="787" height="443" alt="01_two_million_gpu_particles" src="https://github.com/user-attachments/assets/f30cdee2-7731-402d-aee3-669cc95f4fa6" />

*Two million GPU particles in four emitters, driven by game logic, at 2.7 ms per frame (profiler overlay of the player).*

### Videos

**Two million GPU particles**

https://github.com/user-attachments/assets/0a1694a7-4a2b-4753-96ab-f4aacac2fe15

**Explosion**

https://github.com/user-attachments/assets/306471ec-d336-4af9-a8a3-f8f9cf084db6

---

## Contents

- [Setup](#setup)
- [Simulation backends](#simulation-backends)
- [Emission](#emission)
- [Rendering](#rendering)
- [Over-lifetime controls](#over-lifetime-controls)
- [Forces and motion](#forces-and-motion)
- [Collisions](#collisions)
- [Sub-emitters](#sub-emitters)
- [Ribbon trails](#ribbon-trails)
- [Flipbooks and optical flow](#flipbooks-and-optical-flow)
- [Transparency sorting](#transparency-sorting)
- [Shadows](#shadows)
- [Python API](#python-api)
- [Performance](#performance)
- [Fixes](#fixes)
- [Limitations](#limitations)

---

## Setup

- New **Game Engine** panel in *Particle Properties*, shown when the render engine is EEVEE Game.
- Settings are stored in `ParticleSettings.game` (`ParticleGameSettings`) with versioning, so existing files load with sensible defaults.
- Main settings: simulation mode, emission mode, billboard alignment, capacity, seed and culling distance.
- Capacity is capped at **4,194,304 particles per emitter** (2²²; the UI slider goes up to 2M). Older files or large counts are clamped with a warning.
- The viewport and F12 show a static preview of GPU emitters that follows the object when it moves or is edited.

## Simulation backends

| Mode | Where particles are spawned | Where they are simulated | Typical use |
|---|---|---|---|
| **CPU** | CPU | CPU (SIMD: SSE / AVX2, multithreaded) | Gameplay particles, Bullet collisions |
| **GPU** | GPU | GPU compute, indirect draw, zero readback | Large effects (hundreds of thousands to millions of particles) |
| **Mixed** | Game logic / Python (`burst()` with explicit positions and velocities) | GPU compute | Logic-driven effects at GPU scale |

- The GPU backend recycles dead particles through a dead list, double-buffers the alive lists and sizes the simulation dispatch on the GPU (indirect dispatch: idle emitters cost zero workgroups).
- Behaviour matches between CPU and GPU (forces, colliders, Brownian motion, damping, emission shapes).
- **Local Space** simulation: particles live in emitter space and follow the object, while gravity, force fields and colliders are still evaluated in world space.
- **Prewarm**: one full cycle (or a custom time) is simulated at start, so fountains, smoke, fire or rain are already in a steady state on the first frame.

## Emission

- **Emission shapes**: Mesh (surface or volume, from baked tables), **Point, Sphere, Cone, Ring and Box**, with an option to emit from the shell only, inner radius, angle, length and box size.
- **Rate over Distance**: particles per metre of emitter movement, interpolated along the motion segment so there are no gaps at high speed.
- Owner velocity inheritance.

<table>
<tr>
<td width="50%" valign="top">
<img width="100%" alt="05_emission_shapes" src="https://github.com/user-attachments/assets/9d5fc97c-c93c-4bc9-889a-d9b30332c6f9" /><br>
<em>Cone, sphere shell, ring (GPU) and box shell (CPU) emitters.</em>
</td>
<td width="50%" valign="top">
<img width="100%" alt="09_prewarm_local_space_rate_over_distance" src="https://github.com/user-attachments/assets/7b72b59c-3f0a-4ede-a45f-e8fbe42bbaea" /><br>
<em>A prewarmed fountain that is already full on the first frame, a local-space ring that follows its moving emitter, and a comet with rate over distance that leaves no gaps at speed.</em>
</td>
</tr>
</table>

## Rendering

- **Billboards** aligned to the view, the velocity or the Z axis, drawn with GPU indirect instancing.
- **Mesh instancing**: objects and collections (*Render As: Object / Collection*) in the deferred opaque passes and the forward transparent pass, with per-particle **motion vectors** (motion blur, TAA, FSR).
- **Particle Info node** supported in EEVEE-Game materials: `Age`, `Lifetime`, `Random`, `Size`, `Location`, `Velocity`.
- **Soft particles**: transparent particles fade against the opaque depth instead of clipping hard into the ground and walls.
- **Spherical normals**: billboard normals are bent into a dome so scene lights wrap around smoke and explosion sprites.
- **Half Resolution Particles** (scene option, off by default): transparent particles are drawn at half resolution and composited back with a depth-aware upsample. 1080p benchmark scene (~950k particles): 12.2–13.0 ms → 8.6–10.3 ms.

<table>
<tr>
<td width="50%" valign="top">
<img width="100%" alt="02_explosion" src="https://github.com/user-attachments/assets/8a7c90d3-4bac-4fc7-b137-5dcdfc1fce4d" /><br>
<em>Explosion made of flipbook fire and smoke, sparks and dust, with soft particles against the ground.</em>
</td>
<td width="50%" valign="top">
<img width="100%" alt="03_campfire" src="https://github.com/user-attachments/assets/79aa1449-c72b-458c-9c34-fdfed116dc0d" /><br>
<em>Campfire: flipbook flames, rising smoke and embers lit by the scene.</em>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<img width="100%" alt="04_fire_showcase" src="https://github.com/user-attachments/assets/dfff8af9-e54a-42d1-be6f-56f6f31c94b9" /><br>
<em>Three fire and smoke emitters with sparks.</em>
</td>
<td width="50%" valign="top">
</td>
</tr>
</table>

## Over-lifetime controls

- **Size over life** (start / end).
- **Size Curve** (Blender curve widget) and **Color / Alpha Ramp** (Blender color ramp) over the particle lifetime, baked into 64-sample lookup tables and rebaked only when the curve or ramp changes.
- **Angular spin** with random variation.

<table>
<tr>
<td width="50%" valign="top">
<img width="100%" alt="06_size_curve_color_ramp" src="https://github.com/user-attachments/assets/419b44a7-42e1-438c-931c-041302b1728f" /><br>
<em>Three GPU emitters, each with its own size curve and color/alpha ramp over the lifetime.</em>
</td>
<td width="50%" valign="top">
</td>
</tr>
</table>

## Forces and motion

- **Scene force fields** in real time: **Wind, Force, Vortex, Turbulence and Drag** (up to 16 active fields), with falloff, min/max distance, effector collection and per-type effector weights.
- **Emitter turbulence**: coherent 3D curl noise (strength and scale).
- **3D vector fields**: procedural **Curl Noise, Tornado Vortex, Torus Flow and 3D Wave Lattice**, or loaded from an **`.fga` file**. Used as an additive force or as velocity relaxation (*Tightness*), with bounds and resolution settings.
- **Mesh morphing / target attraction**: particles are pulled by a damped spring toward points spread over a target mesh (4096-point table that follows the target's transform), for mesh-to-mesh morphs, holograms or disintegration and reassembly effects.
- Gravity, drag, damping and Brownian motion.

<table>
<tr>
<td width="50%" valign="top">
<img width="100%" alt="07_vector_fields" src="https://github.com/user-attachments/assets/2190a4c1-d23a-45ea-bbb5-76681af43944" /><br>
<em>Procedural vector fields: Tornado Vortex, Torus Flow and 3D Curl Noise.</em>
</td>
<td width="50%" valign="top">
<img width="100%" alt="08_mesh_morph" src="https://github.com/user-attachments/assets/9c573e81-42aa-4a35-9aa9-f8306ecd66b6" /><br>
<em>32k GPU particles pulled toward the surface of a target mesh.</em>
</td>
</tr>
</table>

## Collisions

| Collision mode | Backends | Description |
|---|---|---|
| **Bullet** | CPU | Ray casts against the physics world with a per-frame ray budget and collision group filtering |
| **Depth Buffer** | GPU / Mixed | Collides against the previous frame's depth with reconstructed normals, at no CPU cost |
| **Scene 3D** | CPU / GPU / Mixed | Analytic colliders from objects with *Collision* physics: **box (OBB), sphere, plane and cylinder** (up to 32), also off-screen |
| **Depth + 3D** | GPU / Mixed | Both of the above |
| **Mesh SDF** | CPU / GPU / Mixed | A signed distance field baked from any static mesh (resolution 16–64), following the collider's transform; can be combined with the other modes |

Responses: **Bounce** (restitution and friction), **Stick** and **Kill**.

<table>
<tr>
<td width="50%" valign="top">
<img width="100%" alt="10_analytic_3d_colliders" src="https://github.com/user-attachments/assets/a8240274-e975-484b-878f-e1b2c47e0d8e" /><br>
<em>Particles bouncing off a tilted box, a sphere and a cylinder, with sparks spawned on collision by a sub-emitter.</em>
</td>
<td width="50%" valign="top">
<img width="100%" alt="11_mesh_sdf_collisions" src="https://github.com/user-attachments/assets/33d3f216-13c8-4829-b863-d034366a1781" /><br>
<em>Particles colliding with a mesh through its baked signed distance field.</em>
</td>
</tr>
</table>

## Sub-emitters

- A particle can trigger a burst in another emitter **On Death**, **On Collision** or both, with a count (1–64) and optional velocity inheritance.
- GPU → GPU sub-emitters run entirely on the GPU in the same frame (no readback); CPU and Mixed emitters work as well.
- Collision events fire only on real impacts, not on particles resting on or stuck to a collider.

<table>
<tr>
<td width="50%" valign="top">
<img width="100%" alt="12_fireworks_trails_subemitters" src="https://github.com/user-attachments/assets/66f1455f-382e-4946-93ea-27682056b70d" /><br>
<em>Fireworks: each rocket spawns a burst when it dies, and every spark draws a ribbon trail.</em>
</td>
<td width="50%" valign="top">
</td>
</tr>
</table>

## Ribbon trails

- Continuous **camera-facing ribbon trails** of 2 to 32 segments per particle on CPU, GPU and Mixed emitters, with width, taper and minimum segment distance.
- Trail UVs run head-to-tail and across the width, so any EEVEE-Game material can be used. Works with soft particles, sorting and shadows.
- Stored in a ring buffer: one or two writes per particle per step. Zero cost when disabled.

<table>
<tr>
<td width="50%" valign="top">
<img width="100%" alt="13_ribbon_trails_lightsabers" src="https://github.com/user-attachments/assets/4ffbc211-ccc8-491c-916e-c9a9dd2556d0" /><br>
<em>Wide ribbon trails following two swinging blades.</em>
</td>
<td width="50%" valign="top">
</td>
</tr>
</table>

## Flipbooks and optical flow

- Flipbook grid settings and frame blending for animated sprite sheets.
- **Setup Flipbook Material** operator: builds an HDR-aware material with frame blending, optional optical-flow warping, *Clamp Tile UV* and a tile margin.
- **Bake Optical Flow** operator: computes motion vectors between flipbook frames (coarse-to-fine Horn–Schunck) for smooth, warped frame interpolation. Reads a 2048² atlas in about 0.01 s.

<table>
<tr>
<td width="50%" valign="top">
<img width="100%" alt="15_flipbook_optical_flow" src="https://github.com/user-attachments/assets/b72d3d0f-b407-4c62-95e7-2786dd69d4d4" /><br>
<em>Explosion from a 5×5 HDR flipbook, interpolated between frames with an optical-flow map.</em>
</td>
<td width="50%" valign="top">
</td>
</tr>
</table>

## Transparency sorting

- Per-material **Particle Sort** option for back-to-front sorting of transparent particles.
- **GPU radix sort** (3 passes of 8 bits, only over the alive particles) and a parallel CPU radix sort.
- **Global multi-emitter sorting**: when two or more sorted transparent emitters overlap, their particles are split into depth slices and interleaved correctly. The number of slices is set by *Global Sort Slices* (16 to 512, default 64), and it costs nothing with fewer than two sorted emitters.

<table>
<tr>
<td width="50%" valign="top">
<img width="100%" alt="14_global_sorting" src="https://github.com/user-attachments/assets/72fb525b-c6e5-4a68-9e86-f1657a5f6e55" /><br>
<em>Three overlapping sorted transparent emitters drawn in the right order across emitters.</em>
</td>
<td width="50%" valign="top">
</td>
</tr>
</table>

## Shadows

- Transparent billboard emitters with **Cast Shadow** project shadows from smoke and clouds onto the scene.
- Billboards receive shadows at the particle centre, so overlapping sprites do not cut each other with hard shadow lines; mesh particles keep per-pixel shadows.
- Only the sun cascades and light tiles that an emitter actually reaches are redrawn, using a bound computed from speed, lifetime, gravity, size and shape.

<table>
<tr>
<td width="50%" valign="top">
<img width="100%" alt="16_particle_shadows" src="https://github.com/user-attachments/assets/f70fdfa1-8c3f-4c80-a470-aabc1102ee1e" /><br>
<em>The explosion smoke casts shadows on the ground, while sparks collide with the depth buffer.</em>
</td>
<td width="50%" valign="top">
</td>
</tr>
</table>

## Python API

`KX_GameObject.particleEmitters` returns the emitters of an object:

| Member | Description |
|---|---|
| `burst(count)` | Spawn a burst |
| `burst(count, position, velocity)` | Spawn particles at explicit world-space positions and velocities (CPU, Mixed and GPU) |
| `clear()` | Remove all live particles |
| `active` | Enable or disable emission |
| `rate` | Emission rate |
| `mode` | Simulation mode, read-only: `"CPU"`, `"GPU"` or `"MIXED"` |
| `count` | Number of live particles, read-only |

Emitters work on objects added with `addObject()` (each copy gets its own emitters) and are detached safely when their object is removed.

## Performance

Measured with the branch's benchmark scenes (GTX 1660, 1280×720 unless noted):

| Scenario | Before | After |
|---|---|---|
| CPU, ~96k particles, 4 force fields, turbulence, 8 colliders: particle step | 47.5 ms | **5.2 ms** |
| Same scene, frame time | 51.7 ms | **9.5 ms** |
| GPU, two sorted emitters of 375k capacity, frame time | 13.0 ms (bitonic sort) | **~7 ms** (radix sort; unsorted: 4.4 ms) |
| GPU, ~950k transparent particles at 1920×1080 | 12.2–13.0 ms | **8.6–10.3 ms** (half resolution) |

Other optimizations:
- Force fields and colliders are preloaded into GPU shared memory, and a single collider buffer is shared by all emitters.
- Workgroup-level atomics in the simulation, and barriers batched across emitters.
- Vector fields and SDFs stored as RGBA16F 3D textures.
- GPU prewarm runs in a single submit.
- CPU emitters with dupli instances are simulated once per frame.

## Fixes

- Particle buffers no longer overwrite the draw manager's object matrices (wrong slot binding, also invalid on Vulkan), and the trail buffer stays within the SSBO limit of common GL drivers.
- Local-space emitters use the right object matrix.
- Emitters on objects copied with `addObject()` no longer double free or stay silent.
- Owner velocity and rate over distance work in Mixed mode and after `burst()`.
- GPU and Mixed emitters apply *Damping*; CPU Brownian motion matches the GPU backend and Blender.
- CPU trails stay attached to their particles during prewarm.
- Sorted local-space CPU particles are ordered in view space.
- Sorted emitters refresh their shadows correctly.
- Two particle systems sharing the same settings on one object are kept apart.
- Each CPU particle keeps the same morph target point for its whole life.
- The flipbook operators find the flipbook and flow images by node name.
- GPU particle buffers reset when a new game session starts.
- A one-time warning is printed when colliders (above 32) or sub-emitter events (above 256 per step) are dropped.

## Limitations

- Half-resolution particles are drawn after the other transparent objects, not sorted together with them.
- Dupli-instance replicas share the runtime state of their source object.
- Up to 16 scene force fields and 32 analytic colliders per scene.
