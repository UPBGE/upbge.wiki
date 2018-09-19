[[https://github.com/UPBGE/Images/blob/master/0.1.8/release.png|alt=]]

### Environment lighting python API

The user can now access to environment lighting attributes for custom shader purpose, these values are read only and named:
```python
KX_WorldInfo.envLightEnabled
KX_WorldInfo.envLightColor
```

See also: [ff22b63](https://github.com/UPBGE/blender/commit/ff22b63)


### Shadow slope bias

Shadow slope bias is a technique to avoid shadow acne based on the receiver geometry slope, to proceed this bias the fragment position to test for shadow is moved of the view normal multiplied by a factor exposed in UI:

[[https://github.com/UPBGE/Images/blob/master/0.1.8/shadow_bias_ui.png|alt=]]

[[https://github.com/UPBGE/Images/blob/master/0.1.8/shadow_bias.png|alt=]]

Left: bias of 0.1 and slope bias of 0.5, right: bias of 3.0 and slope bias of 0.0, notice the shadow gap.

See also: [d552c83](https://github.com/UPBGE/blender/commit/d552c83)


### Blenderplayer anisotropic command option

Anisotropic filtering is technique to improve the texture mipmapping, it had four values possible: 2, 4, 8, 16. These value can be set in blender in user settings and now too in the blenderplayer by specifying the option `-m` in command line:

`blenderplayer -m 8 file.blend`

See also: [dac65de](https://github.com/UPBGE/blender/commit/dac65de)


## Clean up and refactors
- Use one display array bucket per deformer. (see [1b30104](https://github.com/UPBGE/blender/commit/1b30104))
- Render with storage info instead of display array bucket. (see [6845f2b](https://github.com/UPBGE/blender/commit/6845f2b))
- Use VBO index buffer for polygon sort. (see [8e2a271](https://github.com/UPBGE/blender/commit/8e2a271))
- Simplify derived mesh draw. (see [034494](https://github.com/UPBGE/blender/commit/034494))
- Remove unused function and arguments in GameLogic/. (see [e7ef47b](https://github.com/UPBGE/blender/commit/e7ef47b))
- Refactor render node system. (see [0aad135](https://github.com/UPBGE/blender/commit/0aad135))
- Optimize timer logger. (see [3e25f79](https://github.com/UPBGE/blender/commit/3e25f79))
- Use KX_GameObject in KX_Scene and object actuators. (see [7a91011](https://github.com/UPBGE/blender/commit/7a91011))
- Manage python namespace in SCA_PythonController. (see [cfcf5fa](https://github.com/UPBGE/blender/commit/cfcf5fa))

## Bugs fixed
- Fix commented LibLoad async option. (see [d09038](https://github.com/UPBGE/blender/commit/d09038))
- Fix vertex attributes of derived mesh. (see [ac2fba3](https://github.com/UPBGE/blender/commit/ac2fba3))
- Fix polygons sort with derived mesh. (see [114230c](https://github.com/UPBGE/blender/commit/114230c))
- Fix removed constraints when suspending physics. (see [00836b4](https://github.com/UPBGE/blender/commit/00836b4))
- Fix redundant #version shader directive. (see [fedadad](https://github.com/UPBGE/blender/commit/fedadad))
- Fix reinstance physics mesh with wire material. (see [3801c52](https://github.com/UPBGE/blender/commit/3801c52))
- Fix uses lighting flag. (see [b56245d](https://github.com/UPBGE/blender/commit/b56245d))
