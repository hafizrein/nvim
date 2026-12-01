-- Claude Code (Forge) CLI, in a terminal split — the same shape as <leader>ag
-- and <leader>ao, WITHOUT an IDE/file-tracking bridge.
--
-- Deliberately no `coder/claudecode.nvim` or cursor/active-file tracker:
-- Hafiz asked (2026-12-01) NOT to auto-inject the active file/selection into
-- Claude's context because it burns tokens every turn. Just run the native
-- `claude` TUI beside the code and toggle it with `<leader>ac`.
--
-- `count = 4` gives this its own Snacks terminal instance (`1` = <leader>ft,
-- `2` = <leader>fv, `3` = <leader>ag). Terminals are cached by
-- cmd/cwd/env/count, so without a distinct count this would collide with
-- the other panes.
--
-- Cwd must be stable, same trap as <leader>fv and <leader>ag: snacks caches
-- on cwd, and `LazyVim.root()` resolves from the *focused* buffer — which is
-- the terminal once open. Left to `LazyVim.root()`, the cache key changes on
-- the second press and spawns a second `claude` instead of toggling shut.
local function root_for_claude()
  local cur = vim.api.nvim_get_current_buf()
  if vim.bo[cur].filetype ~= "snacks_terminal" then
    return LazyVim.root()
  end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if buf ~= cur and vim.bo[buf].buftype == "" and vim.bo[buf].filetype ~= "snacks_terminal" then
      return LazyVim.root({ buf = buf })
    end
  end
  return LazyVim.root({ buf = cur })
end

return {
  "folke/snacks.nvim",
  optional = true,
  keys = {
    {
      "<leader>ac",
      function()
        -- Pass a table `{ claude }` (argv verbatim) so spaces in a fallback
        -- path are never split by snacks' string parser.
        local claude = vim.fn.exepath("claude")
        if claude == "" then
          local home = vim.env.USERPROFILE or vim.env.HOME or ""
          local bin = vim.fn.has("win32") == 1 and "claude.exe" or "claude"
          claude = vim.fs.joinpath(home, ".local", "bin", bin)
        end
        Snacks.terminal.toggle({ claude }, {
          count = 4,
          cwd = root_for_claude(),
          win = { position = "right", width = 0.4 },
        })
      end,
      desc = "Toggle Claude Code (Forge)",
      mode = { "n", "v" },
    },
  },
}
