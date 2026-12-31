----------------------
-- Basic configuration
----------------------
vim.opt.tabstop = 4 -- width that a <TAB> char displays as
vim.opt.softtabstop = 4 -- backspace after pressing <TAB> will remove up to this many spaces
vim.opt.shiftwidth = 4 -- number of spaces to use for auto-indent
vim.opt.expandtab = true -- convert <TAB> keypress to spaces
vim.opt.number = true -- show line numbers
vim.opt.relativenumber = true -- use relative line numbers for easier jumps
vim.opt.cursorline = true -- highlight current line
vim.opt.wildmode = "longest:full" -- don't auto-fill the first match when tab completing in commands
vim.opt.completeopt = "menu,longest,menuone,popup" -- similar as above, but for ins-mode completion
vim.opt.splitbelow = true -- horizontal splits are added below
vim.opt.splitright = true -- vertical splits are added to right
vim.opt.ignorecase = true -- ignore case in search results
vim.opt.smartcase = true -- ...unless there is a capital in the search
vim.opt.mouse = "a" -- mouse support, nice for resizing splits
vim.opt.scrolloff = 5 -- have a few context lines when scrolling
vim.opt.listchars = { trail = "·", tab = "> " }
vim.opt.list = true -- needed for the above setting
vim.opt.undofile = true -- persistent undo

vim.opt.signcolumn = "yes:1" -- with gitsigns, makes for nicer number/status column
vim.opt.numberwidth = 2 -- with gitsigns, makes for nicer number/status column
vim.opt.statuscolumn = "%=%{v:virtnum < 1 ? (v:relnum?v:relnum:v:lnum) : ''}%s" -- same comment as above
vim.opt.termguicolors = true -- enable 24-bit RGB colors
vim.g.mapleader = " " -- set space to leader key
vim.g.maplocalleader = " " -- ...and local leader key, just in case for ft plugins

-- The Compose language server only attaches to yaml.docker-compose.
vim.filetype.add({
    filename = {
        ["compose.yaml"] = "yaml.docker-compose",
        ["compose.yml"] = "yaml.docker-compose",
        ["docker-compose.yaml"] = "yaml.docker-compose",
        ["docker-compose.yml"] = "yaml.docker-compose",
    },
})

---------------------------
-- Normal mode key mappings
---------------------------
vim.keymap.set("n", "<Esc>", ":nohl | cclose | lclose | helpclose<CR>") -- clear highlighting, quickfix, loclist, help
vim.keymap.set("n", "<leader>s", ":setlocal spell! spelllang=en_us<CR>") -- spell check
vim.keymap.set("n", "<C-X>", ":close<CR>") -- close current split
vim.keymap.set("n", "<Tab>", ":cnext<CR>zz", { silent = true }) -- cycle forward in qfix list
vim.keymap.set("n", "<S-Tab>", ":cprev<CR>zz", { silent = true }) -- cycle backwards in qfix list
vim.keymap.set({ "n", "v" }, "<leader>y", '"+y') -- yank to system clipboard
vim.keymap.set("n", "<leader>sr", [[:%s/\<<C-r><C-w>\>/]], { desc = "Replace whole word under cursor" })
vim.keymap.set("n", "<C-d>", "<C-d>zz") -- nicer move down in buffer
vim.keymap.set("n", "<C-u>", "<C-u>zz") -- nicer move up in buffer

---------------------------
-- Insert mode key mappings
---------------------------
vim.keymap.set("i", "<C-]>", "<C-X><C-]>") -- tag completion
vim.keymap.set("i", "<C-F>", "<C-X><C-F>") -- filename completion
vim.keymap.set("i", "<C-D>", "<C-X><C-D>") -- def/macro completion
vim.keymap.set("i", "<C-L>", "<C-X><C-L>") -- line completion

---------------------------
-- Visual mode key mappings
---------------------------
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv") -- move block down, auto-indenting along the way
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv") -- move block up, auto-indenting along the way

------------------------------------------------
-- Bootstrapping lazy.nvim for plugin management
-- Note, `:Lazy update` will update all plugins
------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local output = vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable", -- latest stable release
        lazypath,
    })
    if vim.v.shell_error ~= 0 then
        vim.notify("Failed to install lazy.nvim: " .. output, vim.log.levels.ERROR)
        return
    end
end
vim.opt.rtp:prepend(lazypath)

