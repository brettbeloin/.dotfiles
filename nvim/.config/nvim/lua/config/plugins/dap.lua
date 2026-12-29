local dap = require("dap")
local go_dap = require("dap-go")
local py_dap = require("dap-python")
local dapui = require("dapui")

dap.adapters.gdb = {
    id = "gdb",
    type = "executable",
    command = "gdb",
    args = { "-i", "dap" },
}
-- alias so project .vscode/launch.json files using the vscode-cpptools
-- adapter name ("cppdbg") resolve to our native gdb DAP adapter
dap.adapters.cppdbg = dap.adapters.gdb

local function find_in_dir(dir, depth)
    local handle = io.popen("find " ..
        vim.fn.shellescape(dir) .. " -maxdepth " .. depth .. " -type f -executable 2>/dev/null")
    if not handle then return {} end

    local results = {}
    for line in handle:lines() do
        table.insert(results, line)
    end
    handle:close()
    return results
end

-- Looks for a build executable in common Make output dirs first, then
-- falls back to plain g++/make-style output sitting in the project root
-- (e.g. `g++ main.cpp -o app`), so non-make projects work too.
local function find_build_executables()
    local make_dirs = { "bin", "build" }
    for _, dir in ipairs(make_dirs) do
        if vim.fn.isdirectory(dir) == 1 then
            local found = find_in_dir(dir, 2)
            if #found > 0 then return found end
        end
    end
    return find_in_dir(".", 1)
end

-- GDB silently rejects breakpoints (and the session looks like it just
-- dies) when the binary has no DWARF debug info, e.g. compiled without -g.
local function warn_if_missing_debug_info(path)
    local handle = io.popen("readelf -S " .. vim.fn.shellescape(path) .. " 2>/dev/null")
    if not handle then return end
    local output = handle:read("*a")
    handle:close()
    if output and not output:find("debug_info") then
        vim.notify(
            "dap: '" .. path .. "' has no debug info (compile with -g) - breakpoints will be rejected",
            vim.log.levels.WARN
        )
    end
end

local function pick_executable()
    local candidates = find_build_executables()
    local path
    if #candidates == 0 then
        path = vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
    elseif #candidates == 1 then
        path = candidates[1]
    else
        local co = coroutine.running()
        -- schedule_wrap matters: the default vim.ui.select (no picker
        -- plugin) resolves synchronously via vim.fn.inputlist, which would
        -- resume `co` before it has yielded below and leave it suspended
        -- forever with nothing to wake it back up.
        vim.ui.select(candidates, { prompt = "Select executable to debug:" }, vim.schedule_wrap(function(choice)
            coroutine.resume(co, choice)
        end))
        path = coroutine.yield()
    end
    if path and path ~= "" then
        warn_if_missing_debug_info(path)
    end
    return path
end

py_dap.setup("~/.virtualenvs/debugpy/bin/python")

go_dap.setup {
    -- Additional dap configurations can be added.
    -- dap_configurations accepts a list of tables where each entry
    -- represents a dap configuration. For more details do:
    -- :help dap-configuration
    dap_configurations = {
        {
            -- Must be "go" or it will be ignored by the plugin
            type = "go",
            name = "Attach remote",
            mode = "remote",
            request = "attach",
        },
    },
    -- delve configurations
    delve = {
        -- the path to the executable dlv which will be used for debugging.
        -- by default, this is the "dlv" executable on your PATH.
        path = "dlv",
        -- time to wait for delve to initialize the debug session.
        -- default to 20 seconds
        initialize_timeout_sec = 20,
        -- a string that defines the port to start delve debugger.
        -- default to string "${port}" which instructs nvim-dap
        -- to start the process in a random available port.
        -- if you set a port in your debug configuration, its value will be
        -- assigned dynamically.
        port = "${port}",
        -- additional args to pass to dlv
        args = {},
        -- the build flags that are passed to delve.
        -- defaults to empty string, but can be used to provide flags
        -- such as "-tags=unit" to make sure the test suite is
        -- compiled during debugging, for example.
        -- passing build flags using args is ineffective, as those are
        -- ignored by delve in dap mode.
        -- avaliable ui interactive function to prompt for arguments get_arguments
        build_flags = {},
        -- whether the dlv process to be created detached or not. there is
        -- an issue on delve versions < 1.24.0 for Windows where this needs to be
        -- set to false, otherwise the dlv server creation will fail.
        -- avaliable ui interactive function to prompt for build flags: get_build_flags
        detached = vim.fn.has("win32") == 0,
        -- the current working directory to run dlv from, if other than
        -- the current working directory.
        cwd = nil,
    },
    -- options related to running closest test
    tests = {
        -- enables verbosity when running the test.
        verbose = false,
    },
}

dap.configurations.cpp = {
    {
        name = "Launch",
        type = "gdb",
        request = "launch",
        program = pick_executable,
        cwd = "${workspaceFolder}",
        stopAtBeginningOfMainSubprogram = false,
    },
    {
        name = "Attach to process",
        type = "gdb",
        request = "attach",
        pid = function()
            return require("dap.utils").pick_process()
        end,
        cwd = "${workspaceFolder}",
    },
}

dap.configurations.c = dap.configurations.cpp

