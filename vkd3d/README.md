# Optional files for a fast second start

vkd3d-proton translates DirectX 12 to Vulkan inside Proton. Two changed files, `d3d12.dll` and `d3d12core.dll`, remove the slow second start. [Why this works](../docs/slow-start.md).

| `vkd3d/dll/` | What happens |
|---|---|
| has both files | Only the first start is slow. `start.sh` makes its own copy of Proton (about 1.5 GB) in the Tequila folder and puts the files there. Your Steam version of Proton stays as it is. |
| is empty | Everything works with the normal Proton. The first two starts are slow, and a slow start can come back later. |

After you add or remove the files, the next start is slow once, because each version has its own shader cache.

## Download them

`caballito.zip` from the releases already has both files. If you use git, get `caballito-vkd3d.zip` from the [releases](https://github.com/ssnake/caballito/releases), check it, and unpack the two files into `vkd3d/dll/`:

```bash
cd vkd3d
sha256sum -c caballito-vkd3d.zip.sha256
unzip caballito-vkd3d.zip -d dll
```

## Or build them

You need git, Docker, and about 1.5 GB of space for the tools. You do not need Windows or a Microsoft SDK.

```bash
vkd3d/build.sh
```

The script does this:

1. Downloads vkd3d-proton at commit `f5210c14b390d2d8000f5d234a3e4d97b3e6d415`, the version in Proton Experimental on 2026-12-29.
2. Applies [sampler-order.patch](sampler-order.patch).
3. Builds a container with the tools: `mingw-w64`, `meson`, `ninja` and `glslang` ([Dockerfile](Dockerfile)).
4. Compiles the 64-bit files and puts them into `vkd3d/dll/`.

Without Docker, install the same tools and run this in the patched source folder:

```bash
meson setup --cross-file build-win64.txt --buildtype release --strip out
ninja -C out
```

## Good to know

- Use them only with Tequila and this game. The change has the samplers of this game built in.
- They are tested only on an RTX 2070 with driver 595.112.07.
- When Proton updates, `start.sh` makes a new copy and keeps using these files. If something breaks after an update, empty `vkd3d/dll/` first.

## Licence

vkd3d-proton uses the LGPL 2.1 or later. The table of samplers in the patch comes from Tequila, which uses the GPL 3. So the patch and the built files are shared under the [GPL 3](LICENSE-GPL-3.txt), not under the MIT licence of the rest of this repository.
