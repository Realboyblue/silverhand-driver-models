# Optional CET API v1

Get the table from `GetMod('SilverhandDriverModels')` after all CET mods have initialized. If absent or the version is different, leave your pack inactive. Register once per script load. The example references a base-game entity and shows the schema. It grants no rights to include the entity itself.

```lua
local m = GetMod('SilverhandDriverModels')
if m and m.version == 1 then
    local added = m.registerDriver({
        v=1, id='example_passenger_pack', label='Example Judy',
        record='Character.Judy', rig='woman_base', car=true, bike=false,
        offset={x=0,y=0,z=0}, appearances={}
    })
end
```

IDs must be unique lowercase identifiers. Use a compatible installed Character record and declare man_base, woman_base or man_big. Supply at least one supported vehicle type. Optional offsets are seat-local metres, at most 0.08 per axis. Up to 23 additional named appearance keys follow the implicit default. Registration validates data shape. It cannot prove seating or rig compatibility. Test each combination in the game. Avoid replacing another pack's actors.

Use the [appearance lookup guide](https://github.com/CDPR-Modding-Documentation/Cyberpunk-Modding-Docs/blob/main/for-mod-creators-theory/references-lists-and-overviews/people/finding-files-amm-npcs.md) to identify installed references. Appearance Menu Mod is optional. No dependency on AMM internals, files or UI state. Simultaneous live replacements of one actor are unsupported.

`m.list()` returns a copy of IDs. `m.configure({id='johnny',mode='Duo',camera=true,look='default'})` saves a parked choice. Modes are Duo, Solo and Classic. `m.getDriver()` returns the selected identity or v for Classic or either V. `m.status()` reports actual presentation, view, actor count, IK state and any problem.

Vanilla AutoDrive is observed directly. SilverhandAutopilot can call `m.onDriveEvent({v=1,controller='independent',vehicle=hash,trip=token,kind='start'})` with string trip token and `tostring(car:GetEntityID().hash)`. Send arrival or stop with the same vehicle and token. The controller must also confirm `isDriving(hash)`. Events grant no actuation rights.
