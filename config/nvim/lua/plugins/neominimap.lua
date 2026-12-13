return {
    "Isrothy/neominimap.nvim",
    version = "v3.x.x",
    lazy = false,
    dependencies = { "lewis6991/gitsigns.nvim" },
    keys = {
        { "<leader>mm", "<cmd>Neominimap Toggle<cr>", desc = "Toggle minimap" },
        { "<leader>mf", "<cmd>Neominimap ToggleFocus<cr>", desc = "Focus / leave minimap" },
    },
    init = function()
        vim.g.neominimap = {
            auto_enable = true,
            layout = "split",
            git = { enabled = true, mode = "sign" },
            diagnostic = {
                enabled = true,
                mode = "line",
                priority = { ERROR = 100, WARN = 90, INFO = 80, HINT = 70 },
            },
            -- Split layouts create one minimap per tab, so filter the tab too.
            tab_filter = function(tabid)
                local has_file = false
                for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tabid)) do
                    local buf = vim.api.nvim_win_get_buf(win)
                    if vim.bo[buf].filetype == "snacks_dashboard" then
                        return false
                    end
                    if vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) ~= "" then
                        has_file = true
                    end
                end
                return has_file
            end,
            split = {
                direction = "botright",
                minimap_width = 16,
                fix_width = true,
                close_if_last_window = true,
            },
            exclude_filetypes = {
                "help", "bigfile", "snacks_dashboard", "lazy", "mason",
                "neo-tree", "oil", "coq-goals", "coq-infos",
            },
        }
        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("MinimapDashboard", { clear = true }),
            pattern = "snacks_dashboard",
            callback = function()
                vim.schedule(function()
                    if vim.fn.exists(":Neominimap") == 2 then
                        vim.cmd("Neominimap TabRefresh")
                    end
                end)
            end,
        })
    end,
}
