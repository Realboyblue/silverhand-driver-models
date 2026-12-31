# Who's Driving?

[Watch the driver handoff with game audio](https://youtu.be/1Jl6BoiD2Cc) · [Screenshots on Nexus](https://www.nexusmods.com/cyberpunk2077/mods/42823?tab=images) · [Tagged build and checksums](https://github.com/Realboyblue/silverhand-driver-models/releases/tag/v0.1.0-rc.1)

Optional controller · [Silverhand Autonomous Driver](https://www.nexusmods.com/cyberpunk2077/mods/42838) · [source and issues](https://github.com/Realboyblue/silverhand-autopilot). This Linux/Proton alpha requires its own host and local lane graph. Native AutoDrive remains supported.

[Download 0.1.0 on Nexus Mods](https://www.nexusmods.com/cyberpunk2077/mods/42823) · [Open issues](https://github.com/Realboyblue/silverhand-driver-models/issues) · [Contribute](CONTRIBUTING.md) · [Driver pack API](docs/Packs.md)

A PC visual companion for Cyberpunk 2077 AutoDrive. You stay in the actual driver's seat and retain normal control. During a supported trip, temporary actors and a camera offset create the passenger view. There are no custom driving keys, steering commands, gamepad, added voices or physics writes.

## Installation and use

1. Quit the game. Remove any combined Project Silverhand / RoadPilot package using that version's removal guide. Keep your configuration backup. Do not run two seat or camera replacement mods together.
2. Use a compatible PC game, Cyber Engine Tweaks, RED4ext and Codeware with their dependencies. The test target is 2.51. Extract the ZIP into the game root. Its sole installed file is `bin/x64/plugins/cyber_engine_tweaks/mods/SilverhandDriverModels/init.lua`.
3. Park and turn off AutoDrive. Open the CET overlay and find **Who's Driving?**. If another overlay covers the menu, click the Who's Driving? title bar and drag it to a clear area. Cycle drivers with **Previous** or **Next driver**. For packs with multiple looks, click **Appearance**. Choose **Driver & V**, **Solo** or **Classic** and set the passenger camera switch. Choices save in the mod folder's `driver.json`.
4. Close the overlay. Set a reachable waypoint and use the game's normal AutoDrive control. Use your usual camera key. Take over, arrive or exit to restore V.

**Driver & V** uses a free front passenger slot and V's current outfit. The passenger camera applies to compatible first-person views. **Solo** shows the driver alone. Bikes and a matching V use one rider. **Classic** leaves V and the camera alone. Body-specific V entries match the current player. A missing or incompatible outfit, model, seat or animation can fall back to the ordinary game view. Cutscenes, combat, calls and other seated occupants can prevent the swap. Model names in the menu are candidates. See PunchCard.md for actual checks.

Other Silverhand products are optional. Johnny Takes the Wheel handles dialogue separately. Other camera, body, appearance, clothing and spawn mods may conflict. Do not target the temporary actors with a second tool. See [pack API](docs/Packs.md).

## Remove and restore

End the ride and quit. Back up `driver.json` if desired and remove only `SilverhandDriverModels` under CET mods. To roll back, install the previous checked ZIP alone and restore matching preferences. For the old combined edition, remove the other modular packages first and use the original combined archive. Never delete shared frameworks.

## Build and verify

Use Python 3.11 and the Lua 5.4 shared library. Run from the checkout.

```sh
python3 -B test.py
python3 -B build.py
(cd dist && sha256sum -c *.zip.sha256)
```

For another revision use a separate checkout at the exact preview tag. Validate the ZIP alone on a private copy. Check mount count, view, seated posture, hand tracking and clothing in both camera modes on a car and bike. Test takeover, arrival, failed model lookup, a second activation, vehicle switch and removal. Repeat with optional siblings in both load orders. Keep unsupported appearances marked unverified.

Original vehicle visual and test sources by Realboyblue, Project Silverhand, roadpilot commit `716cd18fc69f4a715350cff2f18e32f79b0b8d71`, paths `driver15/immersion/visuals.lua` and `driver15/immersion/Test.lua`. No game assets included. Unofficial fan project.

## Community

We welcome forks, additional driver packs, appearance choices and improvements to seating and animation. See the [contribution guide](CONTRIBUTING.md) and [verified combinations](PunchCard.md).

You may modify, extend and redistribute the original code under the [MIT License](LICENSE). Keep the copyright and license notices. No extra personal credit is requested. Game assets, recordings and third-party tools remain subject to their owners’ terms.

## Choosing Silverhand mods

Install only the features you want. Keep one driving controller and one handling system active. Each standalone project lists its own framework requirements.

| Project | Purpose | Compatibility |
| --- | --- | --- |
| [Who's Driving?](https://www.nexusmods.com/cyberpunk2077/mods/42823) | Driver appearance and seating | Optional. Use one camera and seat replacement. |
| [Johnny Personality](https://www.nexusmods.com/cyberpunk2077/mods/42825) | Trip dialogue | Optional. Works with native AutoDrive. |
| [Performance Handling](https://www.nexusmods.com/cyberpunk2077/mods/42826) | Assists native handling | Choose this or Vehicle Dynamics. |
| [Vehicle Dynamics](https://www.nexusmods.com/cyberpunk2077/mods/43006) · [source](https://github.com/Realboyblue/silverhand-vehicle-dynamics) | Jolt hybrid beta for five player cars | For manual driving. Remove Performance Handling and other force writers first. |
| [Autonomous Driver](https://www.nexusmods.com/cyberpunk2077/mods/42838) | Experimental Linux/Proton route planning and control | Start with stock handling. Performance Handling is optional. Keep the public driver separate from Vehicle Dynamics. Only a private pair has been tested. |
| Night City Proving Grounds | Standalone driving and test course | In development for stock driving. No Silverhand controller required. |
| [Original Johnny Takes the Wheel](https://www.nexusmods.com/cyberpunk2077/mods/42418) | Legacy combined release | Keep it in a separate profile. |
| Night City Traffic Intelligence | Ambient traffic research | Deferred. No dependency. |

### Upgrading from the legacy release

Park, exit the game and stop the old host. Back up the current profile. Follow the removal guide for the exact legacy version before installing individual components. Keep the original archive for rollback. Avoid deleting shared framework folders.

When reporting a compatibility problem, include game and mod versions, vehicle, input device, enabled components and the steps that reproduce it. Keep saves and personal paths out of public reports.
