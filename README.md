# ojuny-patches

The default patch registry for Ojuny on NixOS. A patch is a Nix module in a git
repository, installed by `ojuny-patches` from the Ojuny CLI. Installing copies
one module into your flake; enabling it is a separate step in the settings
menu.

Status: untested on commit `edc5f6e` (2026-11-03). The catalogue is generated
and checked in CI. The install commands below have not been run against this
commit.

## Requirements

NixOS with flakes enabled, `git`, and `ojuny-patches` on `PATH`. Installation
writes into the flake directory, which needs write permission. Disk and memory
use are not measured. Fetching a patch repository needs network access.

## Install

```sh
ojuny-patches sync
ojuny-patches list available
ojuny-patches install zed
```

`sync` refreshes the local registry. `list available` prints an aligned
`ID`, `NAME`, `SOURCE` table; `list installed` prints `ID`, `NAME`, `STATUS`.
The `patch-` prefix is optional, and the argument may be an extended regular
expression, so `install zed`, `install patch-zed` and `install '^patch-ze'`
resolve the same patch. A pattern that matches several patches lists them and
stops. `install` copies
`modules/patches/patch-zed.nix` into the flake, stages it with `git add`, and
leaves the patch disabled. A Nix flake evaluates the git tree, so an unstaged
module is invisible and the rebuild reports an undefined option.

If you add or edit a module by hand, stage it the same way. The settings GUI
Sync button stages the flake worktree (and auto-sync does the same when it is
enabled), so a manual module addition does not need a terminal. Without the GUI,
run `git add modules/patches/<id>.nix` before rebuilding. Expected output is
`installed <id>` followed by `staged modules/patches/<id>.nix`.

## Usage

Enable the patch on its page in the settings menu, or set the option and
rebuild:

```nix
ojuny.patch.zed.enable = true;
```

Options differ per patch; the patch page lists them. To remove one, turn the
switch off, rebuild, then run:

```sh
ojuny-patches remove patch-zed
```

Rebuild once more. Removing the module while the switch is still on leaves an
option without a declaration and fails evaluation.

## Registry layout

```
CATALOGUE.md                 generated list of patches
patch-<name>/metadata.md     name, id, description, dependencies, version
modules/patches/<id>.nix     the module
templates/patch-template.nix default module shape
scripts/gen-catalogue.py     catalogue generator
```

The ID must match the directory: `patch-zed/` and
`modules/patches/patch-zed.nix`. The body after the header fields in
`metadata.md` is the full description page for the patch and is shown when the
catalogue entry is expanded. Add an optional `tags:` line with a comma-separated
list so the patch can be filtered by tag; for example:

```text
tags: editors, development
```

## Module shape

Patches follow the default shape in `templates/patch-template.nix`. `<namespace>`
is the camelCase form of `<name>`; for example `my-patch` uses `myPatch`.

- `flake.modules.nixos.patch-<name>` is the wrapper. It declares only
  `ojuny.patch.<namespace>.enable`, the enable `@option` annotation and disabled
  default, conditional backend imports, and the Home Manager
  `home-manager.sharedModules` link.
- `flake.modules.nixos.<name>-backend` and
  `flake.modules.homeManager.<name>-backend` hold the implementation. Each has
  an `options = { ... };` section for option declarations and a
  `config = { ... };` section for option assignments, `@option` annotations and
  gated install logic.
- Do not put non-enable option declarations, assignments or annotations in the
  wrapper. Put annotated assignments in the backend's plain `config = { ... };`
  set and do not merge that set with `//`; annotated assignments must not sit
  inside a `lib.mkIf` body, `lib.mkMerge`, a list literal, `map`, `forEach`, or
  `lib.optionalAttrs`.

## Publishing a patch

Add `patch-<name>/metadata.md` and `modules/patches/patch-<name>.nix`, then run
`python3 scripts/gen-catalogue.py` and commit the regenerated catalogue. The
metadata needs all five fields: name, id, description, dependencies, and
version. The optional `tags` field is a comma-separated list. The description
is required and must be longer than one word. The metadata body is the full
patch page.
`dependencies` is a comma-separated list of patch IDs. CI fails when a field is
missing, a description is empty or one word, or the catalogue is out of date.

## Limits and security

Patches are third-party content. A patch module is evaluated with the same
privileges as the rest of the configuration: it can set any NixOS option, add
packages, enable services, or replace the desktop. Read the module before
installing it. Reinstalling overwrites local edits to the installed module, and
removal is manual. The registry does not review what a patch does.

## Documentation

- [CATALOGUE.md](CATALOGUE.md): which patches exist, with version and description
- [templates/patch-template.nix](templates/patch-template.nix): the default module shape
- [patch-development/metadata.md](patch-development/metadata.md): a complete metadata file with install notes
- [scripts/gen-catalogue.py](scripts/gen-catalogue.py): how the catalogue is built
- [.github/workflows/docs.yml](.github/workflows/docs.yml): what CI checks

## Contributing

Open issues at [ojuny-project/ojuny-patches](https://github.com/ojuny-project/ojuny-patches).
A patch pull request includes the metadata file, the module, and a regenerated
`CATALOGUE.md`.

## License

GNU General Public License version 3, see [LICENSE](LICENSE). Installed
upstream packages and assets keep their own licenses.
