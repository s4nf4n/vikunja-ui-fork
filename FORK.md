# Vikunja — UI fork

Personal fork of [Vikunja](https://github.com/go-vikunja/vikunja). **Not affiliated with, or endorsed
by, the Vikunja project.** Maintained for one household instance: no support, no roadmap, issues
disabled.

## What is different

Fork branch: `ui` (rebased onto the upstream release tag it is forked from, currently `v2.9.1`).

UI changes only — no changes to API behaviour, business logic, store data flow, or the database
schema. The design rules and the list of touched components live in
[`docs/ui-design.md`](docs/ui-design.md).

- `docs/ui-design.md` — design rules carried over from the task-view proposal (mockup "Vorschlag D")
- `frontend/src/…` — template/style edits implementing those rules (see the doc for the current list)
- `.github/workflows/fork-image.yml` — builds and publishes an image on `v*` tag pushes
- `sync-upstream.sh` — helper to rebase `ui` onto a new upstream release tag

Everything else is unchanged upstream code.

## License

Licensed under [AGPL-3.0-or-later](LICENSE), same as upstream. Modifications relative to upstream are
marked in the commit history and listed above, as required by section 5 of the AGPL. The complete
corresponding source of every published image is this repository — the Dockerfile builds the frontend
from the tree and embeds it into the binary.

## Image

Built by GitHub Actions on every `v*` tag push (`.github/workflows/fork-image.yml`):

```
docker pull ghcr.io/s4nf4n/vikunja-ui-fork:<tag>
```

Use it in place of the upstream image. Database and volumes are untouched; migrations run on start like
in any upstream release.

Tags follow `<upstream>-ui.<n>`, e.g. `v2.9.1-ui.1` = upstream v2.9.1 plus the fork's UI changes.
`:latest` always points at the most recently built tag.
