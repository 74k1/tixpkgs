<img align="left" src="/.github/assets/tixpkgs_colored.png" width="400px"/>

<div align="right">
    <h3><samp><a href="https://github.com/74k1/tix">tix</a>pkgs</samp> ❄️</h3>
    packages and modules for myself.
</div>

<br>
<br>
<br>

# About

This repository is _my personal_ nixpkgs. It follows quite a lot of the conventional nixpkgs "standards". It's just Nix Packages and NixOS / Home-Manager Modules that aren't upstream because it's just stuff I wanted to quickly try out / use.

Feel free to fork / use this Repository as a template for _your own_ nixpkgs! Do contact me, because I'd like to find & hear from you if you do!

Kept up-to-date by [my bot](https://github.com/74k1/bumpkin) (and occasionally me).

If something's broken or missing, PRs / Issues welcome. See [contributing](./CONTRIBUTING.md).


# Usage

To use this flake in your own setup, include it in your flake inputs and let it follow your `nixpkgs`.

In your `flake.nix`:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tixpkgs = {
      url = "github:74k1/tixpkgs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ...
  };
  outputs = {
    ...
  };
}
```

## Cachix

As long as I'm under 5gb.. I use Cachix. Feel free to use it:

`cachix use tixpkgs`

or add 

```nix
nix.settings = {
  substituters = ["https://tixpkgs.cachix.org"];
  trusted-public-keys = ["tixpkgs.cachix.org-1:Q52x6PMD7ZuTC7oRihwp5lP9YaEaYtrfxYkwzEpjSRI="];
}
```

# Modules

This flake exports NixOS modules in two ways:

- via `nixosModules'`, which is nested (like `legacyPackages` package sets)

<details>
  <summary>example</summary>

```nix
{
  nixosModules' = {
    services = {
      a = <NixOS module>;
      b = <NixOS module>;
    };
    programs = {
      c = <NixOS module>;
    };
  };
}
```
</details>

- via the classic `nixosModules`, flat

<details>
  <summary>example</summary>

```nix
{
  nixosModules = {
    "services/a" = <NixOS module>;
    "services/b" = <NixOS module>;
    "programs/c" = <NixOS module>;
  };
}
```
</details>

## NixOS Modules

<!-- BEGIN NIXOS MODULES -->
| Module | Docs |
|---|---|
| `services.brscan-skey` | [README](modules/nixos/services/brscan-skey/README.md) |
| `services.degoog` | [README](modules/nixos/services/degoog/README.md) |
| `services.enclosed` | [README](modules/nixos/services/enclosed/README.md) |
| `services.figcraft-server` | [README](modules/nixos/services/figcraft-server/README.md) |
| `services.fourget` | [README](modules/nixos/services/fourget/README.md) |
| `services.gpt-load` | [README](modules/nixos/services/gpt-load/README.md) |
| `services.grimmory` | [README](modules/nixos/services/grimmory/README.md) |
| `services.holyarrs` | [README](modules/nixos/services/holyarrs/README.md) |
| `services.hydroxide` | [README](modules/nixos/services/hydroxide/README.md) |
| `services.keeper-sh` | [README](modules/nixos/services/keeper-sh/README.md) |
| `services.mc-gate` | [README](modules/nixos/services/mc-gate/README.md) |
| `services.multi-scrobbler` | [README](modules/nixos/services/multi-scrobbler/README.md) |
| `services.rsshub` | [README](modules/nixos/services/rsshub/README.md) |
| `services.rybbit` | [README](modules/nixos/services/rybbit/README.md) |
| `services.shitter` | [README](modules/nixos/services/shitter/README.md) |
| `services.thunderbolt` | [README](modules/nixos/services/thunderbolt/README.md) |
| `services.trek` | [README](modules/nixos/services/trek/README.md) |
| `services.yopass` | [README](modules/nixos/services/yopass/README.md) |
<!-- END NIXOS MODULES -->

# Packages

