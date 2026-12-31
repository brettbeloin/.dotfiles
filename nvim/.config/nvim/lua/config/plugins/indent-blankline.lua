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

-- indent-rainbowline blends its tints into Normal's background, and falls back
-- to black when that is unset (transparent background). So blend the tints here
-- against the terminal's background, and hand the plugin finished colors.
local base_bg = 0x292c33 -- kitty background (kitty/current-theme.conf)
local tint = 0.10 -- how strong the rainbow is (0 = invisible, 1 = opaque)

local function blend(color)
    local result = 0
    for _, shift in ipairs({ 16, 8, 0 }) do
        local fg = bit.band(bit.rshift(color, shift), 0xff)
        local bg = bit.band(bit.rshift(base_bg, shift), 0xff)
        result = result * 256 + math.floor(fg * tint + bg * (1 - tint) + 0.5)
    end
    return result
end

require("ibl").setup(require("indent-rainbowline").make_opts(opts, {
    color_transparency = 1, -- already blended above
    -- Everforest accent colors: yellow, green, aqua, blue, purple
    colors = vim.tbl_map(blend, { 0xdbbc7f, 0xa7c080, 0x83c092, 0x7fbbb3, 0xd699b6 }),
}))
