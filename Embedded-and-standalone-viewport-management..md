# Introduction

The embedded and standalone viewport are managed quite differently. The major difference is that embedded player allow to set a camera zoom which reduce or increase the render area. It causes that the viewport management is shared only in this area for the embedded player and in all the window for the standalone player.

# Viewport

The particularity of the embedded player is that its render area match the camera viewport which avoid create any colored bar contrary to the standalone player.

The camera viewport (including bar for standalone player) is computed in the function `KX_KetsjiEngine::GetSceneViewport`. In this function three ways are possible to compute the viewport:
- camera user viewport. The user set a viewport in the camera to use stereo cameras. We only compute the viewport of the camera without bars.
- no camera user viewport. We only compute the viewport of the camera including the bars.
- no camera. In this case there's no bras, this can happen only in embedded player.

# Mouse coordinates

The mouse coordinates is depending of the render area, for embedded player is all the part rendered because of the non-existence of the bars, but for standalone player the bars are possible here so the mouse coordinates doesn't looks the same as the embedded player. This is not a bug as bars are included in the render area.