Packages can be used using `inputs.tixpkgs.packages.${pkgs.stdenv.hostPlatform.system}.<packageName>`. (if it's buildable for your system.)

<!-- BEGIN PACKAGES -->
| Package | Version |
|---|---|
| `anicraft` | `0.4.0` |
| `anicraft-bin` | `0.4.0` |
| `arcbrush` | `1.7.10` |
| `blink-qt` | `7.5.0` |
| `brimcap` | `1.18.0` |
| `brscan-skey` | `0.3.6-0` |
| `cadcraft` | `0.22.1` |
| `cadcraft-bin` | `0.22.1` |
| `cli-microsoft365` | `12.1.0` |
| `commet` | `0.5.2` |
| `craft-anything` | `0.8.0` |
| `craft-anything-bin` | `0.8.0` |
| `deckcraft` | `0.21.0` |
| `deckcraft-bin` | `0.21.0` |
| `degoog` | `1.3.0` |
| `degoog-mcp` | `0.5.0` |
| `designcraft` | `0.23.0` |
| `designcraft-bin` | `0.23.0` |
| `effectcraft` | `0.27.0` |
| `effectcraft-bin` | `0.27.0` |
| `enclosed` | `1.16.1` |
| `enclosed-cli` | `1.16.1` |
| `ferroxide` | `0.5.0` |
| `figcraft` | `0.21.0` |
| `figcraft-bin` | `0.21.0` |
| `figcraft-server` | `0.21.0` |
| `filmcraft` | `0.21.1` |
| `filmcraft-bin` | `0.21.1` |
| `fogpanther` | `0.9.1` |
| `fourget` | `unstable-2026-12-31` |
| `g3m` | `3.4.8` |
| `godap` | `2.12.2` |
| `gpd-pocket-4-pipewire` | `0-unstable-2025-04-08` |
| `gpt-load` | `2.0.0-rc.71` |
| `gridcraft` | `0.20.0` |
| `gridcraft-bin` | `0.20.0` |
| `grimmory` | `3.5.0` |
| `holyarrs` | `1.4.26` |
| `hylki` | `2.3.2` |
| `ida-ios-helper` | `1.0.23` |
| `idahelper` | `1.0.18` |
| `keeper-sh` | `2.34.18` |
| `lidarr` | `4.0.0.5292` |
| `lightcraft` | `0.24.0` |
| `lightcraft-bin` | `0.24.0` |
| `logria` | `0.6.0` |
| `m5burner` | `3-beta` |
| `m5stack-imager` | `3.0.0` |
| `materialcraft` | `0.5.1` |
| `materialcraft-bin` | `0.5.0` |
| `mermaid-ascii` | `1.6.2` |
| `moonlight-qt-fork` | `6.6.3` |
| `mpdq` | `2.4.8` |
| `mtkclient` | `2.1.4` |
| `multi-scrobbler` | `0.21.7` |
| `outerbase-studio-desktop` | `0.1.29` |
| `parallels-ras-client` | `22.0.28280` |
| `pcre` | `8.45` |
| `pdfcraft` | `0.23.2` |
| `pdfcraft-bin` | `0.23.2` |
| `pele-svg` | `1.13.0` |
| `photocraft` | `0.25.0` |
| `photocraft-bin` | `0.25.0` |
| `pipemixer` | `0.5.1` |
| `qcom-va-driver` | `1.2.0` |
| `ratex` | `0.1.16` |
| `redlib` | `2026.1210.1-unstable-2026-12-10` |
| `revng-studio` | `0-unstable-2026-12-03` |
| `rybbit` | `2.9.3` |
| `septabee` | `B_T39` |
| `server-mono` | `0.1.0` |
| `shitter` | `0-unstable-2026-11-13` |
| `soundcraft` | `0.21.0` |
| `soundcraft-bin` | `0.21.0` |
| `texturecraft` | `0.7.4` |
| `texturecraft-bin` | `0.7.4` |
| `thunderbolt` | `0.1.182` |
| `thunderbolt-cli` | `0.1.182` |
| `trek` | `5.3.1` |
| `umoupen` | `0.9.67` |
| `vectorcraft` | `0.27.0` |
| `vectorcraft-bin` | `0.27.0` |
| `whowatch` | `1.8.6` |
| `witty` | `0.0.15` |
| `wordcraft` | `0.22.0` |
| `wordcraft-bin` | `0.22.0` |
| `yopass` | `17.0.0` |
| `zui` | `1.18.0` |
<!-- END PACKAGES -->

---

> Some packages & modules might not be what you expect, and some might be extremely outdated.
> If something is unmaintained, it simply means I don't use it anymore.
> A PR is very welcome! :)
>
> Also see [Issues](https://github.com/74k1/tixpkgs/issues) and [Pull Requests](https://github.com/74k1/tixpkgs/pulls).
