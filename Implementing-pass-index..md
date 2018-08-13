BFBGE and UPBGE were not supporting all the information from the `Object Info` node :

![object_info_node](https://user-images.githubusercontent.com/8046004/44042533-c9a5f866-9f20-11e8-8b3d-042edcf8ec97.png)

This wiki is describing the modifications step by step of the sources to make this node works in game.

In this node `Location` is the object position, this one is properly updated. `Object Index` is the `Pass Index` in the object `Relations` panel. `Material Index` is the `Pass Index` property in material `Render Pipeline Options` (for node materials) or `Options` (for simple materials).
For this last panel the option isn't exposed but exists. To show it in the UI the python script located in release/scripts/startup/bl_ui/properties_material.py must be modified. The class `MATERIAL_PT_game_options` is managing the properties in the `Options` panel when the game engine is selected.

```python
class MATERIAL_PT_game_options(MaterialButtonsPanel, Panel):
    bl_label = "Options"
    COMPAT_ENGINES = {'BLENDER_GAME'}

    @classmethod
    def poll(cls, context):
        mat = context.material
        engine = context.scene.render.engine
        return check_material(mat) and (mat.type in {'SURFACE', 'WIRE'}) and (engine in cls.COMPAT_ENGINES)

    def draw(self, context):
        layout = self.layout

        base_mat = context.material
        mat = active_node_mat(base_mat)

        split = layout.split()

        col = split.column()
        if simple_material(base_mat):
            col.prop(mat, "invert_z")
            sub = col.row()
            sub.prop(mat, "offset_z")
            sub.active = mat.use_transparency and mat.transparency_method == 'Z_TRANSPARENCY'
        sub = col.column(align=True)
        sub.label(text="Light Group:")
        sub.prop(mat, "light_group", text="")
        row = sub.row(align=True)
        row.active = bool(mat.light_group)
        row.prop(mat, "use_light_group_exclusive", text="Exclusive")
        row.prop(mat, "use_light_group_local", text="Local")

        col = split.column()
        col.prop(mat, "use_mist")
        col.prop(mat, "use_vertex_color_paint")
        col.prop(mat, "use_vertex_color_light")
        col.prop(mat, "use_object_color")
        col.prop(mat, "use_instancing")
```

All the python script in bl_ui/ are using a common syntax to expose properties:
```python
widget.prop(obj, "name")
```

The widget can be either a column, a row a sub panel, depending on the placement desired. `obj`is the object used to take the property from and `"name"` the property name, in consideration `obj.name`must exist.

Our property is `Material.pass_index` and we want is under `Geometry Instancing`property aligned with the same column. Then the line `col.prop(mat, "pass_index")`is added and the panel looks:

![material_ui](https://user-images.githubusercontent.com/8046004/44043364-fb3f1a22-9f22-11e8-9fb7-16e4641831b8.png)

