# Contributing

## Setup

Go and `make`. `make tools` installs the pinned golangci-lint, govulncheck and actionlint; the full check also needs `gitleaks` and `fleetlint`. `prek install` turns on the commit hooks.

```sh
make check          # lint, tests, vulnerabilities, secrets, fleetlint; what CI runs
make check-fast     # lint and tests
```

## Making a change

- One concern per pull request, against `main`. Open an issue first for a new rule family or stack.
- A rule change has a second part in [fleetlint](https://github.com/fleetlint/fleetlint): a passing and a failing fixture with the new catalog version. "Changing a rule" in the [README](README.md) has the steps, [writing rules](https://fleetlint.org/writing-rules/) the format.
- A change users notice gets a line under `[Unreleased]` in CHANGELOG.md.
- Commits follow Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`).

## Reporting a vulnerability

See [SECURITY.md](SECURITY.md); do not open a public issue.
