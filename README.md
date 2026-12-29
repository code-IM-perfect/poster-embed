# poster-embed

Find movie posters and embed them as cover art in your MKV and MP4 files, so
file managers, media servers and players show a proper poster instead of a
random frame.

```
$ poster-embed ~/Movies
:: found 3 video file(s) in /home/me/Movies
:: phase 1/3 — finding posters  (providers: tmdb imdb itunes)
:: searching: Inception (2010)   ← Inception.2010.1080p.BluRay.x264.mkv
::   TMDB: 3 match(es)
     1) Inception   (2010-07-15)
     2) Inception: The Cobol Job   (2010-12-07)
     3) The Making of Inception   (2010-12-07)
  which poster for 'Inception' [1]:
 ✓ Inception.2010.1080p.BluRay.x264.mkv ← Inception (2010).jpg
...
:: phase 2/3 — review
:: phase 3/3 — embedding covers
 ✓ Inception.2010.1080p.BluRay.x264.mkv ← Inception (2010).jpg
:: done: 3 embedded · 0 skipped · 0 failed · 0 without poster
```

## Features

- **Understands release names.** `0.5.mm.2014.720p.AMZN.WEB-DL.DD+5.1.H.264-Fxe.mkv`
  becomes *0.5 mm (2014)*, `Blade.Runner.2049.2017.2160p.mkv` becomes
  *Blade Runner 2049 (2017)*. Every guess lands in an editable
  `titles.tsv`, so wrong ones are easy to fix, and fixes are remembered.
- **Three poster sources:** TMDB (best matches, free API key), IMDb and the
  iTunes Store (no key). You choose when there are several candidates, and can
  paste a URL or a local image when there are none.
- **You stay in control.** poster-embed pauses after downloading so you can
  delete wrong posters or drop in your own before anything is embedded.
- **Lossless.** MKVs are edited in place with `mkvpropedit`; MP4/M4V files are
  remuxed with stream copy, keeping the original modification time,
  permissions, owner and hard links.
- **Safe to re-run.** Covers it embedded are tagged, and tagged files are set
  aside before anything else happens: they never show up in `titles.tsv` or
  in the review. Files with cover art from elsewhere are only touched after
  you confirm (`Y/n/yall`).
- **Clean-up mode.** `--reset-all` strips every embedded image from the MKVs
  in a directory, confirming each file (`N/y/yall`).

## Installation

### Arch Linux (AUR)

```sh
yay -S poster-embed        # or: paru -S poster-embed
```

Or build the PKGBUILD from this repository:

```sh
git clone https://github.com/code-IM-perfect/poster-embed
cd poster-embed/packaging/arch
makepkg -si
```

### Nix

Run it without installing:

```sh
nix run github:code-IM-perfect/poster-embed -- --help
```

Install into your profile:

```sh
nix profile install github:code-IM-perfect/poster-embed
```

Or add it to a NixOS / home-manager configuration through the flake:

```nix
{
  inputs.poster-embed.url = "github:code-IM-perfect/poster-embed";

  outputs = { nixpkgs, poster-embed, ... }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      modules = [
        ({ pkgs, ... }: {
          environment.systemPackages = [
            poster-embed.packages.${pkgs.stdenv.hostPlatform.system}.default
          ];
        })
      ];
    };
  };
}
```

The Nix package brings all of its dependencies, including mkvtoolnix and
ffmpeg.

### Any Linux distribution (Makefile)

Install the dependencies first (see below), then:

```sh
git clone https://github.com/code-IM-perfect/poster-embed
cd poster-embed
sudo make install                  # into /usr/local
# or, without root:
make install PREFIX=~/.local       # make sure ~/.local/bin is in your PATH
```

This installs the program, its man page and completions for bash, zsh and
fish. `make uninstall` (with the same `PREFIX`) removes them again.

### Just run it

poster-embed is a single bash script: download
[`poster-embed`](poster-embed), make it executable and run it.

### Dependencies

| Needed for        | Packages                                                  |
| ----------------- | --------------------------------------------------------- |
| always            | `bash` ≥ 4.4, `curl`, `jq`, coreutils, findutils, grep, sed, awk |
| MKV files         | `mkvtoolnix` (`mkvpropedit`, `mkvmerge`)                  |
| MP4 / M4V files   | `ffmpeg` (`ffmpeg`, `ffprobe`)                            |

poster-embed currently targets Linux (it relies on GNU coreutils).

## TMDB API key

