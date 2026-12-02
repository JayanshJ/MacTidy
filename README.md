<p align="center">
  <img src="assets/logo.svg" width="128" height="128" alt="MacTidy icon">
</p>

<h1 align="center">MacTidy</h1>

<p align="center">
  Reclaim disk space on macOS — <em>honestly</em>.<br>
  No RAM-freeing theater, no fake "speed boosts", no <code>rm</code>.
</p>

<p align="center">
  <a href="https://github.com/JayanshJ/MacTidy/releases/latest"><img src="https://img.shields.io/github/v/release/JayanshJ/MacTidy?label=release" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Swift-SwiftUI%20%2B%20SwiftPM-F05138?logo=swift&logoColor=white" alt="Swift">
  <img src="https://img.shields.io/badge/tests-534%20passing-30A14E" alt="534 tests passing">
  <img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT license">
</p>

<p align="center">
  <img src="assets/screenshots/overview.png" width="820" alt="MacTidy Overview: space that is safe to clean, what is growing, and what came back after a cleanup">
</p>

MacTidy is a native macOS app that shows where your disk space went, what is
safe to remove, and what keeps growing. It is built for developers first: it
understands `node_modules`, Xcode DerivedData, Rust `target/`, Docker, package
manager caches and AI coding agent data, not just "large files".

File cleanup only ever **moves things to the Trash**, after a deny-by-default
safety check on every path. You can put anything back from the app's
**Recently Trashed** list.

## Why it is different

- **Honest numbers.** Categories never overlap, so the total is not counted
  twice. APFS clones that already share storage are not reported as wasted.
  Space MacTidy cannot explain is labelled as unexplained.
- **Trash, not delete.** File cleanup calls `FileManager.trashItem` and nothing
  else. The only files MacTidy deletes outright are its own logs, schedules and
  temporary files.
- **Deny by default.** A path must sit inside an allowed folder and pass a
  system and credential denylist (`/System`, `~/.ssh`, keychains, browser login
  data, cloud tokens…) after symlinks are resolved. One refused path is skipped;
  the rest of the plan continues.
- **Risk is shown, not hidden.** Every item is Safe, Caution or Danger. Only
  Safe items are ever preselected or cleaned by a schedule.
- **No theater.** No "free up RAM" button, no speed boosts, no scare numbers.

## What it does

<p align="center">
  <img src="assets/screenshots/cleanup.png" width="410" alt="Cleanup categories">
  <img src="assets/screenshots/what-changed.png" width="410" alt="What Changed between two scans">
</p>

### Find and reclaim space

- **Cleanup.** 34 categories: Xcode DerivedData, DeviceSupport and Archives,
  simulators, `node_modules`, Rust, Swift, Gradle, Maven, Python, Flutter and
  Unity build output, Homebrew and package manager caches, AI coding agent
  data, Application Support caches, old installers, stale screenshots, iOS
  backups, logs and more. "Free up X GB" builds a plan for a target you type in.
- **Projects.** Finds the git repositories in your code folders and ranks them
  by build output and how long they have been untouched. You can trash just the
  build output, or archive a project to a verified zip first.
- **Disk Map.** A treemap and list of any folder, with search, filters,
  multi-select cleanup and a "Why Is This Big?" explanation.
- **What Changed.** Compares dated scans to show what grew over a week, a month
  or three months, and what came back after you cleaned it.
- **Duplicates.** SHA-256 duplicate finder. Deduplicate replaces extra copies
  with APFS clones, so every path keeps working and the space comes back.
- **Uninstaller and App Storage.** Lists apps with their data in `~/Library`,
  and removes an app together with the leftovers you select.
- **Managed elsewhere.** Steam games, Docker's disk, virtual machines, message
  attachments and iCloud Drive are shown with their size but never offered for
  cleanup, because another app or setting owns them.
- **Snapshots.** Lists local Time Machine snapshots and deletes the ones you
  choose.

<p align="center">
  <img src="assets/screenshots/project.png" width="820" alt="A project's build output, worktrees and archive option">
</p>

### Developer tools

- **Dev Tools.** Listening TCP ports with the process behind each one and a
  confirmed kill, package manager cache cleaning (npm, Yarn, pnpm, Homebrew,
  Cargo), unavailable iOS Simulator cleanup, network interfaces, DNS servers,
  open connections and a DNS cache flush.
- **Docker.** Images, containers, Compose projects and volumes, removed one
  item at a time, plus a build cache prune. MacTidy never runs
  `docker system prune`.

### Also included

- **Vitals.** CPU load, thermal state, battery health and the apps using the
  most CPU and memory. Readings only; nothing here claims to speed up your Mac.
- **Login Items.** Audits login items, launch agents and launch daemons, flags
  ones whose program no longer exists, and disables or restores them.
- **App Inspector.** Architecture (Apple Silicon, Universal or Intel), data
  footprint, running processes, ports, launch items and signing for any app.
- **Maintenance.** A few well-known fixes (rebuild Spotlight, reset Quick Look
  and font caches, restart Finder or Dock) and Finder, Dock and screenshot
  settings you can switch and reset. Each shows the exact command it runs.
- **Menu bar and schedules.** A menu bar panel with free space and vitals, and
  scheduled runs that either clean Safe items or only scan.
- **AI advisor (optional).** Connect Ollama, OpenAI or Anthropic for
  explanations and suggestions. Everything works without it, and sending file
  paths to the model is a setting you control.

