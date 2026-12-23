# Timber for Calcite

Crouch and break the bottom log with an axe in survival. Timber queues the connected logs in one chop. Calcite processes up to 16 extra breaks per player per tick and applies protection checks, drops, enchantments and tool wear. Stand up to mine normally. Vanilla clients can join.

## Install

1. Download [Timber-0.1.0.calcite](https://github.com/nyxiereal/Timber/releases/download/v0.1.0/Timber-0.1.0.calcite). With the server stopped, save it as `plugins/timber.calcite`. Keep it packed.
2. Merge this section into `plugins/capabilities.toml` to allow player mining beyond normal reach.

```toml
[plugins.timber]
grant = ["mine_as_player", "mine_from_origin"]
```

3. Start Calcite with plugin API 1.19 and Wasmtime. On servers that require trusted plugins, include `timber` in `wasm-plugins`.

## Configure

Edit `plugins/timber/config.toml` and restart. The defaults are below.

```toml
enabled = true
require_axe = true
max_logs = 64
min_leaves = 3
max_leaves = 256
reserve_durability = 1
logs_per_food = 10
fast_decay = true
apple_percent = 1
```

Timber follows touching unstripped logs of the same species at or above the cut, including diagonal branches. It requires a rise of two blocks and at least three matching natural leaves touching the logs. The minimum leaf count has a floor of one. If the scan exceeds 16 blocks from the cut or the log cap of 1 to 128 including the first log, only the original block breaks. Touching trees and builds made of matching logs can join the same chop. Avoid crouching near log builds.

The durability reserve applies to extra breaks. Set it to zero for ordinary tool breakage. Timber charges one food point per ten harvested logs, using fractional saturation first and rounding any remaining cost up to whole food points. Set `logs_per_food` to zero to disable the charge. A single ordinary break carries no plugin charge.

Ten ticks after the batch settles, Timber asks Calcite to decay up to `max_leaves` unsupported leaves, clamped to 1 through 512. It follows face-connected leaves of the same species. Persistent and supported leaves stay in place. Leaf decay keeps natural drops and costs no hunger or durability. Each queued oak or dark oak leaf gets a separate golden apple roll from 0 to 100 percent. Timber spawns the bonus at that position only if it finds air or water there on the next tick. Disabling fast decay also disables bonus drops. Logging out cancels pending player tasks.

## Build and test

Keep [Calcite](https://github.com/ellipog/calcite) in a sibling directory named `calcite`. Tested with Calcite commit `4860795bf00f15ad09dc3aee64406211db4e3516` and Calx nightly 202612221955. Run `make` for the WASM or `make build/Timber-0.1.0.calcite` for the bundle. Override `SERVER` if the Calcite executable is outside `../calcite/build/server/calcite`.

With Calcite's test assets installed and `CALCITE_WASMTIME` pointing to its Wasmtime C library, run `make test`. The test uses an isolated server and a loopback client. It checks crouching, tools, canopy detection, saturation, wear, leaf decay, guaranteed apple drops, the log cap and durability reserve. Remove `build/rig` and `build/integration` after switching Calcite revisions to refresh the test server.
