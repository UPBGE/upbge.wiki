[[https://github.com/UPBGE/Images/blob/master/0.2.5/release.png|alt=]]

# New Features

## XXXXXXXX

## XXXXXXXX

## Revert Bullet multithreading

Bullet library is ...

See also: [XXXXXXX](https://github.com/UPBGE/blender/commit/XXXXXXX).

## Procedural textures added in node editor
[[https://github.com/UPBGE/Images/blob/master/0.2.5/procedural-textures.png|alt=]]

A new category called "Patters" was added in the node editor. Inside this category will be a lot procedural texture nodes.

## FXAA added to the Antialiasing menu
[[https://github.com/UPBGE/Images/blob/master/0.2.5/fxaa.png|alt=]]

With this new option MSAA and FXAA antialiasing methods are included by default

## Expose parallax component for material texture
[[https://github.com/UPBGE/Images/blob/master/0.2.5/parallax-component.png|alt=]]

Previously parallax node was able to select an other texture component than alpha thanks to a enum option.
This option is ported to material texture and so visible in material texture parallax panel.
The value is defaulted to alpha for versioning and new textures.

## Restore Object info node
[[https://github.com/UPBGE/Images/blob/master/0.2.5/info-node.png|alt=]]

Previously the object info node was doing nothing directly by the fact that GPU_material_bind_uniforms was using nullptr for the last argument corresponding to the float array of object info.

The pass indices used by the object info is stored either in the blender material and the game object under the same variable m_passIndex.
The object is coppying this value to the mesh user and BL_BlenderShader::Update is called with the material pass index as argument and inside it get the object pass index from the mesh user. These information are used to set the object info and the random value is computed from the hash of the mesh user client object, a per object value.

The pass index is exposed in python too under attributes:
```
KX_BlenderMaterial.passIndex
KX_GameObject.passIndex
```
Example: [ge_pass_index.zip](https://github.com/UPBGE/blender/files/2284431/ge_pass_index.zip)

## Various

- Allow KX_LibLoadStatus.onFinish to call python method. (see [0da4cda](https://github.com/UPBGE/blender/commit/0da4cda))
- Support backtrace file writing for blenderplayer. (see [344493c](https://github.com/UPBGE/blender/commit/344493c))
- Allow convex hull shape reinstancing. (see [7d33328](https://github.com/UPBGE/blender/commit/7d33328))


# Refactor and Clean ups
- Make Python 3.7 by default in MacOSX. (see [7013837](https://github.com/UPBGE/blender/commit/7013837))
- Generalize override camera projection matrix. (see [a2de330](https://github.com/UPBGE/blender/commit/a2de330))
- Simplify camera viewport. (see [5cf021d](https://github.com/UPBGE/blender/commit/5cf021d))
- Manage per eye projection and modelview camera setting. (see [3da78e0](https://github.com/UPBGE/blender/commit/3da78e0))
- Code refactor to work with opengl compatibility mode in MacOs. (see [be25fdd](https://github.com/UPBGE/blender/commit/be25fdd))


# Bug Fixes
- Fix capsule shape dimensions. (see [87836bc](https://github.com/UPBGE/upbge/commit/87836bc))
- Fix conversion of realtime maps. (see [1e764cb](https://github.com/UPBGE/upbge/commit/1e764cb))
- Fix character collision detection. (see [af13cc3](https://github.com/UPBGE/upbge/commit/af13cc3))
- Fix "value in inputs[x].[queue/values/status]". (see [6f82696](https://github.com/UPBGE/upbge/commit/6f82696))
- Fix for Windows x86 UPBGE crashing at start. (see [c79a076](https://github.com/UPBGE/upbge/commit/c79a076))
- Fix property and file name string size for components. (see [facaf72](https://github.com/UPBGE/upbge/commit/facaf72))
- Fix bullet ghost constraint solver. (see [c876c51](https://github.com/UPBGE/upbge/commit/c876c51))
- Fix object render settings for batching groups. (see [014bb4c](https://github.com/UPBGE/upbge/commit/014bb4c))
- Fix mesh polygon count. (see [80827a5](https://github.com/UPBGE/upbge/commit/80827a5))
- Fix UniformInfo < operator. (see [30ddd0c](https://github.com/UPBGE/upbge/commit/30ddd0c))
- Fix batching uvs and colors. (see [1d09933](https://github.com/UPBGE/upbge/commit/1d09933))
- Fix modifier deformer normal recalculation. (see [a88fa48](https://github.com/UPBGE/upbge/commit/a88fa48))
- Fix for mouse actuator return value. (see [60d29a4](https://github.com/UPBGE/upbge/commit/60d29a4))
- Fix KX_SteeringActuator.navmesh assignement. (see [e39cfc5](https://github.com/UPBGE/upbge/commit/e39cfc5))
- Fix duplication of navigation mesh objects. (see [9eff631](https://github.com/UPBGE/upbge/commit/9eff631))
- Fix header for signal enum. (see [a31c9c0](https://github.com/UPBGE/upbge/commit/a31c9c0))
- Fix MSVC build converting from LPVOID to LPCSTR. (see [df14276](https://github.com/UPBGE/upbge/commit/df14276))
- Fix geometry instancing mesh sort. (see [b56449c](https://github.com/UPBGE/upbge/commit/b56449c))
- Fix ray cast mask compilation warning. (see [157077f](https://github.com/UPBGE/upbge/commit/157077f))
- Fix frame buffer copy shader. (see [d491c4f](https://github.com/UPBGE/upbge/commit/d491c4f))
- Fix shape replacement for character. (see [3129f59](https://github.com/UPBGE/upbge/commit/3129f59))
- Fix KX_Mesh.transformUV with invalid UV layer. (see [732ba41](https://github.com/UPBGE/upbge/commit/732ba41))
- Fix components of group instances. (see [1522a0f](https://github.com/UPBGE/upbge/commit/1522a0f))
- Fix LibFree of library created with LibNew. (see [b244e52](https://github.com/UPBGE/upbge/commit/b244e52))
- Fix keyboard sensor second modifier. (see [61d044b](https://github.com/UPBGE/upbge/commit/61d044b))
- Make selected text symbols visible
- Fix ReplacePhysicsShape default return value. (see [527624f](https://github.com/UPBGE/upbge/commit/527624f))
- Fix python reference counting for KX_GameObject.collide(obj). (see [7176714](https://github.com/UPBGE/upbge/commit/7176714))
- Fix camera frustum update. (see [2b27272](https://github.com/UPBGE/upbge/commit/2b27272))
- Fix camera user viewport. (see [dce9571](https://github.com/UPBGE/upbge/commit/dce9571)) 
- Repair backface culling. (see [50e70a0](https://github.com/UPBGE/upbge/commit/50e70a0))
- Fix collision sensor drawing in debug builds. (see [32cb861](https://github.com/UPBGE/upbge/commit/32cb861))
- Fix/tweak default theme. (see [23ef1fe](https://github.com/UPBGE/upbge/commit/23ef1fe))
- Fix ImageRender modelview matrix. (see [5431ec7](https://github.com/UPBGE/upbge/commit/5431ec7))
