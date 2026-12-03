# hotdog: iOS 27.2 on the OnePlus 7T Pro

This branch ports the iOS 27.2.1 userland from
[`Jagaimozito/ios-vayu`](https://github.com/Jagaimozito/ios-vayu) to the OnePlus
7T Pro (`hotdog`, HD1911/HD1913). The base is the vayu `ios27` branch at
`d819160ca06f045057b7118b6abb4b94408c1240` (MIT). The vayu `README.md` and
`NOTES.md` describe the POCO X3 Pro base; this file describes hotdog.

**Status: board support in progress. Not booting on hotdog yet. Nothing has
been flashed or repartitioned.**

## First shim boot (2026-12-03)

- `BOARD=hotdog bash shim/build.sh` built the 3.5 MB shim; `mkguacboot.py`
  wrapped it with the phone's own `boot_a` DTB into a 12.5 MB boot image
  (sha256 `dd4c58b52202a6cb94c6a42ba367a93d99778552dcd9bbbae56dd6c7af0730cf`).
- `fastboot boot` on the unlocked HD1911 (`product: msmnile`, slot `a`)
  succeeded. The shim menu appeared on the 1440x3120 panel and volume/power
  navigation worked. This proves the hotdog board constants, display geometry
  and key path; touch was not exercised.
- Selecting Android did not boot it; the shim then reported the expected
  "no sweetxnu payload" because this diagnostic image carried no XNU payload.
  A force reboot returned to normal Android; nothing was flashed.
- Before the boot, the critical partitions and both GPT copies were saved to a
  local, uncommitted backup (`persist`, `modemst1/2`, `fsg`, `fsc`, bootloader
  partitions, `boot_a/b`, `dtbo_a/b`, `vbmeta*`, `recovery_a/b`).

Next: provide an iOS 27 kernel payload and root image; the shim's Android path
is a separate issue and is not needed for the iOS bring-up.

## Device facts (read from this phone, 2026-12-03)

| Item | Value |
|---|---|
| Model / codename | HD1911 / `hotdog` (HD1910, HD1913 and HD1917 are the other retail variants) |
| SoC | Snapdragon 855+ `SM8150-AC`, Qualcomm `msmnile` |
| Board | project `19801`, board-id `<8 0>`, msm-id `339 v2`, hw_version 14 |
| RAM / storage | 8 GB / 256 GB UFS 3.0 |
| Display | 6.67" 1440x3120 AMOLED; DRM reports `1440x3120x60` and `1440x3120x90`; `dsi_samsung_oneplus_dsc_cmd_display` (S6E3HC2 class, DSC command mode) |
| Touch | Samsung S6SY761 at I2C `0x48` on QUPv3 SE17; reset GPIO 54, IRQ 122, 1.8 V switch GPIO 119, `ldoa17` ~3.0 V. The stock kernel also carries a Synaptics S3706 driver; this unit binds `sec-s6sy761` |
| Boot splash | `cont_splash_region` at `0x9c000000`, 36 MiB, 1440x3120 a8r8g8b8, stride 5760 |
| UFS | `ufshc@1d84000`, 2 lanes, UFS 3.0 |
| Wi-Fi / Bluetooth | Qualcomm WCN3990 |
| Audio | Qualcomm WCD9340 + two NXP TFA9874 speaker amps |
| Haptics | Awinic AW8697 |
| Fuel gauge / charger | bq27541-compatible / Qualcomm SMB5 (PM8150 family) |
| NFC | NXP PN553 |
| Cameras | Sony IMX586 main, Samsung S5K3M5 tele, Sony IMX481 ultra-wide, Sony IMX471 pop-up front |
| Sensors | ST LSM6DSM IMU, MEMSIC MMC5603 magnetometer, AMS TCS3701 light/proximity, Semtech SX9324 SAR |
| Modem | integrated Snapdragon LTE (SM8150); hotdog is not the SDX55 5G McLaren |
| Bootloader | `ro.boot.verifiedbootstate=orange`; `fastboot boot` is supported by the stock ABL and used by Mu-Silicium and ios-sweet |

Live partition layout (LUN0, `/proc/partitions`, 1 KiB blocks):

| Partition | Device | Size |
|---|---|---|
| `super` (dynamic Android system) | `sda15` | 14 GiB |
| `userdata` | `sda22` | ~216 GiB |
| `boot_a` / `boot_b` | `sde11` / `sde38` | 96 MiB each |
| `dtbo_a` / `dtbo_b` | `sde17` / `sde44` | 24 MiB each |
| `persist` | `sda2` | 32 MiB |
| `modemst1/2`, `fsg`, `fsc` | `sdf2/3/4/5` | keep backed up |

The phone is an 8/256 unit; the `super` partition means a dual-boot setup has
to shrink `userdata` and add an `ios27` partition, as the hotdogg port does. Do
not write the GPT without a full backup and explicit approval.

## What is reused

- **vayu** (`Jagaimozito/ios-vayu`, MIT): the iOS 27.2.1 base, Adreno 640
  NativeAdrenoMetal/metal2vulkan/Turnip stack, audio, camera, Wi-Fi/Bluetooth and
  the triple-boot selector.
- **guacamole** (`coreycusick/ios-guacamole`, MIT): 1440x3120 framebuffer
  geometry, S6SY761 touch, PM8150 keys, UFS and the hotdog-adjacent board code.
- **hotdogg** (`coreycusick/ios-hotdogg`, MIT): memory-map, reserved-memory and
  partition notes for the 5G sibling; not the board base because hotdog has the
  integrated modem and no SDX55.
- **mainline hotdog Linux** (`Sr-0w/hotdog-linux-bringup`, GPL-2.0): hardware
  reference only — panel, touch, UFS, WCN3990, WCD9340/TFA9874, AW8697, PMIC and
  memory reservations.
- **HackiOS / UniXNU AdrenoMetal** (APSL-2.0 / MIT): GPU driver ancestry and the
  A640 register/firmware reference.

## Porting order

1. **Board profile.** `shim/board.h`, `shim/build.sh`, `shim/shim.c`,
   `tools/mkadt.py --hotdog`, `tools/guac-mkboot.sh BOARD=hotdog`. Board-id
   `<8 0>`, project 19801, 1440x3120 splash, S6SY761, WCN3990, AW8697 and the
   4085 mAh battery.
2. **Shim only.** `fastboot boot` the hotdog shim; prove the menu, display,
   touch and keys. This writes nothing.
3. **iOS root and first boot.** Build the iOS 27.2.1 root from an IPSW, create an
   `ios27` partition (shrink `userdata`) or use `userdata` first, then boot the
   menu. Ask before any write.
4. **Display/touch/storage.** Port the guacamole 1440x3120 geometry and S6SY761
   driver; verify UFS, keys, battery and haptics.
5. **GPU/Metal.** Port the vayu A640 stack, use hotdog's own `a640_zap`,
   `a640_gmu.bin` and `a630_sqe.fw`; verify the ADT GPU pool and measure fps.
6. **Wi-Fi/Bluetooth/audio.** Reuse vayu `wland`, `btbridge` and audio; extract
   the WCN3990 board file from the phone.
7. **Later.** Camera, sensors, modem/no-SIM, video-encode, sleep.

## Known graphics failures to check

- **White widgets/snapshots**: CMPhoto asks VideoToolbox for a hardware HEVC
  encoder and fails (`hvc1`, `-12900`). The known fix is OneiOS's
  `AppleVideoToolboxParavirtualizationDriver` backed by Android MediaCodec,
  including iOS 27's tile session (`ests`, `epti`, `etil`, `ecti`).
- **Black widgets/blurs/lock screen**: a Metal path refused a heap, function or
  format. Check the Metal log and keep widgets on the CPU path until Metal
  covers them.
- **GPU fault/hang**: use the vayu recovery path and log the fault instead of
  hanging.

## Partition and flashing safety

- Start tethered: `fastboot boot` only. No `fastboot flash`, no `fastboot -w`,
  no GPT write until the user approves the exact command.
- Never touch `xbl`, `abl`, `aop`, `modemst*`, `fsg`, `fsc`, `persist`,
  `uefisecapp`, `uefivarstore`, `ddr`, `cdt`, `devinfo` or `recovery`.
- Back up the GPT, `persist`, `modemst1/2`, `fsg`, `fsc`, `boot`, `dtbo` and
  `vbmeta` first; keep them local, never in git.
- `super` is Android's dynamic system partition. Shrinking `userdata` and adding
  `ios27` is a separate, explicitly approved step.

## Sources

- postmarketOS/Nura wiki, OnePlus 7T Pro (`oneplus-hotdog`):
  <https://wiki.postmarketos.org/wiki/OnePlus_7T_Pro_(oneplus-hotdog)>
- hotdog mainline Linux bring-up (hardware reference, GPL-2.0):
  <https://github.com/Sr-0w/hotdog-linux-bringup>
- Mu-Silicium platform list (`oneplus-hotdog` supported):
  <https://github.com/Project-Aloha/mu_aloha_platforms>
- Base: <https://github.com/Jagaimozito/ios-vayu>
- Board donor: <https://github.com/coreycusick/ios-guacamole>
- 5G sibling notes: <https://github.com/coreycusick/ios-hotdogg>
- GPU: <https://github.com/oosexgang/hakios-xnu-kernel>,
  <https://github.com/UniXNU/AdrenoMetal>
- VideoToolbox encoder fix:
  <https://github.com/akshaynexus/OneiOS/blob/main/kernel/patches/oneios-hosted/codec/README.md>

## Tracker

The target page is <https://hackios.appaiproxy.com/device/oneplus-7t-pro>.
Tracker writes are currently **off** by the maintainer's choice; this page is
not claimed. When enabled, see the `iosonand-tracker` skill and `AGENTS.md`.
