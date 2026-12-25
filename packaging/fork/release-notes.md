> [!IMPORTANT]
> **Unofficial packages, built for our own use.** They do not replace the original project and are not supported by Tranquil IT. For the official version go to [tranquilit/OpenRSAT](https://github.com/tranquilit/OpenRSAT).
>
> **Pacchetti non ufficiali, creati per nostro uso.** Non sostituiscono il progetto originale e non sono supportati da Tranquil IT. Per la versione ufficiale vedi [tranquilit/OpenRSAT](https://github.com/tranquilit/OpenRSAT).

OpenRSAT with these changes, not yet part of the original project:

- Italian translation ([#157](https://github.com/tranquilit/OpenRSAT/pull/157))
- Group Policy management, by its author in [#124](https://github.com/tranquilit/OpenRSAT/pull/124)
- Editing of existing DNS records, by its author in [#155](https://github.com/tranquilit/OpenRSAT/pull/155)

| System | File |
|---|---|
| Windows x64 | `-setup.exe` (installer) or `.zip` (portable) |
| Debian, Ubuntu | `_amd64.deb`, `_arm64.deb` |
| Fedora, RHEL and derivatives | `.x86_64.rpm`, `.aarch64.rpm` |
| macOS 11 or later | `-macos-universal.dmg` (Intel and Apple Silicon) |

- The application is named `OpenRSAT-fdefilippo` and can be installed together with the official one. The two share profiles and options.
- The macOS file is added after the others, when its build is complete. Only the Intel part is started during the build: the Apple Silicon part is not tested.
- The packages are not signed: Windows and macOS show a warning at the first start.
- Provided as is, without warranty. License: GPL-3.0, as the original project.
