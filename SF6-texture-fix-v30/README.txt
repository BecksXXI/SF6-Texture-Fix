Street Fighter 6 texture fix v30 (PC)



A heads up about online play

Capcom told me they consider mods and external tools a violation of the EULA.
I saw the better textures in online matches, but I don't know whether using
this can get you banned. 

How to install

1. Set Texture Quality to Highest in SF6, save your settings and close the game.
2. Download the SF6 build of REFramework and put just dinput8.dll in the same folder as StreetFighter6.exe. Skip this step if you already have REFramework installed.
3. Start the game and then exit the game.
4. Put SF6_StartupFix_v30.lua in reframework/autorun inside the game folder. 
5. Start the game. The script runs automatically.

What it does

At startup, v30 waits for the graphics settings to settle. It checks that
you selected Highest, the texture load bias is zero and the game's Highest
streaming budget is 2048 MiB. If the renderer is already at Highest or the
budget is already at least 2048 MiB, it leaves things alone.

It requests renderer quality 4 at most once per script load. After that,
REFramework still calls an empty function. The fix stops reading settings
and never reapplies or undoes the change. In my tests it lasted until I
quit SF6. If the game resets the setting, v30 won't correct it again.
Reloading scripts starts a new run.

If nothing changes, search the REFramework log for [SF6 Startup Fix v30].
The request message confirms the call returned. The script doesn't check
whether the game kept the setting.

What I'd try on a 4 GB card

At 1080p I'd start with Texture Quality on Highest and Mesh Quality on Low.
Try Medium if you have room. Even then I got close to the 4 GB limit. I
saw texture streaming usage go from around 225 MiB to 600-700 MiB across
my tests. The streaming budget went from about 223 MiB to 2048 MiB. Total
VRAM use includes plenty of other things, so keep an eye on that too.


Removing the fix

Quit SF6, remove SF6_StartupFix_v30.lua from reframework/autorun and
relaunch. The script doesn't edit config.ini or your saves. REFramework
itself stays installed unless you remove it separately.