--------------------------------
-- Plugins, managed by lazy.nvim
--------------------------------
require("lazy").setup({
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            local ts = require("nvim-treesitter")
            vim.treesitter.language.register("bash", "sh")
            local languages = {
                "bash", "c", "cpp", "dockerfile", "go", "html", "javascript", "json",
                "lua", "luadoc", "markdown", "markdown_inline", "python", "rust",
                "swift", "toml", "typescript", "vim", "vimdoc", "yaml",
            }
            local installed = ts.get_installed("parsers")
            local missing = vim.tbl_filter(function(lang)
                return not vim.list_contains(installed, lang)
            end, languages)
            if #missing > 0 and vim.fn.executable("tree-sitter") == 1 then
                ts.install(missing)
            end

            vim.api.nvim_create_autocmd("FileType", {
                callback = function(args)
                    local lang = vim.treesitter.language.get_lang(args.match)
                    if not lang or not vim.list_contains(languages, lang) or not vim.treesitter.language.add(lang) then
                        return
                    end
                    vim.treesitter.start(args.buf, lang)
                    if vim.bo[args.buf].buftype ~= "" then
                        return
                    end
                    if vim.treesitter.query.get(lang, "indents") then
                        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                    end

                    local opts = { buffer = args.buf }
                    vim.keymap.set({ "n", "x" }, "<CR>", function()
                        vim.treesitter.select("parent", vim.v.count1)
                    end, opts)
                    vim.keymap.set("x", "<BS>", function()
                        vim.treesitter.select("child", vim.v.count1)
                    end, opts)
                end,
            })
        end,
    },
    {
        "neovim/nvim-lspconfig",
        config = function()
            vim.lsp.config("gopls", {
                settings = {
                    gopls = {
                        analyses = {
                            unusedparams = true,
                        },
                        staticcheck = true,
                        completeUnimported = true,
                    },
                },
            })
            vim.lsp.config("lua_ls", {
                settings = {
                    Lua = {
                        diagnostics = {
                            globals = { "vim" },
                        },
                    },
                },
            })

            -- Leave C and C++ to clangd.
            vim.lsp.config("sourcekit", { filetypes = { "swift" } })
            vim.lsp.enable({
                "sourcekit",
                "bashls",
                "yamlls",
                "rust_analyzer",
                "ty",
                "clangd",
                "gopls",
                "lua_ls",
                "dockerls",
                "docker_compose_language_service",
            })

            vim.diagnostic.config({
                signs = {
                    numhl = {
                        [vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
                        [vim.diagnostic.severity.WARN] = "DiagnosticSignWarn",
                        [vim.diagnostic.severity.INFO] = "DiagnosticSignInfo",
                        [vim.diagnostic.severity.HINT] = "DiagnosticSignHint",
                    },
                },
                underline = true,
                virtual_text = false,
                float = { border = "rounded" },
            })
        end,
    },
    {
        "RRethy/vim-illuminate",
        -- Note this gives us <alt-n> and <alt-p> to go to next/previous matches
    },
    {
        "lewis6991/gitsigns.nvim",
        config = true,
        lazy = false,
        keys = {
            -- Note, would be nicer to use `git merge-base --fork-point main` instead of `main`
            { "<leader>gd", ":Gitsigns diffthis main<CR>" }, -- diff current buffer with counterpart in main
            { "<leader>gb", ":Gitsigns blame_line<CR>" }, -- git blame on current line
            { "]c", ":Gitsigns next_hunk<CR>" }, -- go to next git change
            { "[c", ":Gitsigns prev_hunk<CR>" }, -- go to prev git change
        },
    },
    {
        "nvim-tree/nvim-tree.lua",
        dependencies = { "nvim-tree/nvim-web-devicons" }, -- optional
        config = true,
        keys = {
            { "<leader>n", ":NvimTreeToggle<CR>" }, -- Toggle file tree for cwd
            { "<leader>m", ":NvimTreeFindFileToggle<CR>" }, -- Toggle file tree for dir of current file
        },
    },
    {
        "ibhagwan/fzf-lua",
        lazy = false,
        dependencies = { "nvim-tree/nvim-web-devicons" }, -- optional
        opts = {
            keymap = {
                fzf = { ["ctrl-q"] = "select-all+accept" },
            }, -- ctrl-q sends all fzf results to qf list
            winopts = { preview = { default = "bat" } }, -- can also use bat_native
        },
        keys = {
            { "<leader><SPACE>", ":FzfLua files<CR>" }, -- open fzf search for files to open
            { "\\", ":FzfLua live_grep_native<CR>" }, -- live grep over current project
            { "S", ":FzfLua grep_cword<CR>" }, -- grep word under cursor
            { "S", ":FzfLua grep_visual<CR>", mode = "v" }, -- grep visual selection
            { "<leader>b", ":FzfLua buffers<CR>" }, -- list buffers
        },
    },
    {
        "esmuellert/codediff.nvim",
        dependencies = { "MunifTanjim/nui.nvim" },
        cmd = "CodeDiff",
    },
    {
        "rachartier/tiny-inline-diagnostic.nvim",
        event = "VeryLazy",
        priority = 1000,
        config = function()
            require("tiny-inline-diagnostic").setup()
        end,
    },
    {
        "jinh0/eyeliner.nvim",
        opts = { highlight_on_key = true, dim = true },
    },
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        config = true,
    },
    {
        "sainnhe/everforest",
        lazy = false,
        priority = 1000,
        config = function()
            vim.g.everforest_enable_italic = true
            vim.g.everforest_dim_inactive_windows = true
            vim.cmd.colorscheme("everforest")
        end,
    },
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = true,
    },
    {
        "saghen/blink.cmp",
        lazy = false,
        version = "*",
        opts = {
            completion = {
                ghost_text = { enabled = true },
                menu = {
                    border = "rounded",
                    auto_show = false,
                },
                documentation = { auto_show = true, window = { border = "rounded" } },
            },
            keymap = {
                preset = "super-tab",
                ["<C-n>"] = { "show", "select_next", "fallback" },
            },
            cmdline = {
                completion = {
                    menu = {
                        auto_show = true,
                    },
                },
                keymap = {
                    preset = "inherit",
                },
            },
            signature = { enabled = true, window = { border = "rounded" } },
        },
    },
    {
        "gbprod/yanky.nvim",
        lazy = false,
        opts = { highlight = { timer = 250 } },
        keys = {
            { "p", mode = { "n", "x" }, "<Plug>(YankyPutAfter)" },
            { "P", mode = { "n", "x" }, "<Plug>(YankyPutBefore)" },
            { "<c-n>", "<Plug>(YankyNextEntry)" },
            { "<c-p>", "<Plug>(YankyPreviousEntry)" },
        },
    },
    {
        "stevearc/conform.nvim",
        keys = {
            {
                "<leader>f",
                function()
                    require("conform").format({ async = true })
                end,
            },
        },
        opts = {
            formatters_by_ft = {
                lua = { "stylua" },
                python = { "ruff_format" },
                go = { "goimports", "gofmt" },
                sh = { "shfmt" },
                bash = { "shfmt" },
                c = { "clang_format" },
                cpp = { "clang_format" },
                javascript = { "prettier" },
                typescript = { "prettier" },
                json = { "prettier" },
            },
            default_format_opts = { lsp_format = "fallback" },
            formatters = { stylua = { prepend_args = { "--indent-type", "spaces" } } },
        },
    },
    {
        "stevearc/quicker.nvim",
        event = "FileType qf",
        config = function()
            require("quicker").setup({
                keys = {
                    {
                        ">",
                        function()
                            require("quicker").expand({ before = 2, after = 2, add_to_existing = true })
                        end,
                        desc = "Expand quickfix context",
                    },
                    {
                        "<",
                        function()
                            require("quicker").collapse()
                        end,
                        desc = "Collapse quickfix context",
                    },
                },
            })
        end,
        keys = {
            {
                "<leader>q",
                function()
                    require("quicker").toggle()
                end,
                desc = "Toggle quickfix window",
            },
        },
    },
})

