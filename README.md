<img src="https://raw.githubusercontent.com/fleetlint/fleetlint/main/assets/fleetlint.svg" alt="fleetlint logo" width="96" align="right">

# fleetlint catalog

The rules [fleetlint](https://github.com/fleetlint/fleetlint) checks a repository against, and the files its fixes write, as data.

- `presets/`: what a repository extends as `fleetlint:<name>`: `minimal` (the floor for any repository), `recommended` (the default; includes `minimal`), `slop` (an add-on with heuristics for careless or generated code), `strict` and `oss` (`recommended` tightened, see their descriptions). A preset selects from the library with `- use: <id or glob>` or adjusts an included preset with `overrides:`; it defines no rules itself.
- `rules/`: the rule library, one rule per file at `rules/<family>/<name>.yaml` (the path spells the id: `rules/repo/readme-present.yaml` is `repo/readme-present`). This is where a rule is read, changed or added. A capability states a requirement once and each stack implements it with its own tools at `rules/<family>/<name>/<stack>.yaml` (`rules/lint/configured/go.yaml` is `lint/configured/go`); `any.yaml` is the stack-neutral implementation. [The capability matrix](https://fleetlint.org/rules/capabilities/) shows which stack implements what.
- `aliases.yaml`: rule ids that were renamed and the ids that replace them; fleetlint reads an old id in a configuration as those, with a warning.
- `stacks/`: one file per stack (`stacks/go.yaml`): how fleetlint detects it and what its dev environment needs. A new stack is a definition here plus implementations of the capabilities it should meet, `templates/check/<stack>.yml` and `templates/pre-commit/<stack>.yaml`, and, so that `fix` writes a working task runner file, `templates/recipes/<stack>.yaml`.
- `artifacts/`: one file per artifact kind a release can publish (`artifacts/image.yaml`): a CEL expression naming the workflows that publish it. The release capabilities (`by: artifact`) are implemented per kind at `rules/release/<name>/<kind>.yaml`; a new registry or publish action is a change here.
- `templates/`: what `fleetlint fix` creates (editor and git attributes, linter configuration, changelog, security policy, a Makefile, justfile and Taskfile with the task-runner contract) and the fragments it assembles the hook configuration, the check workflow and the release workflow from (`pre-commit/`, `check/`, `release/`: a shared head, one toolchain fragment per stack, a GoReleaser or `make dist` publisher).

What the rules stand for is described in [the baseline](https://fleetlint.org/baseline/), [the stack profiles](https://fleetlint.org/stacks/) and [the slop catalog](https://fleetlint.org/slop/); the rule format in [writing rules](https://fleetlint.org/writing-rules/). The source of those pages is [fleetlint/docs](https://github.com/fleetlint/docs).

## Quickstart

Every fleetlint binary embeds one version of this catalog, so nothing is needed for the usual case:

```yaml
# .fleetlint.yaml
version: 1
extends: [fleetlint:recommended]
```

To use another version of the catalog than your binary ships, pin it; rules and templates then come from that version, fetched once and cached:

```yaml
version: 1
catalog: { version: v0.1.0 }     # a tag or a full commit SHA of this repository
extends: [fleetlint:recommended]
```

The same version is published as a signed OCI artifact with every tag (`.github/workflows/publish.yml`), the whole tree in one artifact; pin it with `catalog: { oci: ghcr.io/fleetlint/catalog:v0.1.0 }`. `scripts/oci-push.sh` builds it and `scripts/oci-check.sh` loads it with fleetlint; the check workflow runs both against a throwaway registry on every change, so a tag publishes only what already loaded.

Each preset states the engine level it was written for (`metadata.engine`). A fleetlint that cannot run a version says so in one message instead of failing rule by rule.

To build your own baseline on these presets, write a catalog that includes one and adjusts it with `overrides:` (see [organisations](https://fleetlint.org/organisations/)).

## Changing a rule

Rules are YAML with [CEL](https://cel.dev) predicates. This repository only checks that the files are present; the engine that evaluates them is in fleetlint, which tests every rule against a passing and a failing fixture. A rule change therefore has two parts: the change here, and in fleetlint the fixture and the new catalog version in `go.mod`; and in fleetlint/docs the regenerated rule pages.

```sh
make check    # format, vet, tests
```

## Architecture

The repository is data: no code runs here beyond one Go file and its presence test.

- `presets/` are the entry points a repository extends (`fleetlint:minimal`, `fleetlint:recommended`, `fleetlint:strict`, `fleetlint:oss`, `fleetlint:slop`). A preset selects rules from the library with `use:` and sets the engine level it needs.
- `rules/` is the library, one YAML file per rule with CEL predicates. A capability (`kind: capability`) has one implementation per stack in `rules/<family>/<name>/<stack>.yaml`, or per artifact kind when it says `by: artifact`.
- `stacks/` and `artifacts/` define what the engine detects: a stack from the files of a repository, an artifact kind from the workflows that publish it. Rules address them by id.
- `templates/` are the files `fleetlint fix` writes, per stack and forge.
- `aliases.yaml` maps retired rule ids to their successors, so a pinned configuration keeps working across versions.

The data flows one way: fleetlint embeds this module (`catalog.go` exposes each directory as an `embed.FS`) and loads presets, library, stacks, artifacts and templates from it; the publish workflow pushes the same tree as one signed OCI artifact per tag, with an SBOM and build provenance on its digest, so a repository can pin `catalog: {oci: ghcr.io/fleetlint/catalog:<tag>}` and get the same files through the registry. The presets carry no version of their own: they are versioned with this repository's tags. Everything that evaluates a rule, and every fixture, lives in fleetlint.

## License

MIT, see `LICENSE`.

Files that fleetlint writes into your repository from these templates belong to that repository. Use, change and distribute them under whatever terms you like; no attribution or license notice is required for them.
