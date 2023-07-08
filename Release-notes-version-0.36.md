[[https://github.com/UPBGE/upbge/blob/upbge-v0.36-release/release/datafiles/splash.png|alt=]]
# New Features
## Most of new features comes from Blender development itself.

You can see what Blender developers did in blender release notes:

https://wiki.blender.org/wiki/Reference/Release_Notes from 3.0 to 3.6!

## Convert DupliGroups/Instance collections at bge runtime.

Instance Collections (which replaced groups), can now be converted during bge runtime.

Previously, convertBlenderObject() was only used to convert single Objects into GameObjects at runtime.

But in some case, it can be interesting to convert several objects at the the time in order to recreate relationships between them (to import complete rigged characters, to import a raggdoll made with several objects, or more generally to import several objects with some relations...)

Then convertBlenderObject was adapted to support Instance Collections conversion.

### Enable support of SoftBody volumes when we uncheck Shape Match

### Add the ability to play NLA tracks with Action actuator

Test file: https://ufile.io/k724j501

### Add the possibility to convert actions at runtime

This patch does 2 things:

- When we append a cube which has an action actuator, then convert the cube with convertBlenderObject, the action is registered in logic manager and can be played without doing anything on user side.

- It adds an API to register a bpy.types.Action in the logic manager. Like that we can append only an action and play it.
A counterpart is added to unregister the Action from the logic manager. It doesn't free the Action itself but you need to unregister the action from the logic manager before freeing it with bpy.data.actions.remove(Action, do_unlink=True).
parenthesis: convertBlenderObject and derived methods counterpart is endObject. libLoad had a libFree counterpart which was unregistring loaded actions. So I added this counterpart for Actions only.

test files:

1) launcher to append a cube with an action actuator:
https://ufile.io/e1vpfbnh
2) launcher to append only a bpy.types.Action:
https://ufile.io/j8iivkbe (this one)
3) Library (to append either the cube, either the action only):
https://ufile.io/esuqx6ud

### Remove hardcoded limit for objects linked in logic bricks editor

### Allow antialiasing for ImageRender if nothing is moving
test file: https://ufile.io/0phjzqrt

### Allow full rendered passes in ImageRender (high perf cost) It allows for example to composite the main render pass with a full soft shadows pass.

Or to display each frame a fully antialiased render.

If we set samples to 16 for example, the scene (COMBINED pass or other passes like SHADOWS, MIST, AO...) will be rendered 16 times in 1 frame (just for ImageRender) so the performances cost is very high.

See render_passes (v3d.shading.render_pass) documentation in API.

### Add number of render passes per frame option
(was only available for ImageRender previously)

### Add an option for AddObject to duplicate object data

This adds code to duplicate completely a gameobject with its data.

Limitation:

- It concerns only the object and not it's potential children for now to simplify.
- As there is an existing bug when creating softbody with scale not applied, I didn't took into account scale when spawning a softbody (only position and orientation (not ori.scaled(scale))

2 test files:

[AddSoftBody.zip](https://github.com/UPBGE/upbge/files/6565456/AddSoftBody.zip)
[dup_mat.zip](https://github.com/UPBGE/upbge/files/6565457/dup_mat.zip)

### Add an option to update LOD physics

Update LOD physics shape in the same time than render shape

### Allow hidden lodlevels to be evaluated by depsgraph
test file: https://ufile.io/yz2l6xf3

### Add experimental support for openXR

### Allow activity culling for all object types (except cam)

### Add realtime compositor in viewport

### Option for Show Profile and Debug Properties in bigger size for High Dpi Screens

### Remove specific SMAA antialiasing option as it was added SMAA in realtime compositor

Test file for upbge: https://ufile.io/efo9upiy (type keyboard M with mouse cursor over anti-aliasing node to mute/unmute and see the difference)

### Recovered angular servo control motion logic brick

### Add geometry nodes action animation 

Additionally, refactor world & material code. Now, the 3 nodetrees are evaluated under the NodeTree code.

### Add a "Soft Shadow Override" per light switch

### 4 extra buttons added for Mouse 
Current gaming mouses use to have 4 or even 6 buttons normally. Now, we add to support for these buttons.
Support is added for logic bricks and python. Buttons 6 & 7 can need external configuration as they are positions for programmable buttons.

### Support for Grease Pencil modifiers animation added 
The grease pencil action animation can be done animating timeoffset modifier frame parameter.

### Use the up-to-date dshow format instead of death vfwcap format for camera capture

This way we can capture high resolutions from Camera under Windows.

Additionally a fallback format is introduced. With this change whether the format introduced is not compatible with the camera specs then UPBGE captures in the default camera format avoiding black screens.

### New video play and video capture component template



## Python API
### Add an API to get Material from KX_BlenderMaterial (08dd500ac9dd8fa44b14143861b57d5b4b6b7ff9)

It is because rayCast API can return a poly, we can get the KX_BlenderMaterial, but now we want to deal with bpy materials

### Add KX_GameObject API to get/set friction at runtime (cf69def11a49c28b9fcd9ed7ff75c0502c225b14)

The object must have a physics controller for the friction to be applied, otherwise the friction value will be returned as 0.0.

### Add code to convert appended actions during runtime (992b7c7c08cf084d4892574bc1e34dd666a1ea4f)

Using convertBlenderAction(bpy.types.Action)

### Add a conterpart to convertBlenderAction

libLoad had an option to load actions. When libFree was called, the actions loaded were unregistered from logic manager.

Then an API to unregister actions from logic manager is added.

It doesn't free the Action itself. To totally delete the action, bpy.data.actions.remove(Action, do_unlink=True) has to be called after the action has been unregistered from the logic manager.

### ImageRender pre/post_draw callbacks 

With recent custom bge loop refactor, it was not possible anymore to set evaluated scene render options before ImageRender pass.

It can be interesting to set these options:

- It is better to use evaluated scene before when we set the render options because the depsgraph is not notified to do an extra draw pass for no reason.
- We might want to set background transparent or disable post processing effects before ImageRender pass.

To make this possible again, pre_draw callbacks are implemented and inserted after BKE_scene_graph_update_tagged and before the image render bge draw loop.

Test file: https://ufile.io/kx28163c

Side note:

ImageRender often requires to hide some objects before the ImageRender pass. I think that for performances, it would be better to use ob_eval.hide_viewport = True than to use kxob.visible = False because KX_GameObject::SetVisible is using depsgraph which can be a bit slow. Furthermore, there if ob_eval visibility state is changed, it is just during ImageRender pass, there should be no need to restore visibility after bge.tex.refresh() contrarly to if we use kxob.visible

### Add joystick vibration API to SCA_PythonJoystick
Additionally, little improvements to Vibration actuator and vibration
actuator API.

Example of use for new API:

import bge

joysticks = bge.logic.joysticks

for joy in joysticks:
    if joy is not None:
        if joy.hasVibration is True:
            joy.strengthLeft = 0.9
            joy.strengthRight = 0.1
            joy.duration = 2000   # 2 seconds
            joy.startVibration()
            
            
### Character maximum slope python functions recovered