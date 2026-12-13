return {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-buffer",
        "hrsh7th/cmp-path",
        "L3MON4D3/LuaSnip",
        "saadparwaiz1/cmp_luasnip",
        "onsails/lspkind.nvim",
    },
    config = function()
        local cmp = require("cmp")
        local lspkind = require("lspkind")
        local luasnip = require("luasnip")

        for key, direction in pairs({ ["<C-l>"] = 1, ["<C-h>"] = -1 }) do
            vim.keymap.set({ "i", "s" }, key, function()
                if luasnip.locally_jumpable(direction) then
                    return "<Cmd>lua require('luasnip').jump(" .. direction .. ")<CR>"
                end
                return key
            end, {
                expr = true,
                silent = true,
                desc = direction == 1 and "Next snippet placeholder" or "Previous snippet placeholder",
            })
        end

        cmp.setup({
            completion = {
                completeopt = "menu,menuone,noinsert",
            },

            experimental = {
                ghost_text = {
                    hl_group = "Comment", -- grauer Text
                },
            },

            formatting = {
                format = lspkind.cmp_format({
                    mode = "symbol_text",
                    maxwidth = 50,
                    ellipsis_char = "...",
                }),
            },

            snippet = {
                expand = function(args)
                    require("luasnip").lsp_expand(args.body)
                end,
            },

            mapping = cmp.mapping.preset.insert({
                ["<C-Space>"] = cmp.mapping.complete(),
                ["<C-y>"] = cmp.mapping.confirm({ select = true }),
                ["<Tab>"] = cmp.mapping.select_next_item(),
                ["<S-Tab>"] = cmp.mapping.select_prev_item(),
            }),

            sources = {
                { name = "nvim_lsp" },
                { name = "luasnip" },
                { name = "buffer" },
                { name = "path" },
            },
        })
    end
}
