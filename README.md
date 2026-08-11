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
Download [Godot 4.7](https://godotengine.org/download/archive/)

![godot download page, version 4.7](guideImages/godot.png)

Extract the zip and launch godot.

Press "Import" and open up your extracted nophenia folder and choose ``project.godot``.

![Import button inside the godot project manager window](guideImages/godotProject.png)

Then press "Import" when prompted. Godot should open the nophenia project.

## Making custom levels
Create a folder called stages-unpacked inside the ``res://`` path

![res://stages-unpacked](guideImages/folder.png)

Inside it create a folder that follows the naming scheme of ``author-packName`` (for example wojtasa-testLevel).
[A sample ``stage_template.tscn`` is included in the releases page to help you get started.](https://raw.githubusercontent.com/wojtas3422/nophenia-level-loader-plugin/refs/heads/master/stage_testLevel.tscn)
Move the scene file into your ``author-packName`` folder and open it.
Rename the two highlighted nodes to your stage's name.
You might want to take a look at the properties the stage_stageName node has in the insepctor on the right side after left clicking it.

![stage_stageName and stageName nodes highlighted](guideImages/templateRename.png)

That's it! Start making your own level using any tools godot provides. You can additionally use assets included in the game provided you don't copy them over to your folder and use them from the project directly. The level itself will be unpacked inside the game using the same directory structure you created. You are free to create any folders and scripts for your stage.

## Testing the level
The easiest way to test your level is to make it the main scene and press play on the top right corner of your screen or by pressing ``F5``.

![Right click the scene file -> Set as Main scene](guideImages/mainScene.png)

### Making level "packs"
The level loader extracts the zip file as is into ``res://``, if it includes the proper folder structure. [The teleport menu mod](https://github.com/wojtas3422/nophenia-teleport-menu) (which is currently the only way of accessing custom levels) searches the ``res://stages-unpacked/`` folder for valid stage folders and ``stage_*.tscn`` files, which means every stage should be visible if you follow the naming convention.

## Exporting your level
The recommended way of exporting your levels is by using the godot plugin.

Download the ``nophenia_level_exporter_plugin.zip`` file from the [releases page.](https://github.com/wojtas3422/nophenia-level-loader-plugin/releases)

Your folder structure should look as in the following picture:

![res://addons/nophenia_level_exporter/plugin.cfg](guideImages/pluginStructure.png)

Extract the zip file and move it into the ``addons`` folder in your godot project.

Then press "Project" at the top left corner of godot -> Project settings -> Plugins -> Check "nophenia Level Exporter"

A tab should appear on the top of the godot window. Use it to export your level.