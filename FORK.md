# meshRF fork of Open Topo Data

This is [d3mocide/opentopodata](https://github.com/d3mocide/opentopodata), a
fork of [ajnisbet/opentopodata](https://github.com/ajnisbet/opentopodata)
maintained as the elevation service for
[meshRF](https://github.com/d3mocide/MeshRF). meshRF pins it as a git
submodule and publishes the image as `ghcr.io/d3mocide/meshrf-opentopodata`.

Upstream is lightly maintained (last release v1.9.0, Feb 2024), so this fork
carries dependency and security updates.

## Differences from upstream

- **Python 3.13** on Debian trixie (upstream: 3.11 / bookworm), base image
  pinned by digest.
- **Hashed lockfile.** `requirements.txt` is generated with
  `uv pip compile --generate-hashes` (`make update-requirements`); the
  builder stage verifies every download against it.
- **rasterio 1.5 / numpy 2.** Upstream caps `rasterio<1.4` and `numpy<2`.
  Two code changes in `opentopodata/backend.py` make the newer versions
  correct:
  - Fractional pixel coordinates come from `rasterio.transform.rowcol()`.
    Since rasterio 1.5, `DatasetReader.index()` casts to `int`, which
    breaks interpolation.
  - "Any NODATA input to an interpolation kernel gives a NODATA result" is
    enforced explicitly. Since GDAL 3.10, bilinear/cubic resampling skips
    NODATA neighbours and renormalises, which upstream's tests reject. Older
    GDAL was inconsistent here too.
- **No GDAL system packages.** rasterio's manylinux wheels bundle GDAL for
  amd64 and arm64, so the arm64 build no longer needs `libgdal-dev`.
- Removed debug `print()` calls from the request path.
- `docker/apple-silicon.Dockerfile` is kept for upstream parity but is no
  longer built or tested: `docker/Dockerfile` builds natively on arm64.
- CI actions pinned to commit SHAs.
- CRLF normalisation of `docker/run.sh` for Windows checkouts.

## Syncing with upstream

```sh
git remote add upstream https://github.com/ajnisbet/opentopodata.git  # once
git fetch upstream
git merge upstream/master
make test
```

After merging, rebuild the lockfile if upstream changed `requirements.in`,
and re-run `make test`. Then bump the submodule pointer in meshRF.
