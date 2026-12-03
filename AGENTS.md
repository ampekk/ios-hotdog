# Working on ios-hotdog

This repository is a fork of [`Jagaimozito/ios-vayu`](https://github.com/Jagaimozito/ios-vayu)
(branch `ios27`, base commit `d819160ca06f045057b7118b6abb4b94408c1240`). The
`hotdog` branch adapts the iOS 27.2.1 port to the OnePlus 7T Pro (`hotdog`,
HD1911/HD1913, SM8150-AC, Adreno 640). Read `README.md`, `docs/hotdog.md` and
`NOTES.md` before starting. The vayu status in `README.md`/`NOTES.md` is the
base phone, not a hotdog claim.

## Safety first

- **No inherited write authorization.** The previous vayu owner's permission to
  wipe or flash that phone does not apply here. Do not unlock, wipe, flash,
  repartition or write `userdata`, `super`, `boot` or any other partition until
  the user explicitly approves that exact action in this session.
- Bring-up starts with `fastboot boot` only; nothing is flashed. Ask before
  rebooting the phone or booting a new image.
- Never modify critical partitions (`xbl`, `xbl_config`, `abl`, `aop`,
  `modemst1`, `modemst2`, `fsg`, `fsc`, `persist`, `uefisecapp`,
  `uefivarstore`, `ddr`, `cdt`, `devinfo`, `recovery`). Read them only after a
  backup.
- Back up `persist`, `modemst1/2`, `fsg`, `fsc`, `boot`, `dtbo`, `vbmeta` and
  the GPT before any write. Keep `dumps/`, firmware, serial numbers, Wi-Fi keys,
  IPSWs and Apple artifacts out of git.

## Languages

- Write new code in **Rust** (boot tools and loaders, UEFI apps with the `uefi`
  crate, host and flashing tools, daemons and services, driver logic behind a
  thin C/C++ shim).
- Use **C or C++** only where Rust cannot go: XNU itself, IOKit's C++
  interfaces, patches to existing C/C++ code (such as `shim/`), and vendor ABIs.
- **No Python** in anything that ships or runs on the device; Python is fine for
  small dev scripts.
- Reuse existing crates/tools before writing new ones:
  - `oneios-image` (IPSW range fetch, im4p/LZFSE, APFS, hashes), `oneios-imagebuild`,
    `oneios-phone` (adb staging, sparse write), `oneios-tool` (sym/log/image/
    prelink/kernel/a64/phone), `op10tool` (sparse images, IPSW range download,
    UEFI unpack/patch, bootlog).
  - On-device: `xh-core`, `xnuhost-abi`, `xnuloader`, `onebridges`, `onecamera`,
    `oneencoder`, `oneios-display`, `xnuhost`, `oneios-gunyah`, `drm2kgsl-sys`.
- Import them as Cargo git dependencies pinned to a commit; keep their licences
  and attribution. `akshaynexus/OneiOS` and `akshaynexus/iOSPlus10` are MIT.
- GPL Linux drivers (including `Sr-0w/hotdog-linux-bringup`) are hardware
  references only unless the port's licence allows copying.

## iOSOnAnd tracker

- Target page (not claimed): <https://hackios.appaiproxy.com/device/oneplus-7t-pro>.
  Repo `ampekk/ios-hotdog`, phone slug `oneplus-7t-pro`.
- **Tracker writes are OFF** per the user's choice in
  `~/.config/iosonand/agent-prefs.json` (`updates: off`, `posts: off`). Do not
  run `login`, `repo-add`, `repo-lineage`, `status-set`, `feature-add`,
  `gpu-set`, `gpu-issue-add`, `update` or `media-upload`. Only list what could
  be updated.
- If the user enables it, follow `.claude/skills/iosonand-tracker/SKILL.md`
  (latest at <https://hackios.appaiproxy.com/SKILL.md>):
  `node ~/.local/share/iosonand/cli.mjs login`,
  `repo-add ampekk/ios-hotdog --device oneplus-7t-pro`,
  `repo-lineage ampekk/ios-hotdog --base Jagaimozito/ios-vayu --relation fork-of`,
  then `status-set` for each area with a public source.
- Always ask and show the exact file and caption before uploading any image or
  video, even when updates are automatic.
- Only claim what a build, log, capture or pushed doc shows; anything unproven
  stays `unknown`. Never include personal data, vendor files or API keys.

## Base and lineage

- Fork of `Jagaimozito/ios-vayu` (`ios27`, MIT).
- Uses `coreycusick/ios-guacamole` for the 1440x3120 panel and S6SY761 touch
  (`ios27`, MIT), `coreycusick/ios-hotdogg` for hotdogg's memory/partition notes
  (MIT), and `oosexgang/hakios-xnu-kernel` / `UniXNU/AdrenoMetal` for the Adreno
  640 GPU path (APSL-2.0 / MIT).
- `Sr-0w/hotdog-linux-bringup` is GPL-2.0 and is a reference only.
- Credit every imported file and keep the original licence notice.

## Handoff

- Update `docs/hotdog.md` after each milestone with the exact image, commit and
  log result; separate observed facts from guesses. Commit completed changes.
