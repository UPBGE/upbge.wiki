WORK IN PROGRESS

Photo release

# New Features
### Feature 1
### Feature 2

# Compatibility issues
- Rename `async` parameter from `LibLoad` as is a reserved word in Python 3.7. Now is named `asynchronous`. For example, you can use it this way now:

```python
bge.logic.LibLoad(path, 'Scene', asynchronous=True)
```

See also: [1959ed2](https://github.com/UPBGE/blender/commit/1959ed2)

# Refactor and Clean ups
- Cleanup `KX_NavMeshObject.[h/cpp]`. (see [b2293e9](https://github.com/UPBGE/blender/commit/b2293e9))
- Cleanup `KX_SteeringActuator.[h/cpp]`. (see [615cdb0](https://github.com/UPBGE/blender/commit/615cdb0))
- Use `std::vector` for path instead of float array for nav mesh. (see [86cf416](https://github.com/UPBGE/blender/commit/86cf416))
- Use slot to store information around display arrays in `RAS_Deformer`. (see [404070c](https://github.com/UPBGE/blender/commit/404070c))
- Cleanup mesh layers info. (see [39ae7f9](https://github.com/UPBGE/blender/commit/39ae7f9))
- Replace display array modification flag by update client/server. (see [87a7e65](https://github.com/UPBGE/blender/commit/87a7e65))
- Cleanup `KX_Scene.[h/cpp]`. (see [1973f22](https://github.com/UPBGE/blender/commit/1973f22))
- Remove Hungarian notation. (see [555e650](https://github.com/UPBGE/blender/commit/555e650))
- Remove unused `m_rootnode` member in `KX_Scene`. (see [a82e220](https://github.com/UPBGE/blender/commit/a82e220))
- Remove `m_blenderGroupObject` in `KX_GameObject`. (see [71dcfe6](https://github.com/UPBGE/blender/commit/71dcfe6))

# Bug Fixes
- Fix channel update of duplicated armatures. (see [eb0374a](https://github.com/UPBGE/blender/commit/eb0374a))
