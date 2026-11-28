# Provider cache

Until 2026-11-26 every provider rebuilt its entries each time the box opened. With 1,140 entries that took 15 to 19 ms, about one frame at 60 fps. Now a provider can name game events (`ns.provide(id, rank, build, events)`). Its entries stay between opens and rebuild only after one of those events fires.

- A cached entry must not hold state that changes without its events. Use a function for a live label or value: mounts (`Mount` or `Dismount`), pets (`Summon` or `Dismiss`) and the `Equipped` value of equipment sets read the game when the row shows.
- Panels, tracking and Legacy have no events. Their action depends on whether a window is open when the box opens (`inPanel`), so they rebuild on every open.
- A build that fails or drops an entry is not kept. An event the client does not know (`C_EventUtils.IsEventValid`) turns the cache off for that provider, with a log line.
- Kept entries also keep `norm`, the normalized name that `Match.lua` stores on them, so matching does less work after the first open.
- The `index` log line lists the providers that ran their build and their time, so `make log` shows what the cache saved.