TMDB gives the most accurate results. A key is free:
create an account at [themoviedb.org](https://www.themoviedb.org/), then copy
the *API Read Access Token* (or the *API Key*) from
[Settings → API](https://www.themoviedb.org/settings/api).

The first time you run poster-embed without a key it asks for one, checks it
with TMDB and saves it to `~/.config/poster-embed/api_key` (readable only by
you). Press Enter instead to skip TMDB and use IMDb and iTunes only.

You can also supply the key yourself; it is looked up in this order:

1. `-k KEY` / `--tmdb-key KEY`
2. the `TMDB_API_KEY` environment variable
3. `$XDG_CONFIG_HOME/poster-embed/api_key` (default `~/.config/poster-embed/api_key`)

## Usage

```
poster-embed [options] [directory]
```

| Option | Description |
| --- | --- |
| `-e, --exts LIST` | video extensions to process (default `mkv,mp4,m4v`) |
| `-p, --poster-dir DIR` | where posters are kept (default `<directory>/posters`) |
| `-r, --recursive` | scan subdirectories too |
| `-k, --tmdb-key KEY` | TMDB API key or read access token |
| `--provider LIST` | poster sources in order: `tmdb,imdb,itunes`; `auto` (default) or `none` |
| `-m, --min-size MB` | ignore smaller files (default 10, `0` = off) |
| `-f, --force` | replace embedded covers without asking |
| `-y, --yes` | non-interactive: never prompt (see below) |
| `--no-ffmpeg` | skip MP4/M4V files instead of remuxing them |
| `--clean` | delete poster files after embedding them |
| `--print-names` | only show the parsed titles and years |
| `--reset-all` | remove all embedded images from every MKV, then exit |
| `-V, --version` | print the version |
| `-h, --help` | show help |

See `man poster-embed` for the full reference.

### Examples

```sh
poster-embed                                  # the current directory
poster-embed -r ~/Movies                      # a whole library
poster-embed --print-names ~/Movies           # check how names are parsed
poster-embed --provider imdb,itunes -y .      # unattended, no TMDB
poster-embed --reset-all ~/Movies             # remove embedded images
```

### How a run works

Files that already have a poster-embed cover are left out first (`--force`
keeps them in). Then:

1. **Names.** Titles and years are guessed from the file names and written to
   `posters/titles.tsv`. poster-embed pauses so you can correct them; just
   edit the title or year column. If `titles.tsv` already exists, only new
   files are guessed and appended to it; your existing rows and edits are
   never rewritten. The pause lists every file still to be done, with the
   newly added ones marked `new`. Delete a line to have it guessed again.
2. **Posters.** Each title is searched (TMDB → IMDb → iTunes). Posters are
   saved as `posters/<Title> (<Year>).jpg`.
3. **Review and embed.** poster-embed pauses again: delete wrong posters, or
   put your own image in place under the same name. Then everything that is
   left gets embedded.

Posters already in the poster directory are reused, so re-running is cheap.

### Covers that are already there

| The file has… | poster-embed… |
| --- | --- |
| no embedded images | embeds the poster |
| a cover poster-embed embedded | leaves the file out of the whole run (`--force` replaces it) |
| other cover art | asks `Y/n/yall`; *yes* removes **all** embedded images, then embeds the poster |

### Unattended use (`-y`, cron)

With `-y` poster-embed never asks: titles it can't find are skipped, a search
result is only accepted when its title matches, MP4 files are remuxed and
foreign covers are replaced.

Without `-y` *and* without a terminal (cron, pipes) it plays safe: MP4 files
are not remuxed and existing covers are never replaced.
`--reset-all` refuses to run without a terminal unless `-y` is given.

### Things to know

- **MP4 remuxing** writes a complete temporary copy next to the original, so
  it needs that much free space. Nothing is re-encoded.
- **WebM files are skipped.** The WebM format does not allow attachments.
- **The poster is marked inside the file.** MKV covers carry the attachment
  description `poster-embed Cover Image`. MP4 cover art has no description
  field, so for MP4s the same text is stored as a JPEG comment inside the
  cover image (every MP4 cover is saved as JPEG for this reason).
- **iTunes search results depend on your region** and are sometimes empty.

## Development

```sh
make check    # bash -n + shellcheck
make test     # test suite; no network or video tools needed
nix develop   # shell with shellcheck, mkvtoolnix, ffmpeg, ...
```

Changes are listed in [CHANGELOG.md](CHANGELOG.md).

## AI disclosure

This project was developed with the help of AI models: GLM 5.2 and
Claude Opus 5.5 were used for writing and reviewing code and documentation.

## License

[MIT](LICENSE) © 2026 Harshit Tomar
