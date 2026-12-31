-- clang-format deletes a trailing "\" that has no line after it to continue
-- onto, so don't format on save while a macro is still being written.
local function has_unfinished_macro(bufnr)
    local ft = vim.bo[bufnr].filetype
    if ft ~= "c" and ft ~= "cpp" then
        return false
    end
    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
    for i, line in ipairs(lines) do
        if line:match("\\%s*$") and not (lines[i + 1] or ""):match("%S") then
            return true
        end
    end
    return false
end

require("conform").setup({
    formatters_by_ft = {
        c               = { "clang_format" },
        cpp             = { "clang_format" },
        go              = { "goimports" },
        python          = { "blue" },
        java            = { "palantir-java-format" },
        cs              = { "csharpier" },
        html            = { "prettierd", "prettier", stop_after_first = true },
        css             = { "prettierd", "prettier", stop_after_first = true },
        scss            = { "prettierd", "prettier", stop_after_first = true },
        javascript      = { "prettierd", "prettier", stop_after_first = true },
        javascriptreact = { "prettierd", "prettier", stop_after_first = true },
        typescript      = { "prettierd", "prettier", stop_after_first = true },
        typescriptreact = { "prettierd", "prettier", stop_after_first = true },
        dockerfile      = { "dockerfmt" },
        sh              = { "shfmt" },
        bash            = { "shfmt" },
        zsh             = { "shfmt" },
    },
    format_on_save = function(bufnr)
        if has_unfinished_macro(bufnr) then
            return
        end
        return { timeout_ms = 500, lsp_fallback = true }
    end,
})

vim.keymap.set("n", "<leader>f", function()
    require("conform").format({ async = true, lsp_fallback = true })
end, { desc = "Format file" })
