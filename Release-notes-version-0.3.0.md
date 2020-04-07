[[https://github.com/UPBGE/upbge/blob/master/release/datafiles/splash_2x.png|alt=]]

# New Features

## Blender viewport integration (Eevee, Grease pencil or Workbench (only in viewport render mode))

The new and famous Blender viewport engine is now used by UPBGE. Additionally, we can use the other engines availables, as grease pencil or workbench.

Moreover, there is an option to reproduce the viewport exactly as blender one (including the icons, etc)

## New Collection actuator

The Collection actuator is meant to replace a part of Scene actuator.

In the Scene actuator we had:

Overlay Scenes which were used by the ones who use bge to create games
Suspend/Resume Scene
The Collection actuator can replace this logic.

Suspend/Resume have 3 options:
logic (suspend/resume logic + animations for all objects + children in the collection)
physics (suspend/resume physics for all objects + children in the collection)
visibility (suspend/resume visibility/render for all objects + children in the collection)
Overlay has 2 modes:
Add overlay collection (render all objects of the collection with a selected camera in overlay)
Remove overlay collection
The camera used to render in overlay must not be used neither for ImageRender, neither as main active camera.

The objects of the overlay collection are only influenced by the lights which are in overlay collection.
Anyway, it is recommended to not use lights (only emission shaders) to avoid extra performance cost.

I guess Overlay render pass can have a BIG performance impact on low end GPUs because it requires an ENTIRE extra render pass.

On code side:

I choosed to make GPUViewport a member of KX_Camera. Then each camera can have its GPUViewport with it's own render data. This was few changes done in ImageRender and in the main render loop.

I implemented SuspendLogicRecursive on the model of SuspendPhysicsRecursive and SetVisibleRecursive. This is just the sensors which are disabled. I didn't tested but the internal logic was already implemented in SCA_ISensor.

About the overlay render pass:

All objects inside the "overlay collection" are flagged with OB_OVERLAY_COLLECTION when an overlay collection is added.

When eevee's cache is "populated", if the object is not flagged, it will be rendered in normal render pass, else it will be rendered in overlay render pass.

Main Render camera and others active cameras (ImageRender..) are always rendered before Overlay Render Camera.

When we Render Overlay Camera, we disable background rendering and we choose a special openGL "blend mode" to do the overlay.

quick tuto i did this morning:

https://user-images.githubusercontent.com/10052509/73925644-a9f3a000-48ce-11ea-9613-b6321571e8a1.gif

# New Tips

## Using bpy library

Now it is possible to use bpy in embedded and player!!!!

Actually, I strongly recommend to use Python Tooltips in User Preferences > Interface:

[[https://user-images.githubusercontent.com/10052509/74312824-b8303900-4d72-11ea-81e8-cdc40ce042ea.jpg|alt=]]

If you do changes only with bpy, but that nothing is moving in the scene, you need to validate the changes with:

#IMPORTANT
bge.logic.getCurrentScene().resetTaaSamples = True #to call each time you do something with bpy only

#IMPORTANT TOO
In 2.8 bge, KX_GameObject is just a "container for a Blender Object.
You can access this Object like that:
<pre><code>
kxscene = bge.logic.getCurrentScene()
kxob = bge.logic.getCurrentController().owner
ob = kxob.blenderObject
</code></pre>

From there you can extrapolate:
<pre><code>
kxLight = bge.logic.getCurrentScene().objects["Point"]
obLight = kxLight.blenderObject.data
def increaseLightPower():
    obLight.energy += 0.1
    kxscene.resetTaaSamples = True
</code></pre>

## Using audaspace python library

The API changed a bit. Check this updated tutorial:
[[https://audaspace.github.io/bindings/tutorials.html]]

## Using external python libraries

<pre><code>
import bpy,pip,subprocess,bge


if bge.logic.getCurrentController().sensors['Always'].positive:
    pybin = bpy.app.binary_path_python
    subprocess.check_call([pybin, "-m", "pip", "install", "--upgrade", "pip"])
    subprocess.check_call([pybin, '-m', 'pip', 'install', 'gTTS'])    
    print('installed gTTS')

    from gtts import gTTS   
    from io import BytesIO
     
    # Controls all audio that plays during game

    mp3_fp = BytesIO()
    tts = gTTS('hello there G-T-T-S is working',lang='en')

    tts.save('hello.mp3')

    from bge import logic
    import aud
    print(dir(aud))
    # The device which plays all sounds
    device = aud.Device()
    print(dir( aud.Sound))
    factory = aud.Sound.file('hello.mp3')

    #sound = aud.Sound.
    handle = device.play(factory)
</code></pre>

## Animated textures (Spreadsheets)
The former feature to play animated textures was removed during the eevee refactor. Now it is possible to replicate the same functionality using nodes and object color. You can see an example here below (Thanks to Jacob Merrill (BluePrintRandom)):
<pre><code>
1. Add an uv input node
2. Add a vector math node
3. Connect UV node to top input of vector math node
4. Add object info node - connect object color to math node input 2
5. Connect math node to texture node vector input
</code></pre>

Below, if you click on the image, you can see a video tutorial on how to implement it:
[![Spreadsheet video](https://i.ytimg.com/vi/B-firZvKgCA/mqdefault.jpg)](https://www.youtube.com/watch?v=B-firZvKgCA)

Example archive: [fire_sprite.zip](https://github.com/UPBGE/upbge/files/4200519/fire_sprite.zip)

The object color is in object property tab in render viewport display and you can change these values, and keyframe them.

## Artifacts

Viewport denoising can cause some glitches/artifacts when camera is moving.

You can try to disable it in render tab > sampling.

A. You can add either the fxaa glsl filter:
1. In text editor > templates > openGL shading langage, click on fxaa.glsl to open the filter in the text editor.
2. On the main camera, add an always sensor (without pulse mode), add a custom 2D filter actuator and select fxaa.glsl. Link sensor and actuaor.

B. You can use either builtin SMAA filter in render tab > sampling.

Start game to see if it improves the rendering.

Note: Disabling viewport denoising can impact other eevee's post processing effects (AO for example), then if you disable viewport denoising, some eevee's post processing effects won't work properly.

## Vehicle wrapper python component template (by Nestanqueiro)
import car object geometry - apply modifiers and join everything...

Rotate vehicle so that front of vehicle faces -Y, or downwards viewing from top.
Apply rotation and scale and make physics "no colision".

If single geometry, separate each wheel and reset origin to centre of geometry,
optionally rename each wheel accordingly, to easily identify later.

Add subdivided cube with Shrinkwrap Modifier to envelop car body.
Set physics to Rigid Body, collision bounds to triangle mesh.
Parent car's body to cube and set drawmode to wireframe.

Select cube, add **vehicle.setup** component.
Set Mass, Stability, and set each wheel by name.
Set other settings in component.

Simplest way to manipulate the vehicle:
Add a float "force" property and a float "steer" property.
Add keyboard sensors with TRUEPULSE to add to steer and force property.
Add negative numbers to reverse directions.
to read the speed add a "speed" property and read it.

<a href="https://ibb.co/L8vg0Yx"><img src="https://i.ibb.co/JKCpcmv/Capture.jpg" alt="Capture" border="0"></a>

Demo .blend:
https://drive.google.com/file/d/1_ij16K5lFQXfQhD40vGsYLLBpF0wTLnB/view?usp=sharing


# Clean up and refactors
- Improve
- Use 


# Bugs fixed
- Fix 
- Fix 

