# Boneloader

A mod.io browser and downloader for BONELAB. Search, rate and subscribe
to mods, then install them straight into your game folder in one click.

[![Pipeline](https://gitlab.com/HttpAnimations/boneloader/badges/main/pipeline.svg)](https://gitlab.com/HttpAnimations/boneloader/-/pipelines)
[![Release](https://gitlab.com/HttpAnimations/boneloader/-/badges/release.svg)](https://gitlab.com/HttpAnimations/boneloader/-/releases)
[![License: AGPL-3.0](https://img.shields.io/badge/license-AGPL--3.0-blue.svg)](https://www.gnu.org/licenses/agpl-3.0.html)
[![Website](https://img.shields.io/badge/site-httpanimations.gitlab.io%2Fboneloader-blue)](https://httpanimations.gitlab.io/boneloader/)

## What it does

- Browse every BONELAB mod on mod.io with search, sorting and tag filters.
- Sign in with your mod.io account to rate mods, post comments and see
  your subscriptions.
- Download mods straight into the BONELAB `Mods` folder with one click,
  no manual unzipping.
- Sync your subscriptions: one button downloads everything you are
  subscribed to that is not installed yet.
- Keeps a local library of installed mods so you can see versions and
  uninstall cleanly.
- Checks itself for updates from the releases page.

## Get it

The [landing page](https://httpanimations.gitlab.io/boneloader/) has
screenshots and downloads, or grab the files directly from the
[releases page](https://gitlab.com/HttpAnimations/boneloader/-/releases):

- **Linux**: AppImage, Flatpak repo, `.deb`, `.rpm`, `.zip`
- **Windows**: installer or `.zip`

### Flatpak (Linux)

```
flatpak install https://httpanimations.gitlab.io/boneloader/boneloader.flatpakref
```

## Screenshots

![Desktop app](test/goldens/app_shell.png)
![Browse mods](test/goldens/browse.png)
![Mod details](test/goldens/mod_detail.png)

## Building

```
flutter pub get
flutter build linux --release   # or: flutter build windows --release
flutter test --coverage
```

The setup wizard asks for your BONELAB install on first run. On Linux it
looks in the usual Steam and Flatpak Steam library paths; on Windows it
checks the standard Steam libraries.

## Development

See [AGENTS.md](AGENTS.md). Tests keep 100% line coverage and goldens
live in `test/goldens/`. The landing page is a separate Flutter web app
in `landing/`.

## License

AGPL-3.0. See [LICENSE](LICENSE).
