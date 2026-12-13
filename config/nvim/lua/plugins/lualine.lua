return {
    'nvim-lualine/lualine.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons', 'lewis6991/gitsigns.nvim' },

    config = function()
        require('lualine').setup({
            sections = {
                lualine_a = { 'mode' },
                lualine_b = { {
                    'diff',
                    source = function()
                        local status = vim.b.gitsigns_status_dict
                        if status then
                            return {
                                added = status.added,
                                modified = status.changed,
                                removed = status.removed,
                            }
                        end
                    end,
                    colored = true,
                    diff_color = {
                        added = 'GitSignsAdd',
                        modified = 'GitSignsChange',
                        removed = 'GitSignsDelete',
                    },
                    symbols = { added = ' ', modified = ' ', removed = ' ' },
                } },
                lualine_c = { 'filename' },
                lualine_x = { 'diagnostics' },
                lualine_y = { 'branch' },
                lualine_z = { 'location', 'progress' }
            },
        })
    end
}
