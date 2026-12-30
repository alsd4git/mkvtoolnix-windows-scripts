# MKVToolNix Windows Scripts

[![CI](https://github.com/alsd4git/mkvtoolnix-windows-scripts/actions/workflows/ci.yml/badge.svg)](https://github.com/alsd4git/mkvtoolnix-windows-scripts/actions/workflows/ci.yml)

> Formerly **MKVToolNixScriptCollection**.

Windows Command Prompt utilities for remuxing video files and managing MKV
cover art with [MKVToolNix](https://mkvtoolnix.download/).

## Requirements

- Windows 10 or later
- An installed or portable copy of MKVToolNix with `mkvmerge.exe` and
  `mkvpropedit.exe`

## Portable setup

Download both `mkvtoolnix-windows-scripts-0.1.0.zip` and its `.zip.sha256`
file from [release v0.1.0](https://github.com/alsd4git/mkvtoolnix-windows-scripts/releases/tag/v0.1.0).
In PowerShell, open the download directory and verify the ZIP before extracting it:

```powershell
$zip = 'mkvtoolnix-windows-scripts-0.1.0.zip'
$expected = (Get-Content -Raw -LiteralPath "$zip.sha256").Split(' ')[0]
if ((Get-FileHash -Algorithm SHA256 -LiteralPath $zip).Hash -ne $expected) {
    throw 'ZIP checksum mismatch'
}
Expand-Archive -LiteralPath $zip -DestinationPath "$env:USERPROFILE\Tools"
```

Keep the scripts separate from media and from the MKVToolNix installation.
This setup needs no administrator access.

Open a Command Prompt and replace the example directories with your actual
paths. If you have multiple copies of MKVToolNix, use the directory containing
both executables for the version you want.

```bat
set "MKV_SCRIPTS=%USERPROFILE%\Tools\mkvtoolnix-windows-scripts-0.1.0\scripts"
set "NoDefaultCurrentDirectoryInExePath=1"
set "PATH=%USERPROFILE%\Tools\MKVToolNix;%PATH%"
where "$PATH:mkvmerge.exe"
where "$PATH:mkvpropedit.exe"
```

Verify that the first result for each command points to the chosen MKVToolNix
directory. These settings apply to the current Command Prompt session.
Use a new session to switch MKVToolNix versions.

To upgrade, extract the new ZIP into a separate directory and point
`MKV_SCRIPTS` there. To remove an extracted copy, close the session and delete
its directory. Keep media and MKVToolNix itself in their own directories.

If you previously ran the old installer, it may have copied helpers into
MKVToolNix's directory and edited your user PATH. This setup leaves those
settings and files alone.

## Safety

`ALLtoMKV.bat` keeps source videos by default and refuses to overwrite an
existing MKV or log. Source deletion is available only through the explicit
`--delete-source` option, and only after `mkvmerge` exits successfully and
creates a non-empty MKV. Keep backups before modifying a media library.

`mkvAddCover.bat` never deletes or renames artwork. It attaches the selected
image directly to each MKV and names the attachment `cover.jpg` or
`cover.png`.

## Scripts

### `ALLtoMKV.bat`

Remuxes supported video files into MKV without re-encoding. Supported inputs:

- `.avi`, `.mp4`, `.flv`, `.mpg`, `.mpeg`, `.rmvb`, `.ts`, and `.mov`

Run the script from the directory containing the media files. Each input gets
a `.mkvmerge.log` file, which is kept for review. Existing output or log files
are not overwritten. The default command keeps every source file:

```bat
"%MKV_SCRIPTS%\ALLtoMKV.bat"
```

To remove a source only after a verified successful remux, explicitly opt in:

```bat
"%MKV_SCRIPTS%\ALLtoMKV.bat" --delete-source
```

Warnings and errors reported through a non-zero `mkvmerge` exit status keep the
source. The script exits with a non-zero status if any input fails or is
skipped because of a collision.

### `toMKV.bat`

Remuxes one file into MKV without re-encoding. Pass the source path as the first argument:

```bat
"%MKV_SCRIPTS%\toMKV.bat" "D:\Videos\example.mp4"
```

The source file is retained. If an MKV with the same base name already exists, `mkvmerge` decides whether the command can proceed.

### `mkvAddCover.bat`

Attaches artwork to each MKV in the current directory. For each file it selects
the first available image in this order: matching `movie_name.png`, matching
`movie_name.jpg`, generic `cover.png`, then generic `cover.jpg`. If no image is
available, that MKV is skipped. All images are retained, including on failure.

```bat
cd /d D:\Videos\Movie
"%MKV_SCRIPTS%\mkvAddCover.bat"
```

## Building a portable ZIP

From a checkout with Git and PowerShell 7, run the following command using a
new output directory. The example uses a test version. The build reads the
committed files at `HEAD` and creates a ZIP and a SHA-256 checksum file.

```powershell
./tools/build-portable.ps1 -Version 0.0.0-test -OutputDirectory ./portable-test
```

Compare `Get-FileHash -Algorithm SHA256` for the ZIP with the hash in its
`.sha256` file. After extraction, use the versioned folder in place of
`mkvtoolnix-windows-scripts-0.1.0` in the setup above. See the [changelog](CHANGELOG.md).

## License

The repository's batch scripts are MIT licensed. See [LICENSE](LICENSE).
