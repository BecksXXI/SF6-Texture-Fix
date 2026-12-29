# SF6 Texture Fix

A small REFramework Lua script that helps fix blurry textures in Street Fighter 6 on GPUs with limited VRAM.

On my GTX 970 4GB, the game was using Standard texture quality internally even though Highest was selected in the graphics menu.

This script changes RenderConfig.TextureQuality from 2 (Standard) to 4 (Highest), increasing the texture streaming budget from 223.31 MiB to 2048 MiB on my system.

It applies the change once during startup and stops checking afterwards.

## Download

[Download v30](https://github.com/BecksXXI/SF6-Texture-Fix/archive/refs/heads/main.zip)

## Installation

1. Set Texture Quality to Highest and close the game.
2. Install REFramework for SF6 and put just dinput8.dll in the same folder as StreetFighter6.exe. Skip this step if you already have REFramework installed.
3. Start the game and exit the game.
4. Extract the downloaded ZIP.
5. Copy SF6_StartupFix_v30.lua into reframework/autorun/.
6. Launch the game.

## Recommended settings for 4GB GPUs

- Texture Quality: Highest
- Mesh Quality: Low or Medium

VRAM usage can get pretty close to 4GB. Slowdowns or crashes are possible depending on your settings.

World Tour didn't work particularly well on my system due to its higher VRAM requirements.

## Uninstall

Remove the Lua file from the autorun folder and restart the game.

## Disclaimer

Use at your own risk. I cannot guarantee that using REFramework or this script online won't result in a ban.