## What cannot be undone

Moving files to the Trash is reversible. These actions are not, so each one
asks for confirmation first, and shows the command where it runs one:

- deleting Time Machine local snapshots
- removing Docker images, containers, volumes or build cache
- package manager cache cleans and simulator cleanup
- killing a process
- pruning stale git worktree records (`git worktree prune`)
- the Maintenance commands
- the Uninstaller's privacy permission reset for the removed app
- Empty Trash, which empties the whole Trash through Finder

## Install

Requires macOS 14 (Sonoma) or newer.

### Download

1. Download [`MacTidy.app.zip`](https://github.com/JayanshJ/MacTidy/releases/latest/download/MacTidy.app.zip)
   from the [latest release](https://github.com/JayanshJ/MacTidy/releases/latest).
2. Unzip it and move `MacTidy.app` to `/Applications`.
3. MacTidy is not notarized by Apple, so macOS blocks the first launch. Clear
   the download flag:

   ```sh
   xattr -dr com.apple.quarantine /Applications/MacTidy.app
   ```

   Or try to open the app once, then go to **System Settings → Privacy &
   Security** and click **Open Anyway**.

The release build is universal (Apple Silicon and Intel) and ad-hoc signed.
The Intel half has been run under Rosetta, not on an Intel Mac. It checks GitHub
for new releases and can update itself. Because it is ad-hoc signed, macOS
treats each update as a new app, so **Full Disk Access has to be granted again
after every update**.

### Build from source

You need the Xcode Command Line Tools (`xcode-select --install`). Full Xcode is
not required.

```sh
curl -fsSL https://raw.githubusercontent.com/JayanshJ/MacTidy/main/install.sh | bash
```

The script clones the repo, creates a self-signed signing certificate, builds
the app, installs it to `/Applications` and opens the Full Disk Access pane.
Or do it by hand:

```sh
git clone https://github.com/JayanshJ/MacTidy.git
cd MacTidy
make cert   # one-time: self-signed cert, so Full Disk Access survives rebuilds
make app    # release build → dist/MacTidy.app
mv dist/MacTidy.app /Applications/
open /Applications/MacTidy.app
```

A release update is ad-hoc signed, so installing one over a self-signed source
build drops the Full Disk Access grant. The install script turns off
**Download and install updates automatically** for that reason; if you build by
hand, turn it off in Settings. Re-run the script, or rebuild, to update.

### Full Disk Access

On first launch MacTidy asks for Full Disk Access: **System Settings → Privacy
& Security → Full Disk Access**, then add `MacTidy.app`. Without it macOS hides
parts of `~/Library` from the scanner. You can continue without it, and MacTidy
will say that its results are incomplete.

### Troubleshooting

- **macOS says it cannot verify or check the app.** Expected for an app that
  is not notarized. Use the `xattr` command or **Open Anyway** above.
- **MacTidy asks for Full Disk Access again after an update or rebuild.** An
  ad-hoc signature changes with every build, so macOS drops the grant. Remove
  the old MacTidy entry in the Full Disk Access list and add the app again. A
  source build signed with `make cert` keeps the grant across rebuilds.
- **You moved the app after granting access.** Remove the old entry and add
  the app from its new location.

## Development

```sh
make test    # CoreKit suite: 534 tests, Swift Testing
make app     # release build → dist/MacTidy.app, then codesign
make run     # build and open
make cert    # one-time self-signed "MacTidy Signing" certificate
make clean
make release # universal build, zipped and published as a GitHub release
```

Use `make test`, not `swift test`. With only the Command Line Tools installed,
SwiftPM's test runner cannot find `Testing.framework` and silently runs zero
tests; `make test` passes the flag that fixes it.

The code is two SwiftPM targets:

- **CoreKit** has no UI. It holds the scanners, the safety layer, scheduling
  and the AI adapters, and it is what the tests cover.
- **MacTidyApp** is the SwiftUI app.

To render every screen with fixture data, in light and dark, without scanning
or deleting anything:

```sh
dist/MacTidy.app/Contents/MacOS/MacTidy --snapshot /tmp/mactidy-shots
```

[`CLAUDE.md`](CLAUDE.md) has the detailed architecture notes.

## Safety model

Every file cleanup goes through one pipeline:

```
ScanItem(s) → DeletionPlan → SafePathPolicy.classify (per item) → Trasher.trash (move to Trash only)
```

- `SafePathPolicy` is deny-by-default. A candidate must resolve, after
  symlinks, inside an allowed root (your home folder, `/Applications`,
  `/usr/local`, `/opt/homebrew`, or a folder you picked). A hard denylist of
  system paths, credentials and protected app data overrides everything, and
  critical folders such as `~/Library` or `~/Downloads` can never be trashed
  whole.
- `DeletionExecutor` checks each item separately. A refused item is skipped
  and reported with the reason; the others continue.
- `Trasher` is the only code that moves files, and it only moves them to the
  Trash.
- Everything trashed is recorded so it can be restored, and each cleanup is
  logged with what it actually reclaimed.

Commands that are not file moves (Docker, `tmutil`, package managers,
maintenance) run through a separate confirmed path that shows the literal
command. See [What cannot be undone](#what-cannot-be-undone).

MacTidy is not sandboxed, because scanning with Full Disk Access, moving items
to the Trash and APFS cloning do not work in the App Sandbox.

## License

[MIT](LICENSE)