--------------------------
-- Generic LSP keymappings
--------------------------
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local function map(key, action, desc)
            vim.keymap.set("n", key, action, { silent = true, buffer = args.buf, desc = desc })
        end
        -- Keep grr, gri, grn, gra and insert-mode Ctrl-S available as Neovim defaults.
        map("gd", vim.lsp.buf.definition, "Go to definition")
        map("<C-s>", vim.lsp.buf.signature_help, "Signature help")
        map("<leader>r", vim.lsp.buf.rename, "Rename symbol")
        map("<leader>ca", vim.lsp.buf.code_action, "Code action")
        map("<leader>do", vim.diagnostic.open_float, "Line diagnostics")
        map("<leader>dq", vim.diagnostic.setqflist, "Diagnostics in quickfix")
    end,
})

-----------------------------------
-- Highlighting trailing whitespace
-----------------------------------
-- Hide only the trailing markers while typing in the active window.
local function update_whitespace(event)
    if event.event == "InsertEnter" and vim.bo.buftype == "" then
        vim.opt_local.listchars:remove("trail")
    elseif event.event == "InsertLeave" and vim.bo.buftype == "" then
        vim.opt_local.listchars:append({ trail = "·" })
    end
    if vim.w.trailing_space_match then
        -- A plugin may have cleared this window's matches already.
        pcall(vim.fn.matchdelete, vim.w.trailing_space_match)
        vim.w.trailing_space_match = nil
    end
    if event.event ~= "InsertEnter" and vim.bo.buftype == "" then
        vim.w.trailing_space_match = vim.fn.matchadd("Error", [[\s\+$]])
    end
end
vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter", "InsertEnter", "InsertLeave" }, {
    callback = update_whitespace,
})

-----------------------------------
-- Use tabs for Go, not spaces
-----------------------------------
vim.api.nvim_create_autocmd({ "FileType" }, {
    pattern = { "go" },
    callback = function()
        vim.opt_local.expandtab = false
    end,
})
