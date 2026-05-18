# Statusline Optimization Plan

Use this plan as a checklist. Tackle one section at a time, validate the behavior, then mark the item as complete.

## 1. Cache block modules instead of requiring on every render

- [x] Optimize block module loading

### Current behavior

`lua/statusline/blocks.lua` calls `pcall(require, 'statusline.blocks.' .. block_name)` every time a statusline block renders.

Even though Lua caches `require()` results, each statusline redraw still pays for:

- string concatenation for the module name
- `pcall()` overhead
- `require()` lookup overhead
- repeated nil/error handling

Because statusline expressions are evaluated frequently, this small overhead can add up.

### Proposed improvement

Cache block modules in a local table inside `blocks.lua`.

Expected behavior:

- First request for a block loads and stores it.
- Later requests return the cached module directly.
- Missing/broken blocks can also be cached as unavailable to avoid repeated failing `require()` calls.

### Completed change

`lua/statusline/blocks.lua` now keeps two local caches:

- `block_cache` stores successfully loaded block modules by block name.
- `missing` stores block names that failed to load.

This keeps the first lookup behavior the same while avoiding repeated `pcall(require, ...)` work on later renders.

### Target files

- `lua/statusline/blocks.lua`

### Validation

- Statusline still renders all existing blocks.
- Missing block names still fail safely and return an empty string.
- Existing tests for blocks still pass.

---

## 2. Avoid synchronous git commands during statusline redraw

- [ ] Optimize git branch lookup

### Current behavior

`lua/statusline/blocks/git_branch.lua` runs synchronous external commands:

- `git -C <dir> rev-parse --show-toplevel`
- `git -C <root> branch --show-current`

The results are cached for 5 seconds, which helps, but the first render and every cache refresh can block Neovim while Git runs.

This can be noticeable in:

- large repositories
- network-mounted directories
- repositories with slow Git status hooks/configuration
- frequent window/buffer changes

### Proposed improvement

Move Git refresh work out of the redraw path.

Possible approaches:

1. Keep the current cache, but refresh it from autocmds or timers instead of directly during rendering.
2. Use `vim.system()` asynchronously where available.
3. During render, return the last known cached branch immediately.
4. If no cached value exists yet, return an empty string and populate the cache in the background.

The key goal: statusline rendering should never wait for an external Git process.

### Target files

- `lua/statusline/blocks/git_branch.lua`
- possibly `lua/statusline/statusline.lua` if refresh autocmds are added

### Validation

- Branch still appears inside Git repositories.
- Branch disappears outside Git repositories.
- Changing buffers between different repositories updates the branch correctly.
- Opening Neovim in a slow or non-Git directory does not visibly pause the UI.

---

## 3. Cache diagnostics counts and update on diagnostic changes

- [ ] Optimize diagnostics rendering

### Current behavior

`lua/statusline/blocks/diagnostics.lua` calls `vim.diagnostic.get()` multiple times per render:

- once in `cond()` to check if diagnostics exist
- once per severity in `display()`

This means a statusline redraw can query diagnostics repeatedly for the same buffer.

For normal files this is likely fine, but in buffers with many diagnostics or frequent redraws it is unnecessary work.

### Proposed improvement

Cache diagnostic counts per buffer.

Expected behavior:

- Maintain a table keyed by buffer number.
- Update counts when diagnostics change, ideally using the `DiagnosticChanged` autocmd.
- During statusline render, only read the cached counts.
- Clear cache entries when buffers are deleted/wiped, if needed.

This makes rendering cheap and moves diagnostic counting to the moment diagnostics actually change.

### Decision

Diagnostics caching was tested and then reverted. The cache added extra invalidation complexity and increased the risk of stale statusline output.

For now, keep diagnostics uncached. If this area is optimized later, prefer a simpler approach that scans `vim.diagnostic.get(0)` once per render and counts severities locally, without persistent cache state or autocmd invalidation.

### Target files

- `lua/statusline/blocks/diagnostics.lua`
- possibly `lua/statusline/statusline.lua` if autocmd setup belongs there

### Validation

- Diagnostic counts update when LSP diagnostics change.
- Counts are buffer-local.
- Counts disappear when diagnostics are cleared.
- Existing diagnostics block tests still pass or are updated for the new cache behavior.

---

## 4. Reduce expensive search count calls

- [x] Optimize search count rendering

### Current behavior

`lua/statusline/blocks/search_count.lua` calls:

```lua
vim.fn.searchcount({ maxcount = 0 })
```

`maxcount = 0` asks Neovim to count all matches. This gives accurate totals, but it can be expensive in large files or with broad search patterns.

The block may call `searchcount()` in both `cond()` and `display()` during a render.

### Proposed improvement

Avoid full search counting unless it is actually useful.

Possible approaches:

1. Use a finite `maxcount` to cap worst-case work.
2. Cache the latest search count result for a short period.
3. Only refresh when the search register changes, cursor moves after a search, or search-related commands run.
4. Avoid calling `searchcount()` in both `cond()` and `display()` for the same render.

The ideal result is that search info remains helpful without making large-file redraws expensive.

### Completed change

`lua/statusline/blocks/search_count.lua` now centralizes search counting in a small helper that:

- uses a finite `maxcount` of `1000` instead of unbounded `maxcount = 0`
- caches the latest `searchcount()` result for a short `100ms` window
- keys the cache by search term, buffer, buffer change tick, and cursor position
- shares the same cached result between `cond()` and `display()` when they run during the same render cycle
- displays capped totals as `1000+` instead of showing a generic searching state

This keeps normal search count behavior accurate for typical files while bounding worst-case work in very large files or broad searches.

### Target files

- `lua/statusline/blocks/search_count.lua`

### Validation

- Search count still appears after a search.
- Search count still disappears after the timeout.
- No-match searches are still displayed correctly.
- Large files with broad searches do not cause noticeable redraw lag.
