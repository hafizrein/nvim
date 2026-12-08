-- Statusline: flat blocks with no separators.
--
-- Separators: lualine defaults to `section_separators = { left = "", right = "" }`
-- and `component_separators = { left = "", right = "" }` (lualine/config.lua),
-- i.e. every section ends in a U+E0B0 / U+E0B2 powerline wedge. Clearing both is
-- the whole "clean square" change: the edge becomes a hard colour step, no glyph
-- to render, so it does not depend on the installed nerd-font build.
--
-- Colours: `theme = "auto"` (LazyVim's setting) already resolves to lualine's
-- bundled `lua/lualine/themes/everforest.lua`, because with `colors_name =
-- "everforest"` the auto theme loader tries `load_theme("everforest")` first and
-- only falls back to generating one from highlight groups if that fails. That
-- bundled theme is the right one and is left alone:
--
--   normal.a = #a7c080 green  (bg0 #323d43)   <- Everforest's signature green
--   insert.a = #d8caac fg
--   visual.a = #e68183 red,  replace.a = #e39b7b orange,  command.a = #87c095 aqua
--   b/c      = #505a60 / #3c474d
--
-- An earlier revision of this file hand-rolled a palette instead (purple
-- #d699b6 NORMAL on #3d484d), which looked similar but was not Everforest's
-- scheme -- the mode block is green in the real theme.
--
-- The only thing added here is the right-hand clock block, drawn in the theme's
-- own `c` background so it reads as one more flat square.
local function everforest()
  local ok, theme = pcall(require, "lualine.themes.everforest")
  return ok and theme or nil
end

return {
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.options = opts.options or {}
      opts.options.section_separators = { left = "", right = "" }
      opts.options.component_separators = { left = "", right = "" }

      -- Keep `auto` so a colorscheme change still re-resolves; the bundled
      -- everforest theme is what it picks for this colorscheme anyway.
      opts.options.theme = "auto"

      local theme = everforest()
      local bg = theme and theme.normal.c.bg or nil
      local fg = theme and theme.normal.c.fg or nil

      opts.sections.lualine_z = {
        {
          function()
            return " " .. os.date("%R") .. " "
          end,
          color = bg and { fg = bg, bg = fg, gui = "bold" } or nil,
        },
      }

      -- Macro recording indicator. Without this there is NO visible sign that a
      -- recording is running: `cmdheight = 0` sends "recording @q" to noice (a
      -- transient float you can miss), and nothing else in the statusline
      -- mentions it. That matters because a stuck recording looks exactly like
      -- a broken leader key: which-key installs <Space> only as a per-buffer
      -- `nowait` trigger, and it deletes every trigger while
      -- `Util.in_macro()` is true (reg_recording() non-empty), so a bare <Space>
      -- falls back to the plain motion and the cursor just moves right. Measured
      -- on this machine with the accidental `qq` that starts recording in a
      -- normal buffer (q is unmapped outside the dashboard): <Space> goes from
      -- MAPPED to GONE and a bare <Space> moves col 0 -> 1; pressing q restores
      -- both. Recovery is `q`, which is why this indicator is worth a slot.
      -- Idempotent: LazyVim keeps this `opts` table across re-runs (ColorScheme
      -- and OptionSet background call lualine.setup() again), so a plain
      -- table.insert added a second copy of the component on every re-run --
      -- the recording banner rendered twice on one statusline.
      local marker = "__recording_indicator"
      local already = false
      for _, c in ipairs(opts.sections.lualine_x) do
        if type(c) == "table" and c[marker] then
          already = true
          break
        end
      end
      if not already then
        table.insert(opts.sections.lualine_x, 1, {
          [marker] = true,
          function()
            local reg = vim.fn.reg_recording()
            return reg == "" and "" or ("  recording @" .. reg .. " (q to stop) ")
          end,
          color = { fg = bg, bg = "#e68183", gui = "bold" }, -- everforest red (visual)
          padding = 0,
        })
      end
    end,
  },
}
