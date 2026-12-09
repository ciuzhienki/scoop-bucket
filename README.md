<!-- region TEMPLATE MANAGED -->
<!-- endregion -->

# Scoop Bucket

<!-- Optional. A banner and badges. -->

<!-- The project description. -->

A Scoop bucket of the Windows apps of ciuzhienki, and of what they depend on.

<!-- Optional when this is a supporting repository. The 2 to 5 ideas that the project rests on, each a plain sentence on what it does and by which means. -->

<!-- Optional. Major platform constraints. -->

## Table of Contents

<!-- Update based on the headings, and add anchors for easy reference. -->

- [Scoop Bucket](#scoop-bucket)
  - [Table of Contents](#table-of-contents)
  - [Background](#background)
  - [Install](#install)
  - [Usage](#usage)
    - [Add an App](#add-an-app)
  - [Maintenance](#maintenance)
  - [Contributing](#contributing)

## Background

<!-- Optional when this is a supporting repository. Why the project exists, and when to choose the closest alternatives instead. -->

<!-- How this project works. The mental model that users need, with a small example or diagram, and the terms that Install and Usage rely on. Internal architecture belongs in `CONTRIBUTING.md`. -->

Each app is a manifest in [`bucket/`](bucket/). The daily [Update](.github/workflows/update.yml) workflow moves each manifest to the latest version of its app.

<!-- Optional. Cite test results or other evidence under `docs/` to demonstrate the project's advantages. -->

## Install

<!-- Optional. What readers install by hand first. -->

<!-- The commands that lead to one visible result, with what confirms that they worked. Outline any security considerations, if applicable. -->

With [Scoop](https://scoop.sh) installed, add the bucket, then install an app from [`bucket/`](bucket/) by its name:

```powershell
scoop bucket add ciuzhienki https://github.com/ciuzhienki/scoop-bucket
scoop install ciuzhienki/<app>
```

`scoop install` lists what the app suggests and prints its notes. `scoop update *` updates the apps.

## Usage

<!-- The few common use cases in the order that readers meet them, each in a subsection if there are several. Link to `docs/` or the help output for the rest, without repeating examples or listing every option. Outline any security considerations, if applicable. -->

### Add an App

Write `bucket/<app>.json` in the [manifest format](https://github.com/ScoopInstaller/Scoop/wiki/App-Manifests) of Scoop, with a `checkver` and an `autoupdate`, and check it with `mise run lint:manifests`.

## Maintenance

<!-- Maintenance status. By default, write: "This is a personal project maintained during spare time." -->

This is a personal project maintained during spare time.

## Contributing

Follow the style guides in [`docs/style/`](docs/style/).

<!-- The channels for contributions and communication. By default, write: "Open an issue before adding a feature; pull requests are welcome for other changes." -->

Open an issue before adding a feature; pull requests are welcome for other changes.

<!-- Optional. Some exceptions. -->
