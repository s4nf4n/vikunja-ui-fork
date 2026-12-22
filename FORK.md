# <app> — UI fork

Personal fork of [<app>](https://github.com/<org>/<app>). **Not affiliated with, or endorsed by, the
<app> project.** Maintained for one household instance: no support, no roadmap, issues disabled.

## What is different

<bullet list of the actual modifications, file by file>

Everything else is unchanged upstream code.

## License

Licensed under [AGPL-3.0-or-later](LICENSE), same as upstream. Modifications relative to upstream are
marked in the commit history and listed above, as required by section 5 of the AGPL. The complete
corresponding source of every published image is this repository — the Dockerfile builds the frontend
from the tree and embeds it into the binary.

## Image

Built by GitHub Actions on every `v*` tag push (`.github/workflows/fork-image.yml`):

```
docker pull ghcr.io/<owner>/<repo>:<tag>
```

Use it in place of the upstream image. Database and volumes are untouched; migrations run on start like
in any upstream release.
