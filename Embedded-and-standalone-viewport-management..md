# Introduction

The embedded and standalone viewport are managed quite differently. The major difference is that embedded player allow to set a camera zoom which reduce or increase the render area. It causes that the viewport management is shared only in this area for the embedded player and in all the window for the standalone player.

To adjust the camera viewport to the render area, framing is used. Three framing modes are possible.


**Letter box**
This framing adjust to the render area by adding colored bars. In embedded player the render area match the camera viewport so the bars is draft only by the `LA_BlenderLauncher`.
Whereas, the standalone player lets the camera viewport different from the render area and the bars are computed in `RAS_FramingManager::ComputeViewport`

**Extend**
This framing mode deform the camera viewport to match the render area, all the compute for both standalone and embedded player is done in `RAS_FramingManager::ComputeViewport`

**Scaling**
This framing mode scale the camera viewport to match the render area, all the compute for both standalone and embedded player is done in `RAS_FramingManager::ComputeViewport`