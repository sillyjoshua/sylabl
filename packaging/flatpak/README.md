# Flatpak (Flathub)

Files for the Flathub repo `flathub/io.github.sillyjoshua.sylabl`:

- `io.github.sillyjoshua.sylabl.yml`: the manifest. It takes the `.deb` of the newest
  stable GitHub release and puts it into `/app`.
- `io.github.sillyjoshua.sylabl.metainfo.xml`: name, text, screenshots and releases for
  software centers.

The app ID follows the `io.github.<owner>.<repo>` convention and points at the GitHub
repository `sillyjoshua/sylabl`. Flathub verifies GitHub-based IDs against that repository,
not against a `glyph.my` domain file.

## Test locally (Linux)

```bash
flatpak install -y flathub org.flatpak.Builder
git clone https://github.com/flathub/shared-modules
flatpak run org.flatpak.Builder --user --install --force-clean \
  --install-deps-from=flathub build-dir io.github.sillyjoshua.sylabl.yml
flatpak run io.github.sillyjoshua.sylabl
flatpak run --command=flatpak-builder-lint org.flatpak.Builder manifest io.github.sillyjoshua.sylabl.yml
flatpak run --command=flatpak-builder-lint org.flatpak.Builder appstream io.github.sillyjoshua.sylabl.metainfo.xml
```

## New versions

Flathub's bot (`x-checker-data`) opens a pull request in the Flathub repo
when a new stable release is out. Pre-releases are skipped. Before merging it,
add the version to `<releases>` in the metainfo file (here and there).
