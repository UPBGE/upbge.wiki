The embedded and standalone viewport are managed quite differently. The major difference is that embedded player allow to set a camera zoom which reduce or increase the render area. It when cause that the viewport management is shared only in this area for the embedded player and in all the window for the standalone player.

The embedded player render area match the camera viewport to disallow create any colored bar contrary to the standalone player.

The camera viewport (including bar for standalone player) is computed in the function `KX_KetsjiEngine::GetSceneViewport`. In this function three ways are possible to compute the viewport:
- camera user viewport. The user set a viewport in the camera to use stereo cameras. We only compute the viewport of the camera without bars.
- no camera user viewport. We only compute the viewport of the camera including the bars.
- no camera. In this case there's no bras, this can happen only in embedded player.

