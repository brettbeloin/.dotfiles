-- Language servers, formatters, linters and debug adapters come from pacman
-- and the AUR (see ~/dev-tools-install.sh), not Mason. Mason stays available
-- as a last resort for something with no system package: install it by hand
-- with :MasonInstall <name>. Nothing is installed automatically.
require("mason").setup({
    -- system binaries win over anything Mason has installed
    PATH = "append",
})

require("mason-lspconfig").setup({
    ensure_installed = {},
    -- lsp.lua starts each server itself, so mason-lspconfig enables nothing.
    automatic_enable = false,
})
