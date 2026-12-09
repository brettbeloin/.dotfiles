-- indent-blankline.nvim + indent-rainbowline.nvim
-- Rainbow-tinted indent levels (like VS Code's indent-rainbow), with the
-- current scope highlighted via treesitter.

local opts = {
    indent = {
        char = "│",
        tab_char = "│",
    },
    scope = {
        enabled = true,
        show_start = false,
        show_end = false,
    },
    exclude = {
        filetypes = {
            -- brace languages: indentation isn't meaningful, skip the guides
            "c",
            "cpp",
            "go",
            "java",
            "cs",
            "js",
            "jsx",
            "ts",
            "tsx",
            -- non-code / UI buffers
            "help",
            "oil",
            "NvimTree",
            "Neogit",
            "NeogitStatus",
            "NeogitCommitView",
            "TelescopePrompt",
            "TelescopeResults",
            "noice",
            "notify",
            "mason",
            "dapui_scopes",
            "dapui_breakpoints",
            "dapui_stacks",
            "dapui_watches",
            "dap-repl",
            "checkhealth",
            "man",
            "lspinfo",
            "gitcommit",
            "",
        },
        buftypes = { "terminal", "nofile", "quickfix", "prompt" },
    },
}

require("ibl").setup(require("indent-rainbowline").make_opts(opts, {
    -- How strongly the rainbow tints the background (0 = invisible, 1 = opaque)
    color_transparency = 0.10,
    -- Everforest accent colors: yellow, green, aqua, blue, purple
    colors = { 0xdbbc7f, 0xa7c080, 0x83c092, 0x7fbbb3, 0xd699b6 },
}))
