if you have the build downloaded in Download folder, do the following:

* open a terminal
* write: `xattr -cr UPBGE-0.30-macOS-arm64.dmg`

  NOTE: In the command you will have to replace UPBGE-0.30-macOS-arm64.dmg with the exact name of the build that you downloaded.
* Then open the app normally

The explanation for this is that, basically, when you download an app that it is not signed then macOS system adds a tag, in the app, pointing that is in quarantine. Then with the command we remove that tag. You can see it in the following image:

![](https://user-images.githubusercontent.com/1015605/155863519-c3a4460d-47dd-42c1-958a-f468d77b4254.png)

NOTE: In the command you will have to replace UPBGE-0.30-macOS-arm64.dmg with the exact name of the build that you downloaded.