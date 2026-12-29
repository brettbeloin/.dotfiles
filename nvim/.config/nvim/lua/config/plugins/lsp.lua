local capabilities = require("cmp_nvim_lsp").default_capabilities()
capabilities.textDocument.completion.completionItem.snippetSupport = true
local lsp = vim.lsp

-- For Neovim 0.11+
lsp.enable('bashls')

-- Configure to include zsh files
lsp.config('bashls', {
    filetypes = { 'sh', 'bash', 'zsh' },
    settings = {
        bashIde = {
            -- Ensure shellcheck runs with zsh compatibility if needed
            shellcheckArgs = { '--shell=zsh' }
        }
    }
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "make",
    callback = function()
        vim.lsp.start({
            name = "makefile-lsp",
            cmd = { "makefile-lsp" },
        })
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "python",
    callback = function()
        vim.lsp.start({
            name = "pyright",
            cmd = { "pyright-langserver", "--stdio" },
            root_dir = vim.fs.root(0, { "pyproject.toml", "setup.py", ".git" }),
            capabilities = capabilities,
        })
    end,
})

-- Neovim detects compose files as plain yaml; give them a compound filetype
-- so the docker language server can attach while yaml syntax still applies
vim.filetype.add({
    filename = {
        ["docker-compose.yaml"] = "yaml.docker-compose",
        ["docker-compose.yml"] = "yaml.docker-compose",
        ["compose.yaml"] = "yaml.docker-compose",
        ["compose.yml"] = "yaml.docker-compose",
    },
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = { "dockerfile", "yaml.docker-compose" },
    callback = function()
        vim.lsp.start({
            name = "docker-language-server",
            cmd = { "docker-language-server", "start", "--stdio" },
            root_dir = vim.fs.root(0, { "Dockerfile", "docker-compose.yaml", "docker-compose.yml",
                "compose.yaml", "compose.yml", ".git" }) or vim.fn.getcwd(),
            capabilities = capabilities,
        })
    end,
})

lsp.config.lua_ls = {
    cmd = { "lua-language-server" },
    filetypes = { "lua" },
    root_markers = { { '.luarc.json', '.luarc.jsonc' }, '.git' },
    settings = {
        Lua = {
            runtime = {
                version = 'LuaJIT',
            },
            diagnostics = {
                -- Get the language server to recognize the `vim` global
                globals = { 'vim' },
            },
            workspace = {
                -- Make the server aware of Neovim runtime files
                library = vim.api.nvim_get_runtime_file("", true),
                checkThirdParty = false,
            },
        }
    }
}

vim.api.nvim_create_autocmd("FileType", {
    pattern = "lua",
    callback = function()
        vim.lsp.start({
            name = "lua_ls",
            cmd = { "lua-language-server" },
            root_dir = vim.fn.getcwd(),
            capabilities = capabilities,
            settings = lua_ls_settings,
        })
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "java",
    callback = function()
        vim.lsp.start({
            name = "jdtls",
            cmd = { "jdtls" },
            root_dir = vim.fs.root(0, { "pom.xml", "build.gradle", ".git" }),
            capabilities = capabilities,
        })
    end,
})


vim.api.nvim_create_autocmd("FileType", {
    pattern = "cmake",
    callback = function()
        vim.lsp.start({
            name = "neocmakelsp",
            cmd = { "neocmakelsp", "stdio" },
            root_dir = vim.fn.getcwd(),
            capabilities = capabilities,
        })
    end,
})

lsp.config.clangd = {
    cmd = { "clangd" },
    filetypes = { "c", "cpp", "objc", "objcpp" },
    root_markers = { ".git", "compile_commands.json", "compile_flags.txt" },
}

vim.api.nvim_create_autocmd("FileType", {
    pattern = { "c", "cpp" },
    callback = function()
        vim.lsp.start({
            name = "clangd",
            cmd = { "clangd",
                "--query-driver=/usr/bin/cc",
            },
            -- root_dir = vim.fn.getcwd(),
            root_dir = vim.fs.root(0, { "compile_commands.json", ".git" }),
            capabilities = capabilities,
        })
    end,
})

