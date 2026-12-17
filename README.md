# FPS Combat

![FPS Combat](https://raw.githubusercontent.com/blazium-games/template_3d_fps_combat/master/docs/media/header.png)

![FPS Combat screenshot](https://raw.githubusercontent.com/blazium-games/template_3d_fps_combat/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_3d_fps_combat/blob/master/docs/media/preview.mp4)

Look and shoot one target. Primary fires. Leap refills. A shot at zero rounds is empty.

Follow-on scene: `scenes/second_mark.tscn`.

## What you get

- A first-person walker in a walled prototype range (KayKit art), with mouse look, a wand in hand, and a target six meters ahead.
- Six rounds. A shot that lands near the center of the view and within 8 meters is a hit and shrinks the target. Four hits clear it and load `scenes/second_mark.tscn`.
- Two rejects with a red notice and an error tone: a shot at zero rounds is `Empty!`, and a reload (leap) while rounds remain is `Reload rejected`. Leap at zero rounds refills to six.
- Feedback for every shot: wand recoil, a muzzle flare, a bolt, hit sparks, a hit marker, light screen shake, and short sounds. The HUD shows mark pips, a round counter with pips, and a pause veil.
- Autowork tests for the rules and a scripted demo in `tools/capture/` that plays the real scene, checks each rule, and records the preview.

## How to play

- Mouse looks around. Up and down stop at 80 degrees.
- WASD or the gamepad d-pad strides.
- F, left click, or the west gamepad button fires.
- Space or the south gamepad button leaps. It jumps when you stand on the floor, and refills only at zero rounds.
- Escape or Start pauses and frees the mouse. Press it again to resume.

## Where to start editing

- `scripts/rules.gd`: rounds, hits, the reload reject, and when the second mark opens.
- `scripts/presenter.gd`: input, mouse look, stride, leap, aim test, the HUD, and the shot effects (recoil, flare, bolt, sparks, shake, sounds).
- `scenes/opener.tscn`: the arena, walls, props, target (`ShotMark`), camera, wand (`Caster`), sounds, and HUD (`Overlay`).
- `scenes/arena_sky.tres` and `scenes/hud_theme.tres`: the shared sky and lighting, and the HUD font theme.
- `assets/`: the CC0 models, sounds, and font. See [assets/CREDITS.md](assets/CREDITS.md).
- `scenes/second_mark.tscn`: the follow-on scene to grow.
- `tools/capture/demo_driver.gd`: the scripted demo. Run `blazium --path . res://tools/capture/capture.tscn` to watch it and see `check ok` lines. Set `DEMO_NO_CAPTIONS=1` to hide its captions.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/opener.tscn`.

## Controls

WASD or the gamepad d-pad moves. Space or the south gamepad button leaps. Escape or Start pauses. F, left click, or the west gamepad button is the primary action.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_combat, reset_combat, set_halt, exercise_combat`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` is the only upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). Export a build from the editor, then upload it with `chauffeur` (the `@blazium-games/cli` package). The publishing guide is at [docs.blazium.games](https://docs.blazium.games). Publishing there is optional: the Blazium engine and the Blazium Games store are independent.

## Credits

Models, sounds, and the HUD font are CC0 packs from itch.io: KayKit Prototype Bits and Fantasy Weapons Bits (Kay Lousberg), Ninja Adventure (Pixel-boy), Interface SFX Pack 1 (ObsydianX), and m5x7 (Daniel Linssen). Files and links are in [assets/CREDITS.md](assets/CREDITS.md).

## Community

- Official website: [https://blazium.app/](https://blazium.app/)
- IndieDB blog: [https://www.indiedb.com/engines/blazium-engine](https://www.indiedb.com/engines/blazium-engine)
- Official community: [Discord](https://blazium.app/chat)
- Docs: [docs.blazium.app](https://docs.blazium.app)

## Platform

- Docs: [docs.blazium.app](https://docs.blazium.app) and [docs.blazium.games](https://docs.blazium.games)
- Skills: `npm install @blazium-engine/skills`
- Editor MCP: http://127.0.0.1:6506/mcp for scenes, scripts, and Autowork tools
- Game MCP: http://127.0.0.1:6507/mcp for this starter only
- CLI: [blazium-cli](https://github.com/blazium-games/blazium-cli) installs the editor. It is not the Games uploader.
- Hub: [BlaziumHub](https://github.com/blazium-games/blazium-hub) opens projects in the editor
- Launcher: [BlaziumLauncher](https://github.com/blazium-games/games_launcher) plays store games. It does not open this starter.
- Support: [blazium-games/support](https://github.com/blazium-games/support/issues). Status: [status.blazium.games](https://status.blazium.games)

Run one starter at a time. Every starter uses ports 6506 and 6507.

## Support

- Bugs in this starter: open an issue on this repository.
- Engine bugs: [blazium-games/blazium](https://github.com/blazium-games/blazium/issues).
- Store, account, or payment issues: [blazium-games/support](https://github.com/blazium-games/support/issues) or [blazium.games/support](https://blazium.games/support). Email [support@blazium.games](mailto:support@blazium.games) for account and payment problems. Do not post passwords, login codes, API keys, or payment details.
- Security reports: use the private advisory on [blazium-games/support](https://github.com/blazium-games/support/security/advisories/new). Do not open a public issue.
- Status: [status.blazium.games](https://status.blazium.games).

## License

Licensed under the MIT License. See [LICENSE](LICENSE).
