-- Copper Dusk, built on Tokyo Night with the shared Kitty palette.
return {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
        -- Read Kitty's Copper Dusk palette on startup; keep warm fallbacks.
        local p = {
            background = "#1a120b", foreground = "#ede0d4",
            inactive_tab_background = "#2c1e13", inactive_tab_foreground = "#b5a496",
            active_border_color = "#e29578", selection_background = "#ddb892",
            color0 = "#1a120b", color1 = "#c97a7a", color2 = "#a3b19b",
            color3 = "#ddb892", color4 = "#8da9c4", color5 = "#bca0bc",
            color6 = "#94b0a1", color7 = "#ede0d4", color8 = "#4a3728",
            color9 = "#db9393", color12 = "#a3bcd6",
        }
        local path = vim.fn.expand("~/.config/kitty/themes/copper-dusk.conf")
        if vim.fn.filereadable(path) == 1 then
            for _, line in ipairs(vim.fn.readfile(path)) do
                local key, value = line:match("^%s*([%w_]+)%s+(#%x%x%x%x%x%x)")
                if key then p[key] = value end
            end
        end

        require("tokyonight").setup({
            style = "night",
            cache = false,
            on_colors = function(c)
                local blend = require("tokyonight.util").blend
                local overrides = {
                    bg = p.background, bg_dark = p.background, bg_dark1 = p.background,
                    bg_highlight = p.inactive_tab_background,
                    bg_popup = p.inactive_tab_background, bg_float = p.inactive_tab_background,
                    bg_sidebar = p.background, bg_statusline = p.inactive_tab_background,
                    fg = p.foreground, fg_dark = p.inactive_tab_foreground,
                    fg_gutter = p.color8, fg_sidebar = p.inactive_tab_foreground,
                    fg_float = p.foreground, black = p.background, terminal_black = p.color8,
                    comment = blend(p.foreground, 0.5, p.background),
                    dark5 = p.inactive_tab_foreground,
                    blue = p.color4, blue0 = p.active_border_color, blue1 = p.color6,
                    blue2 = p.color12, blue5 = p.color6, blue6 = p.color12, blue7 = p.color4,
                    cyan = p.color6, teal = p.color6, green = p.color2,
                    green1 = p.color2, green2 = p.color6, yellow = p.color3,
                    orange = p.active_border_color, magenta = p.color5,
                    magenta2 = p.color5, purple = p.color5, red = p.color1, red1 = p.color9,
                    border = p.color8, border_highlight = p.active_border_color,
                    bg_visual = blend(p.selection_background, 0.22, p.background),
                    bg_search = p.selection_background,
                }
                for key, value in pairs(overrides) do c[key] = value end
                c.dark3 = c.comment
                c.error, c.warning, c.info, c.hint = c.red1, c.yellow, c.blue, c.teal
                c.todo = p.active_border_color
                c.git = { add = c.green, change = c.blue, delete = c.red, ignore = c.comment }
                c.diff = {
                    add = blend(c.green, 0.15, c.bg), delete = blend(c.red, 0.15, c.bg),
                    change = blend(c.blue, 0.15, c.bg), text = blend(c.blue, 0.3, c.bg),
                }
                c.rainbow = { c.blue, c.yellow, c.green, c.teal, c.magenta, c.orange, c.red }
                local names = { "black", "red", "green", "yellow", "blue", "magenta", "cyan", "white" }
                for i, name in ipairs(names) do
                    c.terminal[name] = p["color" .. (i - 1)]
                    c.terminal[name .. "_bright"] = p["color" .. (i + 7)] or c.terminal[name]
                end
            end,
            on_highlights = function(hl, c)
                local blend = require("tokyonight.util").blend
                -- Keep Rust type categories distinct, including standard-library types.
                hl["@type.rust"] = { fg = c.blue }
                hl["@type.builtin.rust"] = { fg = c.cyan }
                hl["@type.definition.rust"] = { fg = c.blue }
                local rust_types = {
                    type = c.blue,
                    struct = c.blue,
                    enum = c.magenta,
                    enumMember = c.magenta,
                    interface = c.orange,
                    typeAlias = c.blue,
                    typeParameter = c.yellow,
                    builtinType = c.cyan,
                    selfTypeKeyword = c.blue,
                }
                for token, color in pairs(rust_types) do
                    hl["@lsp.type." .. token .. ".rust"] = { fg = color }
                    hl["@lsp.typemod." .. token .. ".defaultLibrary.rust"] = { fg = color }
                end
                -- Background-only highlights preserve proof syntax colors.
                hl.CoqtailChecked = { bg = blend(c.green, 0.16, c.bg) }
                hl.CoqtailSent = { bg = blend(c.yellow, 0.20, c.bg) }
                hl.CoqtailError = {
                    bg = blend(c.red, 0.22, c.bg),
                    sp = c.red1,
                    undercurl = true,
                }
            end,
        })
        vim.cmd.colorscheme("tokyonight")
    end,
}
