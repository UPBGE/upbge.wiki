![](https://github.com/UPBGE/Images/blob/master/0.2.1/Screenshot_20171009_113240.png)

# New Features
### Profile render queries

A new option named `Show Render Queries` is implemented to display three render query: samples passed query, primitives passed and time passed.
The UI is near to profiler option:

![render_queries_ui](https://github.com/UPBGE/Images/blob/master/0.2.1/render_queries_ui.png)

When enabled the text displayed looks like:

![render_queries](https://github.com/UPBGE/Images/blob/master/0.2.1/render_queries.png)

See also: [92cc0fc](https://github.com/UPBGE/blender/commit/92cc0fc)


### Multiple physics constraint solvers

The user is now able to select the physics constraint solver, the default solver was and is sequential solver. Four different solvers are available, the solver selection is in Scene panel:

![constraint_solver_ui](https://github.com/UPBGE/Images/blob/master/0.2.1/constraint_solver_ui.png)

The user must deeply test physics constraint solver before using it as default.

See also: [be8fb93](https://github.com/UPBGE/blender/commit/be8fb93)

### Soft body iteration limitation

The soft body position and cluster iteration are not limited now to small value but to 1000 for both.

See also: [6c7862b](https://github.com/UPBGE/blender/commit/6c7862b)

### Soft body bending constraint distance

Soft body bending constraint option helps to rigidify soft bodies, a second option named Bending Distance indicate the distance of the constraint used to rigidify the body. The larger this value, the more rigid the body will be.

The UI option looks as follow:

![bending_distance_ui](https://github.com/UPBGE/Images/blob/master/0.2.1/bending_distance_ui.png)

See also: [5fde4ed](https://github.com/UPBGE/blender/commit/5fde4ed)

### Python functions keywords
Python functions in `KX_GameObject` using more than two optional arguments are converted to use keyword arguments now. For example the user can type:

`obj.rayCast(objto="Target", dist=100, mask=0xFF00)`

Instead typing all the arguments until the last used.

See also: [0bf834f](https://github.com/UPBGE/blender/commit/0bf834f)

# Refactor and Clean ups
- Remove `BL_ArmatureObject::m_pose`. (see [9a092bd](https://github.com/UPBGE/blender/commit/9a092bd))
- Cache polygon center for polygon sort. (see [6817669](https://github.com/UPBGE/blender/commit/6817669))
- Use C++11 range loop instead of std iterator. (see [a3a1b45](https://github.com/UPBGE/blender/commit/a3a1b45))
- Minor optimizations related to rasterizer. (see [44f58dc](https://github.com/UPBGE/blender/commit/44f58dc))
- Call ProcessLighting only when detecting custom shader. (see [6314b1f](https://github.com/UPBGE/blender/commit/6314b1f))
- Rename `RAS_[I]TexVert` to `RAS_[I]Vertex`. (see [64ad74a](https://github.com/UPBGE/blender/commit/64ad74a))
- Cleanup face orientation management. (see [9dc8173](https://github.com/UPBGE/blender/commit/9dc8173))
- Cleanup deformers. (see [57bcebb](https://github.com/UPBGE/blender/commit/57bcebb))
- Cleanup libload scene merging. (see [1d5e6fc](https://github.com/UPBGE/blender/commit/1d5e6fc))
- Refactoring scene shader generation. (see [3d505cd](https://github.com/UPBGE/blender/commit/3d505cd))
- Remove `DerivedMesh` render. (see [7668960](https://github.com/UPBGE/blender/commit/7668960))


# Bugs fixed
- Fix assertions in aciton and physics. (see [9cc810a](https://github.com/UPBGE/blender/commit/9cc810a))
- Clarify error message for `bgl.Buffer` when sizes doesn't match (see [c8b5bb4](https://github.com/UPBGE/blender/commit/c8b5bb4))
- Allow to remove item by `CValue` type in `CListValue`. (see [830833a](https://github.com/UPBGE/blender/commit/830833a))
- Fix unormalized vehicle axis direction. (see [c24d294](https://github.com/UPBGE/blender/commit/c24d294))
- Remove inverse for ATI GPUs with geometry instancing (see [2fc13ea](https://github.com/UPBGE/blender/commit/2fc13ea))
- Prevent lighting interfering with debug draw. (see [cb18610](https://github.com/UPBGE/blender/commit/cb18610))
- Fix compound shape hierarchy. (see [4017343](https://github.com/UPBGE/blender/commit/4017343))
- Fix blendin in action actuator. (see [bcfd59e](https://github.com/UPBGE/blender/commit/bcfd59e))
- Fix mesh free from libload. (see [8c9ae8d](https://github.com/UPBGE/blender/commit/8c9ae8d))
