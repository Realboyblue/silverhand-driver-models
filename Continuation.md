# Continuation · 2026-12-29

[Silverhand Autonomous Driver](https://www.nexusmods.com/cyberpunk2077/mods/42838) is a separate experimental alpha. Keep native AutoDrive independent and route controller reports to its [source and issues](https://github.com/Realboyblue/silverhand-autopilot).

Begin with README.md and PunchCard.md. The initial 0.1.0 development archive with SHA-256 prefix 8b1470c3 was used in the first private PC trial. A marker was reached on a later ride after an initial short interruption in traffic. The selected visual driver restored to Classic after the native flag cleared. Changing from matching V worked while parked. A mesh-based rejection on named NPCs prompted the next build. The originals and private trial records remain local.

Use a clean 2.51 game copy with vanilla AutoDrive bindings, a single private test save and the exact packaged file. Do not use a copy whose native input contexts are disabled. Check the car's mounted weapons are stowed and use the game's hold binding. Open the CET overlay while parked for driver selection. Confirm both cameras, arrival and manual cancellation, then quit and remove the package. Retain all old packages separately.

## Preview a1cde438

Clothed quest models use h0 and t1 or t2 meshes where Johnny and V use basehead and t0. The revised package retained the original V outfit and physical pose tests. Private PC trial confirmed Judy, Panam, Jackie, Viktor and Johnny, in that order. Each presented with IK, two temporary actors and one actual occupant. The next selection succeeded after manual disengagement at rest. Johnny switched from passenger to external and back. V was restored on native marker clearance. Classic stayed unchanged. No independent controller was present. This verifies presentation on the tested Hoon only. The separate exit attempt did not complete dismount and is unscored.


## Motorcycle check

Same a1cde438 runtime on a private 2.51 motorcycle with dialogue 0.1.0 and handling 0.1.1 set back to Stock. Johnny, Judy and matching feminine V were each visible in the external camera. Johnny also showed his arms on both grips in first person. One temporary actor during each presentation. Both camera switching and manual takeover worked. The normal player exit key then dismounted V with zero actors remaining. Use the actual mapped exit action for tests. The result does not cover every saddle or rig.

## Standalone motorcycle

PC 2.51, 0.1.0, private riders01. No other Silverhand modules or external driving service. Native AutoDrive worked with Johnny Solo and then Judy chosen through CET. The normal first-person angle showed the grips. Extreme pitch can bring the upper arm into view. Takeover and dismount left zero actors. Dragging the window title bar cleared the overlap with Appearance Menu Mod. Original installation checksums matched after removal. The matching masculine V profile remains unverified.

## 0.1.0 release candidate 1

Freeze the tested standalone roster. The installed Lua bytes remain identical to the standalone car and bike checks. Removal and optional module order checks passed. Keep further models outside the verified set until played.

## Released on Nexus

[Beta 0.1.0](https://www.nexusmods.com/cyberpunk2077/mods/42823), file 197836, tag `v0.1.0-rc.1`, source `5648230fec`. Verified the public ZIP against the build. See [release checksums](Releases.md).

## Community maintenance

**COMM-01 complete · 2026-12-29.** The final pre-publication audit through [`3ac169c`](https://github.com/Realboyblue/silverhand-driver-models/commit/3ac169c87437c2a95e5605dc1c1cebaa4415914d) covered all branches and tags, including 7 commits, 2 annotated tags and 37 text file versions. Git integrity checks passed. We scanned paths, metadata and contents for credentials, personal data, saves, private telemetry and restricted assets. We found no exposure requiring removal. The original code is available under [MIT](LICENSE). Preserve applicable notices.

Unauthenticated [repository metadata](https://api.github.com/repos/Realboyblue/silverhand-driver-models) returned HTTP 200, public visibility, MIT, forks allowed, issues and pull requests enabled, and pull request creation set to `all`. Anonymous reads of the license, `main`, issues and pull requests also returned HTTP 200. Public `main` matched the audited commit. Issues 1–3 were open and there were no open pull requests at verification.

Review [issues](https://github.com/Realboyblue/silverhand-driver-models/issues) and [pull requests](https://github.com/Realboyblue/silverhand-driver-models/pulls) during maintenance. Use [the contribution guide](CONTRIBUTING.md) and link results in [PunchCard.md](PunchCard.md#community-work). Retest behavior before accepting a gameplay change and verify a tagged package before publishing. Preserve `v0.1.0-rc.1` for release comparisons.

## COMM-04 · 2026-12-29

Reloaded the [Nexus listing](https://www.nexusmods.com/cyberpunk2077/mods/42823) after saving. Verified both destination URLs for the repository and issue tracker. The expanded permissions matched the complete MIT notice after normalizing whitespace. Game and third-party rights remain separate. The [legacy listing](https://www.nexusmods.com/cyberpunk2077/mods/42418) links all three modular releases and all four repositories. The downloads are unchanged.
