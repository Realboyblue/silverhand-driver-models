# Contributing

Forks, small fixes, new ideas and better implementations are welcome. Browse the [issue list](https://github.com/Realboyblue/silverhand-driver-models/issues) or open a focused pull request against `main`. An issue first is optional.

Describe the character, appearance, vehicle, camera and relevant rig mods. Check hand and foot placement, then make sure takeover restores V and the normal view. The [Driver pack API](docs/Packs.md) shows how to register an installed character without shipping its assets.

## Check a change

Use Python 3.11 or newer and the Lua 5.4 shared library on Linux. From the repository root run

```sh
python3 -B test.py
python3 -B build.py
(cd dist && sha256sum -c *.zip.sha256)
```

Tests use a simulated game. For an in-game check, follow the [installation guide](README.md) with a separate mod profile and a backed-up save. Try native AutoDrive alone before adding optional mods. Report the patch, steps, expected result and actual result. Clearly identify anything you could not try.

Send source and tests only. Omit generated packages, saves, recordings, game assets, credentials, local paths and private logs. Share original work you can contribute under [MIT](LICENSE) and retain required notices for any permitted third-party material. No additional personal attribution is required.

During maintenance we review issues and pull requests on technical merit, including solutions that replace our own. We reproduce reports where possible, check tests before merging and verify affected gameplay and the packaged build before release.
