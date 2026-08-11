# Nophenia custom level creation guide

## Decompiling the game
You need to extract the original game's assets in order to make custom levels. Use [GDRE tools](https://github.com/GDRETools/gdsdecomp/releases).

From the github page download the correct GDRE tools release for your operating system.

![Github releases page for GDRE tools. Highlighting the windows, macos and linux download options.](guideImages/releasezip.png)

Extract the provided zip and launch GDRE tools.

Click on RE tools -> Recover project.

![alt text](guideImages/gdre.png)



**Finding your nophenia install**

![alt text](guideImages/nopheniaInstall.png)

Select nophenia.exe from your steam install when prompted by GDRE.
After that select the folder you want the nophenia project to be extracted to and press Extract.

![alt text](guideImages/extract.png)

## Downloding godot and importing the project
Download [Godot 4.7.](https://godotengine.org/download/archive/)

![alt text](guideImages/godot.png)

Extract the zip and launch godot.

Press "Import" and open up your extracted nophenia folder and choose ``project.godot``.

![alt text](guideImages/godotProject.png)

Then press "Import" when prompted. Godot should open the nophenia project.

## Making custom levels
Create a folder called stages-unpacked inside the ``res://`` path

![alt text](guideImages/folder.png)

Inside it create a folder that follows the naming scheme of ``author-packName`` (for example wojtasa-testLevel).
[Here is a sample scene file to get you started.]()
Move the scene file into your ``author-packName`` folder and open it.
Rename the two highlighted nodes to your stage's name.
You might want to take a look at the properties the stage_stageName node has in the insepctor on the right side after left clicking it.

![alt text](guideImages/templateRename.png)

That's it! Start making your own level using any tools godot provides. You can additionally use assets included in the game provided you don't copy them over to your folder and use them from the project directly. The level itself will be unpacked inside the game using the same directory structure you created. You are free to create any folders and scripts for your stage.

## Testing the level
The easiest way to test your level is to make it the main scene and pressing play on the top right corner of your screen or by pressing ``F5``.

![alt text](guideImages/mainScene.png)

### Making level "packs"
The level loader extracts the zip file as is into ``res://``, if it includes the proper folder structure. [The teleport menu mod](https://github.com/wojtas3422/nophenia-teleport-menu) (which is currently the only way of accessing custom levels) searches that folder for ``stage_*.tscn`` files, which means every stage should be visible if you follow the naming convention.

## Exporting your level
The recommended way of exporting your levels is by using the godot plugin.

Download the ``nophenia_level_exporter_plugin.zip`` file from the [releases page.](https://github.com/wojtas3422/nophenia-level-loader-plugin/releases)

Extract the zip file and move it into the ``addons`` folder in your godot project.