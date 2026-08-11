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

Inside it create a folder that follows the naming scheme of ``author-LevelName`` (for example wojtasa-testLevel).
Then inside of it create your scene, **make sure it's a 3d scene.** Prepend ``stage_`` to it's name (for example ``stage_testLevel``).

Open your scene and add your stage and entrance nodes.

![alt text](guideImages/rootNode.png)
![alt text](guideImages/stageNode.png)

Press right click on your newly created node and add a ``entrance`` node, this will serve as your spawn point.

That's it! Start making your own level using any tools godot provides. The level itself will be unpacked inside the game using the same directory structure you created. You are free to create any folders and scripts for your stage.

## Testing the level
The easiest way to test your level is to make it the main scene and pressing play on the top right corner of your screen or by pressing ``F5``.

![alt text](guideImages/mainScene.png)

### Making level "packs"
The level loader extracts the zip file as is into stages-unpcacked. The teleport menu searches that folder for ``stage_*.tscn`` files, which means every stage should be visible if you follow the naming convention.

## Exporting your level
TBD, make export tool and potentially manifests so additional data can be added.
