return {
    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            { "mason-org/mason.nvim", opts = {} },
            {
                "mason-org/mason-lspconfig.nvim",
                dependencies = { "mason-org/mason.nvim" },
                opts = {
                    ensure_installed = { "lua_ls", "rust_analyzer", "glsl_analyzer", "clangd" },
                    -- Enable servers below after their settings are configured.
                    automatic_enable = false,
                },
            },
        },
        config = function()
            --------------------------------------------------
            -- Diagnostics
            --------------------------------------------------
            local signs = {
                Error = " ",
                Warn  = " ",
                Hint  = "󰠠 ",
                Info  = " ",
            }

            local sign_text = {}
            for severity, icon in pairs(signs) do
                sign_text[vim.diagnostic.severity[severity:upper()]] = icon
            end

            vim.diagnostic.config({
                virtual_text = true,
                signs = { text = sign_text },
                underline = true,
                update_in_insert = false,
                severity_sort = true,
            })

            --------------------------------------------------
            -- LspAttach (Keymaps + Format)
            --------------------------------------------------
            local format_group = vim.api.nvim_create_augroup("LspFormatOnSave", { clear = true })
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
                callback = function(ev)
                    local opts = { buffer = ev.buf }

                    -- Navigation
                    vim.keymap.set("n", "gd", vim.lsp.buf.definition, vim.tbl_extend("force", opts, { desc = "Go to definition" }))
                    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, vim.tbl_extend("force", opts, { desc = "Go to declaration" }))
                    vim.keymap.set("n", "gr", vim.lsp.buf.references, vim.tbl_extend("force", opts, { desc = "Find references" }))
                    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, vim.tbl_extend("force", opts, { desc = "Go to implementation" }))
                    vim.keymap.set("n", "K", vim.lsp.buf.hover, vim.tbl_extend("force", opts, { desc = "Show documentation" }))

                    vim.keymap.set("n", "<leader>ce", vim.diagnostic.open_float,
                        vim.tbl_extend("force", opts, { desc = "Show line diagnostics" }))
                    vim.keymap.set("n", "<leader>cd", vim.diagnostic.setloclist,
                        vim.tbl_extend("force", opts, { desc = "List buffer diagnostics" }))

                    -- Actions
                    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, vim.tbl_extend("force", opts, { desc = "Rename symbol" }))
                    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, vim.tbl_extend("force", opts, { desc = "Code action" }))

                    -- Signature Help (IN Funktionen)
                    vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, vim.tbl_extend("force", opts, { desc = "Show signature help" }))

                    -- Format on save (nur wenn unterstützt)
                    local client = vim.lsp.get_client_by_id(ev.data.client_id)
                    if client and client:supports_method("textDocument/inlayHint") then
                        vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
                    end

                    if client and client:supports_method("textDocument/formatting") then
                        vim.api.nvim_clear_autocmds({ group = format_group, buffer = ev.buf })
                        vim.api.nvim_create_autocmd("BufWritePre", {
                            group = format_group,
                            buffer = ev.buf,
                            callback = function()
                                if vim.lsp.get_client_by_id(client.id) then
                                    vim.lsp.buf.format({ bufnr = ev.buf, id = client.id, timeout_ms = 1000 })
                                end
                            end,
                        })
                    end
                end,
            })

            --------------------------------------------------
            -- Capabilities (für nvim-cmp)
            --------------------------------------------------
            local capabilities = require("cmp_nvim_lsp").default_capabilities()

            --------------------------------------------------
            -- Server Setup
            --------------------------------------------------

            -- Lua
            vim.lsp.config("lua_ls", {
                capabilities = capabilities,
                settings = {
                    Lua = {
                        diagnostics = { globals = { "vim" } },
                        workspace = { checkThirdParty = false },
                        telemetry = { enable = false },
                    },
                },
            })

            -- TypeScript / JavaScript
            vim.lsp.config("ts_ls", {
                capabilities = capabilities,
                settings = {
                    typescript = {
                        inlayHints = {
                            includeInlayParameterNameHints = 'all',
                            includeInlayFunctionParameterTypeHints = true,
                            includeInlayVariableTypeHints = true,
                        },
                    },
                    javascript = {
                        inlayHints = {
                            includeInlayParameterNameHints = 'all',
                            includeInlayFunctionParameterTypeHints = true,
                            includeInlayVariableTypeHints = true,
                        },
                    },
                },
            })

            vim.lsp.config("glsl_analyzer", {
                capabilities = capabilities,
            })

            vim.lsp.config("rust_analyzer", {
                capabilities = capabilities,
                settings = {
                    ["rust-analyzer"] = {
                        diagnostics = {
                            disabled = { "inactive_code" },
                        },
                        cargo = {
                            allFeatures = true
                        },
                        check = {
                            command = "clippy",
                            extraArgs = {
                                "--no-deps"
                            }
                        },
                        checkOnSave = true
                    }
                }
            })

            vim.lsp.config("clangd", { capabilities = capabilities })

            vim.lsp.enable("lua_ls")
            vim.lsp.enable("ts_ls")
            vim.lsp.enable("glsl_analyzer")
            vim.lsp.enable("clangd")
            vim.lsp.enable("rust_analyzer")
        end,
    }

}
