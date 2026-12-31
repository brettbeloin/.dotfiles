require("config.editor.options")
require("config.editor.keymaps")

require("plugins.pack")
require("config.plugins.oil")

-- Setup plugins after pack loads them
vim.schedule(function()
    -- editor
    require("config.editor.diagnostics")
    require("config.editor.terminal")
    require("config.editor.build")
    require("config.editor.fold")
    require("config.editor.colorTheme")
    -- plugins
    require("config.plugins.harpoon")
    require("config.plugins.telescope")
    require("config.plugins.treesitter")
    require("config.plugins.mason")
    require("config.plugins.lsp")
    require("config.plugins.cmp")
    require("config.plugins.which-key")
    require("config.plugins.gitsigns")
    require("config.plugins.neogit")
    require("config.plugins.copilot")
    require("config.plugins.nvim-tree")
    require("config.plugins.dap")
    require("config.plugins.noice")
    require("config.plugins.indent-blankline")
    -- integrations
    require("config.integrations.conform")
    require("config.integrations.lint")
    require("config.integrations.comment")
    require("config.integrations.comment_string")
    require("config.integrations.autopairs")
    -- Extra
    require("config.extras.whitespace")
end)
