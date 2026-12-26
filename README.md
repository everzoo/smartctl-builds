# smartctl builds for Sentinowl

[Sentinowl](https://sentinowl.com) reads drive health with `smartctl`, which is part of
[smartmontools](https://www.smartmontools.org). This repo contains what you need to check that the `smartctl` in your
installation is what we say it is, without having to trust us.

| Platform | What we ship | How to check it |
|---|---|---|
| Windows | smartmontools 7.5 with [our changes](#our-changes) | Build it yourself |
| Linux | smartmontools 7.5, unmodified | Build it yourself |
| macOS | smartmontools 7.5 from Homebrew, signed by us | [Remove our signature](#macos) and compare it with Homebrew's |

[checksums.txt](checksums.txt) lists the SHA-512 of every version we have shipped since smartmontools 7.5.

## Build it yourself

You need Docker, and an x86-64 computer is best. Each command builds one binary, saves it to a `build` directory, and says
whether it's identical to the one we ship:

```sh
./linux/build.sh
./windows/build.sh
```

Then compare the printed SHA-512 with your installation. On Windows, in PowerShell:

```powershell
Get-FileHash "$env:LOCALAPPDATA\Sentinowl\smartctl.exe" -Algorithm SHA512
```

On Linux, `smartctl` is in the same directory as `sentinowl`:

```sh
sha512sum <install-dir>/smartctl
```

The builds are reproducible because everything that goes into them is fixed: the source by its commit hash, the base image
by its digest, and all Debian packages by the date of a snapshot from [snapshot.debian.org](https://snapshot.debian.org). That
server can be slow. If a download fails, run the command again.

## Our changes

The Linux build is the unmodified [7.5 release](https://github.com/smartmontools/smartmontools/tree/svn/tags/RELEASE_7_5).

The Windows build adds support for NVMe drives behind the Intel RST driver, which smartctl can't read otherwise. The source is in
the [`intel-rst-7.5`](https://github.com/everzoo/smartmontools/tree/intel-rst-7.5) branch of our fork
([compare](https://github.com/everzoo/smartmontools/compare/f276b249fdc84019403491303479485030ac7c80...intel-rst-7.5)). It's based on
[a proposed change](https://github.com/smartmontools/smartmontools/pull/662) to smartmontools, and only changes
`os_win32.cpp`. It only reads from the drives.

## Older Windows versions

Before 0.14.6, Sentinowl for Windows contained the official smartmontools 7.5 binary. You can compare it with the original:

1. Download `smartmontools-7.5.win32-setup.exe` and its `.asc` signature from the
   [7.5 release](https://github.com/smartmontools/smartmontools/releases/tag/RELEASE_7_5).
2. Check the signature. It was made with key `0C9577FD2C4CFCB4B9A599640A30812EFF3AEFF5`, which you should get from the
   smartmontools project, not from us:
   ```sh
   gpg --verify smartmontools-7.5.win32-setup.exe.asc smartmontools-7.5.win32-setup.exe
   ```
3. Extract the 64-bit binary, which is in `bin` and not in `bin32`, and compare it with `smartctl.exe` in your installation:
   ```sh
   7z x -tnsis -oupstream smartmontools-7.5.win32-setup.exe
   sha512sum upstream/bin/smartctl.exe
   ```

## macOS

We use the `smartctl` from Homebrew's `smartmontools` 7.5 packages for macOS Ventura, without changing the program. But macOS requires
every program in an app to be signed, and our signature is stored in the file. So its SHA-512 is different until you remove the
signature again. Do that with a copy, so that the app stays intact:

```sh
cp /Applications/Sentinowl.app/Contents/MacOS/smartctl /tmp/smartctl
codesign --remove-signature /tmp/smartctl
printf '\300\001' | dd of=/tmp/smartctl bs=1 seek=1393 conv=notrunc
shasum -a 512 /tmp/smartctl
```

The result is in [checksums.txt](checksums.txt), as `macos-arm64` "without any signature" for Apple Silicon, or as `macos-x86_64` for
Intel.

**What the third command does:** the file also says how much memory its last section needs, which includes the signature. Ours is
larger than Homebrew's, so signing raises that number from `0x1c000` to `0x20000`, and `codesign` doesn't lower it again. The command
writes the two bytes that differ. It can't hide any other change, because the SHA-512 only matches if all other bytes are the same.

To get Homebrew's file, set `digest` to the line for your Mac. Both are also in
[Homebrew's own package definition](https://github.com/Homebrew/homebrew-core/blob/a74a0b9eefc0d50d0af792101ac4f20a6e8aa424/Formula/s/smartmontools.rb),
as `arm64_ventura` and `ventura`:

```sh
digest=43f66ca1752c078cf5a4f9bb7943bcb27e3ddef33ca0479c69c4491c7f567978  # Apple Silicon
digest=6efc9fd70ae3cc6dfbfb30ef3ab20bd5ca81516d6beaafde3d3b8e3ccd9691a3  # Intel

cd /tmp
curl -L -H "Authorization: Bearer QQ==" -o bottle.tar.gz "https://ghcr.io/v2/homebrew/core/smartmontools/blobs/sha256:$digest"
shasum -a 256 bottle.tar.gz  # has to be the same as the digest
tar -xzf bottle.tar.gz
chmod u+w smartmontools/7.5/bin/smartctl
codesign --remove-signature smartmontools/7.5/bin/smartctl
shasum -a 512 smartmontools/7.5/bin/smartctl
```

Homebrew signs its Apple Silicon programs too, so that signature also has to be removed. The Intel file has none, and
`codesign` leaves it as it is.

## License

smartmontools is licensed under the GNU General Public License, version 2 or later, and so is everything in this repo. See
[LICENSE](LICENSE).

This repo is a copy of a directory in Sentinowl's own source, where we make our changes first.
