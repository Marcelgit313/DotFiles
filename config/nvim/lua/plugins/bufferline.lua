return {
    'akinsho/bufferline.nvim',
    version = "*",
    dependencies = 'nvim-tree/nvim-web-devicons',
    config = function()
        require("bufferline").setup({
            options = {
                close_command = ":Wbd %d",
                diagnostics = "nvim_lsp",
                diagnostics_update_on_event = true,
                diagnostics_indicator = function(count, level)
                    local icon = level:match("error") and " " or " "
                    return " " .. icon .. count
                end,
                indicator = {
                    icon = '▎',
                    style = 'underline',
                },
                separator_style = "slope",
            },

        })

        vim.keymap.set("n", "<Tab>", ":BufferLineCycleNext<CR>", { desc = "Next buffer" })
        vim.keymap.set("n", "<S-Tab>", ":BufferLineCyclePrev<CR>", { desc = "Previous buffer" })
        vim.keymap.set("n", "<leader>q", ":bd<CR>", { desc = "Close buffer" })
        vim.keymap.set("n", "<leader>Q", ":BufferLineCloseOthers<CR>", { desc = "Close other buffers" })
    end
}
