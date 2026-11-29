# SayAll

[简体中文](README.md)

## About This Repository (Fork Notice)


<img width="234" height="931" alt="ok" src="https://github.com/user-attachments/assets/9705b7a4-d867-49e8-9f43-e8a45a6c3a5f" />




This repository is a **personal fork** of [HD838A/remote-mic-app (SayAll)](https://github.com/HD838A/remote-mic-app), focused on the **1st-generation Xiaomi Bluetooth voice remote (Dialog DA14580 platform, HID vendor 0x2717 / product 0x32B2)**.

Credit goes to the original author HD838A for the entire codebase, the build/packaging/test infrastructure, and the documentation. Main changes in this fork:

- Kept support for the 1st-gen remote (DA14580) only; removed 2nd-gen model detection (RC001 / RC003), the ATVV Bluetooth voice channel, and the related tests;
- The 1st-gen remote has no BLE voice channel, so voice input is captured through the Mac's built-in microphone;
- Key layout, product photo, and mapping-canvas anchors were re-measured against the 1st-gen remote (no Menu / TV keys);
- The app icon was replaced with a new icon owned by this fork; the original logo is proprietary and is not reused (see [LOGO-LICENSE.md](LOGO-LICENSE.md)).

Software code is released under `GPL-3.0-only`, the same as the upstream repository. See [COPYRIGHT.md](COPYRIGHT.md) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for third-party attribution.

## Original project resources

This fork does not reproduce the upstream project's marketing copy, tutorials, videos, or download pages. For the full documentation and resources, visit the original project:

- Original repository (with complete README, tutorials, and releases): [HD838A/remote-mic-app](https://github.com/HD838A/remote-mic-app)
- Website: [sayall.app](https://sayall.app/en/) ([setup tutorial](https://sayall.app/en/tutorial/))
