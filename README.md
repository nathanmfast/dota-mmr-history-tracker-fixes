# Dota MMR History Tracker: Windows setup helper

A small, independently written Windows setup helper for the [upstream Dota MMR History Tracker](https://github.com/platzebo/dota-mmr-history-tracker), with local build steps for two fixes. It is not an official Valve or upstream release.

## Getting started (Windows x64)

1. Use **Code → Download ZIP**, then extract the whole archive into a new folder.
2. Run `Build Tracker.cmd` once. It downloads and checksum-verifies the pinned upstream source and official Go 1.27.5 compiler, selects the corrected Go dependencies, adds the new hero label locally, runs the tests, and builds the executable. Allow a few minutes, internet access, and a few GB of temporary disk space. No Git, separate Go installation, or administrator access is needed.
3. Exit Dota 2 and run `Sync MMR.cmd`. Enter your own Steam login name and approve your own Steam Mobile QR request. No password is entered in the tracker.
4. Run `View MMR.cmd`. Open [the local dashboard](http://127.0.0.1:8789/) if it does not open automatically. Keep the dashboard window running and refresh after a completed sync.

The database is created in `data\ledger.sqlite`. The dashboard listens only on localhost. Neither an existing database nor any authentication artifacts are part of this repository.

## What's fixed?

- Steam login: the local build selects [go-steam commit 9a7f19d](https://github.com/paralin/go-steam/commit/9a7f19d8abe870053addc3f565238efe67737053) for WebSocket CM transport and [compatible go-dota2 commit 6d32dc3](https://github.com/paralin/go-dota2/commit/6d32dc38d0751b315d6abfd38542729573e73315). This addresses the December 2026 legacy CM login problem.
- The public [Valve hero catalog](https://www.dota2.com/datafeed/herolist?language=english) identifies hero ID 150 as Bex & Bogg. The local build adds that label and a regression test.

The upstream project is pinned to [v1.1.0, commit 41a167a](https://github.com/platzebo/dota-mmr-history-tracker/tree/41a167aafcfa918751739852090746214b282536). This repository contains only the setup scripts; the original code and executable are not redistributed.

## Syncing history

The default sync imports up to 500 ranked MMR records per run and uses the existing automatic resume cursor. For a larger initial backfill, open PowerShell inside the setup folder:

```powershell
.\dota-mmr-history-tracker-windows-ws.exe sync --username YOUR_STEAM_LOGIN --qr --auto --matches 5000 --timeout 45m --page-delay 2s --db .\data\ledger.sqlite
```

Avoid repeatedly fetching full history: the Game Coordinator may throttle history requests, sometimes even affecting the in-game history screen temporarily. If a page unexpectedly returns zero records or the in-game history becomes blank, stop syncing and try again later. The upstream API is undocumented, old party MMR is filtered before August 2019, and Valve may not return rating fields for every match. No claim is made that all historical ratings can be recovered.

## Build provenance

The setup downloads source directly from the author's public repository, rather than bundling its contents. The upstream project's own rights and attribution remain separate. Nothing in this repo changes your Steam account or the Dota client.
