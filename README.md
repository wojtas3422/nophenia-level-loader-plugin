# Nophenia custom level creation guide

## Decompiling the game
You need to extract the original game's assets in order to make custom levels. Use [GDRE tools](https://github.com/GDRETools/gdsdecomp/releases).

From the github page download the correct GDRE tools release for your operating system.

![Github releases page for GDRE tools. Highlighting the windows, macos and linux download options.](guideImages/releasezip.png)

Extract the provided zip and launch GDRE tools.

Click on RE tools -> Recover project.

![GDRE window, RE Tools -> Recover Project...](guideImages/gdre.png)



**Finding your nophenia install**

![nophernia inside the steam library right click -> Manage -> Browser local files](guideImages/nopheniaInstall.png)

Select ``nophenia.exe`` (or ``nophenia.x86_64`` on linux) from your steam install when prompted by GDRE.
After that select the folder you want the nophenia project to be extracted to and press Extract.

![GDRE prompt for extracting nophenia](guideImages/extract.png)

## Downloding godot and importing the project
Download [Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/)

![godot download page, version 4.7](guideImages/godot.png)

Extract the zip and launch godot.

Press "Import" and open up your extracted nophenia folder and choose ``project.godot``.

![Import button inside the godot project manager window](guideImages/godotProject.png)

Then press "Import" when prompted. Godot should open the nophenia project.

## Making custom levels
The recommended way of exporting and making your levels is by using the godot plugin.

Download the ``nophenia_level_exporter_plugin.zip`` file from the [releases page.](https://github.com/wojtas3422/nophenia-level-loader-plugin/releases)

Extract the zip file and move it into the ``addons`` folder in your godot project.

Your folder structure should look as in the following picture:

![res://addons/nophenia_level_exporter/plugin.cfg](guideImages/pluginStructure.png)

Then press "Project" at the top left corner of godot -> Project settings -> Plugins -> Check "nophenia Level Exporter"

A tab should appear on the top of the godot window. Use it to create and export your level.

### Making and exporting your map
After opening the level exporter tab fill out your name and your map pack name and press "Create Template".

![Map creator / template creator ui](guideImages/mapCreator.png)

This will create the neccessary folders for your map.

 **Remember to keep only one .tscn file in the map root, if you need to import your .tscn files make a subfolder for them.**

![Template directory for a map](guideImages/template.png)


Rename the first two nodes in your map so they match the map name

![Nodes to rename, "stage_stageName" and "stageName"](guideImages/templateRename.png)


That's it! Start making your own level using any tools godot provides. You can additionally use assets included in the game provided you don't copy them over to your folder and use them from the project directly. The level itself will be unpacked inside the game using the same directory structure you created. You are free to create any folders and scripts for your stage.

## Testing the level
The easiest way to test your level is to make it the main scene and press play on the top right corner of your screen or by pressing ``F5``.

![Right click the scene file -> Set as Main scene](guideImages/mainScene.png)

## Exporting your level
After you finished making your level head back to the level exporter tab. Pick your map for export. And press "Export map".

**Make sure the export directory is correct. Currently it assumes you launched modded nophenia at least once. If there are any errors during export fix your export directory first!**

![Export ui for maps](guideImages/export.png)

After that the folder containing your map should open. You can now share it with anyone.


### Making level "packs"
Currently you can only have one map per one map "pack". To have maps leading into other maps you will have to create a new map "pack". Having one map leading into the another will work when you just point a interactable to it. Additionally if you publish your map on the multiplayer mod map index it will automatically download your next map if you use a interactable so you don't have to worry about people not installing every pack manually.