-- java-debug (AUR: java-debug) runs inside jdtls, so these commands go through
-- the jdtls client that lsp.lua starts
local function jdtls_command(bufnr, command, arguments)
    local client = vim.lsp.get_clients({ bufnr = bufnr, name = "jdtls" })[1]
    assert(client, "dap: jdtls is not attached to this buffer")
    local response, err = client:request_sync("workspace/executeCommand",
        { command = command, arguments = arguments }, 10000, bufnr)
    err = err or (response and response.err and response.err.message)
    assert(not err, ("dap: %s failed: %s"):format(command, err))
    return response.result
end

dap.adapters.java = function(callback)
    local bufnr = vim.api.nvim_get_current_buf()
    jdtls_command(bufnr, "java.reloadBundles", { { "/usr/share/java-debug/com.microsoft.java.debug.plugin.jar" } })

    callback({
        type = "server",
        host = "127.0.0.1",
        port = jdtls_command(bufnr, "vscode.java.startDebugSession"),
        enrich_config = function(config, on_config)
            local file = vim.uv.fs_realpath(vim.api.nvim_buf_get_name(bufnr))
            local mains = jdtls_command(bufnr, "vscode.java.resolveMainClass") or {}
            -- prefer the main class in the current file over others in the project
            local main = mains[1]
            for _, candidate in ipairs(mains) do
                if candidate.filePath == file then main = candidate end
            end
            assert(main, "dap: no main class found")

            local target = { main.mainClass, main.projectName or "" } -- no project for standalone files
            local paths = jdtls_command(bufnr, "vscode.java.resolveClasspath", target)
            on_config(vim.tbl_extend("keep", config, {
                mainClass = main.mainClass,
                projectName = main.projectName,
                modulePaths = paths[1],
                classPaths = paths[2],
                javaExec = jdtls_command(bufnr, "vscode.java.resolveJavaExecutable", target),
            }))
        end,
    })
end

dap.configurations.java = {
    {
        name = "Launch",
        type = "java",
        request = "launch",
        cwd = "${workspaceFolder}",
        console = "integratedTerminal",
    },
}

dap.adapters.sharpdbg = {
    type = "executable",
    command = "sharpdbg",
    args = { "--interpreter=vscode" },
}

dap.configurations.cs = {
    {
        type = "sharpdbg",
        name = "Launch",
        request = "launch",
        program = function()
            return vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
        end,
        cwd = "${workspaceFolder}",
        stopAtEntry = false,
    },
}

-- vscode-js-debug (AUR: vscode-js-debug, runs as dapDebugServer.js) handles both node and chrome
for _, adapter in ipairs({ "pwa-node", "pwa-chrome" }) do
    dap.adapters[adapter] = {
        type = "server",
        host = "localhost",
        port = "${port}",
        executable = {
            command = "dapDebugServer.js",
            args = { "${port}" },
        },
    }
end
-- alias for .vscode/launch.json files using the vscode adapter names
dap.adapters.node = dap.adapters["pwa-node"]
dap.adapters.chrome = dap.adapters["pwa-chrome"]

local js_configurations = {
    {
        name = "Launch current file (node)",
        type = "pwa-node",
        request = "launch",
        program = "${file}",
        cwd = "${workspaceFolder}",
    },
    {
        name = "Attach to node process",
        type = "pwa-node",
        request = "attach",
        processId = function()
            return require("dap.utils").pick_process({ filter = "node" })
        end,
        cwd = "${workspaceFolder}",
    },
    {
        name = "Launch Chrome",
        type = "pwa-chrome",
        request = "launch",
        url = function()
            return vim.fn.input("URL: ", "http://localhost:5173")
        end,
        webRoot = "${workspaceFolder}",
    },
}
for _, ft in ipairs({ "javascript", "typescript", "javascriptreact", "typescriptreact" }) do
    dap.configurations[ft] = js_configurations
end

dapui.setup()

dap.listeners.after.event_initialized["dapui_config"] = function()
    dapui.open()
end
-- Deliberately not auto-closing dapui on terminated/exited: if the program
-- runs with no breakpoints set, it exits almost instantly and closing the
-- UI immediately makes it look like debugging silently did nothing. Close
-- manually with <leader>du once you've seen the output/state.

vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticSignError" })
vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticSignWarn" })

-- Visual Studio style debug keybinds
vim.keymap.set("n", "<F5>", dap.continue, { desc = "Debug: start/continue" })
vim.keymap.set("n", "<S-F5>", dap.terminate, { desc = "Debug: stop" })
vim.keymap.set("n", "<C-S-F5>", dap.restart, { desc = "Debug: restart" })
vim.keymap.set("n", "<F9>", dap.toggle_breakpoint, { desc = "Debug: toggle breakpoint" })
vim.keymap.set("n", "<F10>", dap.step_over, { desc = "Debug: step over" })
vim.keymap.set("n", "<F11>", dap.step_into, { desc = "Debug: step into" })
vim.keymap.set("n", "<S-F11>", dap.step_out, { desc = "Debug: step out" })

vim.keymap.set("n", "<leader>dr", dap.repl.toggle, { desc = "Dap toggle repl" })
vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "Dap toggle ui" })
