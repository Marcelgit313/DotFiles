return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
        delay = 300,
        spec = {
            { "<leader>c", group = "Code / Rocq" },
            { "<leader>t", group = "Terminal" },
            { "<leader>r", group = "Rename" },
            { "<leader>m", group = "Minimap" },
            { "<leader>g", group = "Git" },
            { "<leader>f", group = "Find" },
            { "<leader>x", group = "Quickfix / location lists" },
            { "<C-\\>", desc = "Toggle terminal", mode = { "n", "i", "t" } },
            -- Completion and escape plugins manage these mappings themselves.
            { "<C-Space>", desc = "Show completions", mode = "i" },
            { "<C-y>", desc = "Accept completion", mode = "i" },
            { "<Tab>", desc = "Next completion", mode = "i" },
            { "<S-Tab>", desc = "Previous completion", mode = "i" },
            { "jk", desc = "Exit insert mode", mode = "i" },
            { "jj", desc = "Exit insert mode", mode = "i" },
        },
    },
    keys = {
        {
            "<leader>?",
            function()
                require("which-key").show({ global = true })
            end,
            desc = "Show all keymaps",
        },
    },
}
