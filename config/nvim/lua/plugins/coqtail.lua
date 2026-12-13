return {
    "whonore/Coqtail",
    ft = "coq",
    init = function()
        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("RocqKeymaps", { clear = true }),
            pattern = "coq",
            callback = function(ev)
                local mappings = {
                    cc = { "RocqStart", "Rocq: start" },
                    cq = { "RocqStop", "Rocq: stop" },
                    cj = { "RocqNext", "Rocq: next sentence" },
                    ck = { "RocqUndo", "Rocq: undo sentence" },
                    cl = { "RocqToLine", "Rocq: check to cursor" },
                    cr = { "RocqRestorePanels", "Rocq: restore panels" },
                }
                for keys, mapping in pairs(mappings) do
                    vim.keymap.set("n", "<leader>" .. keys, "<Plug>" .. mapping[1]:gsub("^Rocq", "Coq"), {
                        buffer = ev.buf,
                        silent = true,
                        desc = mapping[2],
                    })
                end

                -- Wait until Coqtail's ftplugin has registered its commands.
                vim.schedule(function()
                    if vim.api.nvim_buf_is_valid(ev.buf) and vim.bo[ev.buf].filetype == "coq" then
                        vim.api.nvim_buf_call(ev.buf, function()
                            vim.cmd("RocqStart")
                        end)
                    end
                end)
            end,
        })
    end,
}
