# Thga VR

A small Godot 4 OpenXR sandbox project aimed at Meta Quest.

## Current prototype
- OpenXR headset camera and hand controllers.
- Press the right controller trigger to spawn colourful physics props.
- Press the right controller grip to spawn a friendly practice bot.
- Simple 3D sandbox floor and lighting.

This is a non-violent building sandbox. It does not include real-world weapon functionality.

## Build status
The project source is in place. Android/Quest export still needs a correctly configured Godot Android export preset and OpenXR Android loader for the target Quest model. The GitHub workflow will be added after the export configuration is verified.

## Open locally
1. Install Godot 4.6.2 or newer.
2. Open this repository folder as a Godot project.
3. Configure Android export support and an OpenXR Android export preset for Meta Quest.
4. Test on a headset before sharing a build.

Official guide: https://docs.godotengine.org/en/stable/tutorials/xr/deploying_to_android.html
