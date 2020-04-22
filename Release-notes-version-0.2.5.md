[[https://github.com/UPBGE/Images/blob/master/0.2.5/release.png|alt=]]

# New Features

## Improved 

## Optimized 


## Revert Bullet multithreading

Bullet library is update to its latest release version (2.87) which provides a multithreading support over 4 units used for collisions and constraints. The user point of view doesn't change excepted for `KX_CharacterWrapper` which use a vector for member `gravity` instead of a float before.
The multithreading is automatically enabled and decreases physics time by about 2.

See also: [96148a6](https://github.com/UPBGE/blender/commit/96148a6).

## Dynamic 

## Light 

## Color 

## Libload fixes

## Various

- Allow KX_LibLoadStatus.onFinish to call python method. (see [0da4cda](https://github.com/UPBGE/blender/commit/0da4cda))
- Support backtrace file writing for blenderplayer. (see [344493c](https://github.com/UPBGE/blender/commit/344493c))


# Refactor and Clean ups
- Make Python 3.7 by default in MacOSX. (see [7013837](https://github.com/UPBGE/blender/commit/7013837))

- Cleanup mesh layers info. (see [39ae7f9](https://github.com/UPBGE/blender/commit/39ae7f9))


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
- Fix geometry instancing mesh sort. 
- Fix ray cast mask compilation warning. 
- Fix frame buffer copy shader. 
- Fix shape replacement for character.  
- Fix KX_Mesh.transformUV with invalid UV layer. 
- Fix components of group instances. 
- Fix LIbFree of library created with LibNew. 
- Fix keyboard sensor second modifier. 
