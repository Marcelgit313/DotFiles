-- Read source highlights directly to avoid context.vim caching unfinished lookups.
local function source_highlight(winid, row, col)
    local buf = vim.api.nvim_win_get_buf(winid)
    local pos = vim.inspect_pos(buf, row - 1, col, { extmarks = false })
    local group = "Normal"
    local priority = -1

    for _, item in ipairs(pos.syntax) do
        group = item.hl_group
    end

    for _, item in ipairs(pos.treesitter) do
        if not item.capture:match("^_")
            and item.capture ~= "spell"
            and item.capture ~= "conceal"
            and (item.priority or 100) >= priority
        then
            group = item.hl_group
            priority = item.priority or 100
        end
    end

    for _, item in ipairs(pos.semantic_tokens) do
        local name = item.opts.hl_group
        local hl = vim.api.nvim_get_hl(0, { name = name, link = false, create = false })
        if next(hl) and (item.opts.priority or 125) >= priority then
            group = name
            priority = item.opts.priority or 125
        end
    end

    return group
end

return {
    "wellle/context.vim",
    event = "VeryLazy",
    init = function()
        vim.g.context_max_height = 3
        vim.g.context_max_per_indent = 1
        vim.g.context_max_join_parts = 2
        vim.g.context_highlight_border = "<hide>"
        vim.g.context_highlight_tag = "<hide>"
        vim.g.context_highlight_normal = "Normal"
        vim.g.context_buftype_blacklist = { "nofile", "prompt", "terminal", "help", "quickfix" }
    end,
    config = function()
        require("context.highlight").nvim_hlgroup = source_highlight

        -- context.vim disables itself when loaded after VimEnter.
        vim.cmd.ContextEnable()
    end,
}
