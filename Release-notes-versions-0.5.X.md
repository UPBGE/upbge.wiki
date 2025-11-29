***GPU skinning:***

There is an experimental implementation of GPU skinning.

A) Deformation limitations:

- In 0.5.0 it will only support 1 Armature with 1 child mesh.
- Deformation may differ a bit from CPU skinning version:

a) Preserve Volume option is not bundled in 0.5.0.

b) Bone envelope is not supported in 0.5.0.

c) Influences (weights) are limited to 4 per vertex (CPU version has not weights limit):
   In practice it is not noticeable in most cases.

B) Implementation technique and limitations:

- The GPU skinning implementation was done with the help of AI. In most engines, GPU skinning is using vertex shaders.
  Here, we are getting positions and normals VBO (vertex buffer objects) from the render cache and deforming those with compute shaders.
- Tangents VBO (when you have a normal map in the shader mainly), are not updated during GPU skinning for now. In practice, it can lead 
  to small differences with CPU pipeline.
- When adding new armature + child during bge runtime, each copy will have its own mesh (then its own deformation). GPU skinning
  implementation doesn't work when "UPBGE dupli base" option is checked.

This initial implementation was only integrated in bge pipeline and doesn't work when playing timeline in viewport (bge runtime only)

***Fast AddObject***

A new option is added in Object properties tab named (in UI): UPBGE dupli base.

It is a mechanism inspired from Blender DupliObject mechanism. It has been implemented with the help of AI.

Until now (in 0.3+ versions), all KX_GameObject had a single Object, and when you were adding a KX_GameObject (using logic nodes,
kx_scene.addObject(...) or edit object actuator, a partial copy of the Object was done, and fully integrated with Blender depsgraph.
It had the advantage to provide some unique properties/data to each replica, but it was a bit slow and was possibly causing stutters
when adding the new Object. Also, the more you have Objects in the scene, the more dependencies calculations were heavy.

When you mark an Object as an "UPBGE dupli base" (you need to hide it with the eye in outliner), all "copies" made from this Object
will refer to this same Object base. These "copies" are not integrated with the depsgraph. The "copies" directly inherit their transformation from old
(and fast) bge SceneGraph, they are added to a kindof dupli_list which will directly be passed to the render pipeline.
It has the advantage of being very fast (similar speed than in old bge), but these "lightweight" copies have less "unique properties/data"
than real Object copies.

Warning: Always take care to have a consistent state (same options checked) for Parent and all children (both in outliner and Object tab)

TODO: NavMesh/Sound changes from lordloki, logic nodes changes if IzaZed wants to do his release notes here,
and maybe other things.

***2D filters changes***

To be abled to run 2D filters both in OpenGL and Vulkan backends, 2D filtyers code has been adapted to follow blender ShaderCreateInfo system.

Builtin variables:
- uniform sampler2D bgl_RenderedTexture
- uniform sampler2D bgl_DepthTexture

These varibles don't need anymore to be "Declared" at the beginning of the 2D filter code (you don't need to write anymore uniform sampler2D bgl_RenderedTexture; for example, but you can use it directly in the shader code)

Builtin attributes:
- in vec4 bgl_TexCoord
- out vec4 fragColor

These attributes don't need anymore to be "Declared" at the beginning of the 2D filter code and can be used directly in shader code.

Builtin Data packed in an Uniform Buffer Object:

Following data has been packed into an ubo ("Uniform Buffer Object"):
- float bgl_RenderedTextureWidth
- float bgl_RenderedTextureHeight
- vec2 bgl_TextureCoordinateOffset[9]

It doesn't need anymore to be "Declared" at the beginning of the 2D filter code and can be used directly in shader code.

As it is packed into an ubo, you can access it like that:

- g_data.width (float)
- g_data.height (float)
- g_data.coo_offset[i] (vec4 - Note: the real offsets are in g_data.coo_offset[i].xy; it has been packed into a vec4 for ubo struct padding reasons)

The reason why these builtin uniforms have been packed into an ubo is that push_constant (uniform) size in bytes is limited to 128 bytes. To leave more room (space in bytes) for custom uniforms, these uniforms have been passed to the shader with an ubo.