lsp.config.gopls = {
    cmd = { "gopls" },
    filetypes = { "go", "gomod", "gowork", "gotmpl" },
    root_markers = { "go.mod", ".git" },
    settings = {
        gopls = {
            analyses = {
                unusedparams = true,
            },
            staticcheck = true,
        },
    },
}

vim.api.nvim_create_autocmd("FileType", {
    pattern = "go",
    callback = function()
        vim.lsp.start({
            name = "gopls",
            cmd = { "gopls" },
            root_dir = vim.fn.getcwd(),
            capabilities = capabilities,
        })
    end,
})

lsp.config.rust_analyzer = {
    cmd = { "rust-analyzer" },
    filetypes = { "rust" },
    root_markers = { "Cargo.toml", ".git" },
    settings = {
        ["rust-analyzer"] = {
            cargo = {
                allFeatures = true,
            },
            checkOnSave = {
                command = "clippy",
            },
        },
    },
}

vim.api.nvim_create_autocmd("FileType", {
    pattern = "rust",
    callback = function()
        vim.lsp.start({
            name = "rust_analyzer",
            cmd = { "rust-analyzer" },
            root_dir = vim.fn.getcwd(),
            capabilities = capabilities,
        })
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "cs",
    callback = function()
        vim.lsp.start({
            name = "csharp_ls",
            cmd = { "csharp-ls" },
            root_dir = vim.fs.root(0, function(name)
                return name:match("%.sln$") ~= nil or name:match("%.csproj$") ~= nil
            end) or vim.fs.root(0, ".git"),
            capabilities = capabilities,
        })
    end,
})

-- Web servers use nvim-lspconfig's bundled configs (root detection, eslint's
-- fix-all/config-detection handlers, etc.) via vim.lsp.enable rather than a
-- hand-rolled vim.lsp.start, since those defaults are non-trivial.
lsp.config("html", { capabilities = capabilities })
lsp.config("cssls", { capabilities = capabilities })
lsp.config("ts_ls", {
    capabilities = capabilities,
    settings = {
        -- type check plain .js files that have no jsconfig/tsconfig
        implicitProjectConfiguration = { checkJs = true },
    },
})
lsp.config("emmet_language_server", { capabilities = capabilities })
lsp.config("eslint", {
    capabilities = capabilities,
    settings = {
        -- show eslint "warn" rules as warnings rather than errors
        rulesCustomizations = { { rule = "*", severity = "downgrade" } },
    },
})
lsp.enable({ "html", "cssls", "ts_ls", "eslint", "emmet_language_server" })

vim.api.nvim_create_autocmd("FileType", {
    pattern = "*",
    callback = function(args)
        if vim.bo[args.buf].buftype ~= "" then return end
        local root = vim.fs.root(0, ".git")
        if not root then return end
        vim.lsp.start({
            name = "semgrep",
            cmd = { "semgrep", "lsp" },
            root_dir = root,
            capabilities = capabilities,
            -- semgrep's LSP crashes on init unless `scan` is a populated object
            init_options = {
                scan = {
                    configuration = { "auto" },
                    exclude = {},
                    include = {},
                    jobs = 1,
                    maxMemory = 0,
                    maxTargetBytes = 0,
                    onlyGitDirty = false,
                    pro_intrafile = false,
                    ci = false,
                },
                trace = { server = "off" },
                metrics = { enabled = false },
            },
        })
    end,
})

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local opts = { buffer = args.buf }

        vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
        vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
        vim.keymap.set("n", "<leader>vws", vim.lsp.buf.workspace_symbol, opts)
        vim.keymap.set("n", "<leader>vd", vim.diagnostic.open_float, opts)
        vim.keymap.set("n", "[d", vim.diagnostic.goto_next, opts)
        vim.keymap.set("n", "]d", vim.diagnostic.goto_prev, opts)
        vim.keymap.set("n", "<leader>vca", vim.lsp.buf.code_action, opts)
        vim.keymap.set("n", "<leader>vrr", vim.lsp.buf.references, opts)
        vim.keymap.set("n", "<leader>vrn", vim.lsp.buf.rename, opts)
        vim.keymap.set("i", "<C-h>", vim.lsp.buf.signature_help, opts)
    end,
})

vim.api.nvim_exec_autocmds("FileType", { pattern = vim.bo.filetype })
