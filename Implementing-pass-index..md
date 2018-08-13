BFBGE and UPBGE were not supporting all the information from the `Object Info` node :

![object_info_node](https://user-images.githubusercontent.com/8046004/44042533-c9a5f866-9f20-11e8-8b3d-042edcf8ec97.png)

This wiki is describing the modifications step by step of the sources to make this node works in game.

In this node `Location` is the object position, this one is properly updated. `Object Index` is the `Pass Index` in the object `Relations` panel. `Material Index` is the `Pass Index` property in material `Render Pipeline Options` (for node materials) or `Options` (for simple materials).
For this last panel the option isn't exposed but exists. To show it in the UI the python script located in release/scripts/startup/bl_ui/properties_material.py must be modified. The class `MATERIAL_PT_game_options` is managing the properties in the `Options` panel when the game engine is selected.