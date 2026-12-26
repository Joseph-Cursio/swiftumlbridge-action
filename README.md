# swiftumlbridge-action

GitHub Action wrapper for [`swiftumlbridge`](https://github.com/Joseph-Cursio/SwiftUMLStudio) — generate architectural UML diagrams from Swift source.

## Requirements

- **macOS runner** (`runs-on: macos-latest`, `macos-26`, etc.). The action fails fast on Linux/Windows.
- **Xcode 26+ (Swift 6.2 or later)**. Default on `macos-26`; on `macos-latest` you may need [`maxim-lobanov/setup-xcode@v1`](https://github.com/maxim-lobanov/setup-xcode) with `xcode-version: latest-stable`.

## Usage

### Class diagram of a Sources directory

```yaml
jobs:
  diagram:
    runs-on: macos-26
    steps:
      - uses: actions/checkout@v4
      - uses: Joseph-Cursio/swiftumlbridge-action@v0.1.0
        with:
          command: classdiagram
          args: Sources --output consoleOnly
```

### Class diagram as an SVG file

SVG output needs an action release newer than `v0.1.0`, which didn't install the layout engine. The action puts `swiftumlbridge` on `$PATH`, so a step after it can save the diagram to a file:

```yaml
      - run: swiftumlbridge classdiagram Sources --format svg --output consoleOnly > diagram.svg
```

### Sequence diagram from a specific entry point

```yaml
      - uses: Joseph-Cursio/swiftumlbridge-action@v0.1.0
        with:
          command: sequence
          args: --entry MyService.start Sources --depth 3
```

### Module dependency graph, pinned to a specific Bridge release

```yaml
      - uses: Joseph-Cursio/swiftumlbridge-action@v0.1.0
        with:
          version: v1.0.0
          command: deps
          args: Sources --modules
```

## Inputs

| Input | Required | Default | Description |
|---|---|---|---|
| `command` | Yes | — | `classdiagram`, `sequence`, `activity`, `state`, `er`, `deps`, or `component`. |
| `version` | No | `v1.0.0` | SwiftUMLBridge release tag to install. Pin explicitly in production workflows. |
| `args` | No | `""` | Extra CLI arguments passed verbatim after the subcommand. Whitespace-split — arguments with embedded spaces are not preserved. |
| `working-directory` | No | `.` | Directory to run `swiftumlbridge` in. |

## How it works

1. Verifies the runner is macOS.
2. Restores `~/.cache/swiftumlbridge/<version>/` via `actions/cache@v5` (key `swiftumlbridge-v2-<version>-<os>-<arch>`).
3. On cache miss, shallow-clones the SwiftUMLStudio repo at the requested tag and runs `swift build -c release --product swiftumlbridge`, then keeps the executable and the resource bundle that SVG output needs.
4. Adds the cache directory to `$GITHUB_PATH`, so `swiftumlbridge` is on `$PATH` for subsequent steps too.
5. Runs `swiftumlbridge <command> <args>` in the chosen working directory.

## Versioning

This action is versioned independently of SwiftUMLBridge. The `version` input pins the Bridge CLI; the `uses: …@vX.Y.Z` ref pins the action's own behaviour.

## License

MIT — see [LICENSE](./LICENSE). SwiftUMLBridge itself is also MIT-licensed.
