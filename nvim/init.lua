-- vim.opt.relativenumber = true
vim.opt.winborder = 'rounded'
vim.opt.termguicolors = true
vim.opt.number = true

vim.opt.expandtab = true
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.o.wrap = false

vim.g.have_nerd_font = true
vim.g.mapleader = ' '
vim.g.maplocalleader = ','

-- remaps
local opts = { noremap = true, silent = true }
local setKey = vim.keymap.set
setKey('n', '<leader>zh', ':Gitsigns reset_hunk<CR>')
setKey('n', '<leader>rh', ':Gitsigns preview_hunk<CR>')
setKey('n', '<leader>vh', ':Gitsigns preview_hunk_inline<CR>')
setKey('n', '<leader>bl', ':Gitsigns blame_line<CR>')
setKey('n', ']h', ':Gitsigns next_hunk<CR>')
setKey('n', '[h', ':Gitsigns prev_hunk<CR>')
setKey('n', '<leader>w', ':write<CR>')
setKey('n', '<leader>q', ':quit<CR>')
setKey('n', '<leader>gb', ':Oil<CR>')
setKey('n', '<leader>ff', ':FzfLua git_files<CR>')
setKey('n', '<leader>fF', ':FzfLua git_files<CR>')
setKey('n', '<leader>fs', ':FzfLua git_status<CR>')
setKey('n', '<leader>fg', ':FzfLua live_grep<CR>')
setKey('n', '<leader>r', ':lsp restart<CR>')
setKey('n', '<leader>gd', vim.lsp.buf.definition, opts)
setKey('n', '<leader>gD', vim.lsp.buf.declaration, opts)
setKey('n', '<leader>mf', ':make<CR>')
setKey('v', 'J', ':m \'>+1<CR>gv=gv')
setKey('v', 'K', ':m \'<-2<CR>gv=gv')
setKey('n', 'r', ':redo<CR>')
setKey({ 'n', 'v' }, 'Y', [["+y]])

vim.api.nvim_create_autocmd('FileType', {
    callback = function()
        local lang = vim.treesitter.language.get_lang(vim.bo.filetype)
        if lang then
            pcall(vim.treesitter.start)
        end
    end,
})

vim.lsp.enable({
    'rust_analyzer',
    'basedpyright',
    'tinymist',
    'lemminx',
    'roslyn',
    'lua_ls',
    'clangd',
    'dartls',
    'cssls',
    'gopls',
    'ts_ls',
    'html',
    'ols',
    'zls'
})

setKey('n', 'F', vim.lsp.buf.format)
setKey('n', '<leader>cv', ':CsvViewToggle delimiter=, display_mode=border header_lnum=1<CR>')

setKey('n', '[e', function()
    vim.diagnostic.jump({ count = -1, float = true, wrap = true, severity = vim.diagnostic.severity.ERROR })
end)
setKey('n', ']e', function()
    vim.diagnostic.jump({ count = 1, float = true, wrap = true, severity = vim.diagnostic.severity.ERROR })
end)

-- packages
vim.pack.add({
    { src = 'https://github.com/nvim-mini/mini.icons',           name = 'mini-icons' },
    { src = 'https://github.com/hat0uma/csvview.nvim',           name = 'csv' },
    { src = 'https://github.com/nvim-mini/mini.completion',      name = 'mini-cmp' },
    { src = 'https://github.com/OXY2DEV/markview.nvim',          name = 'markview' },
    { src = 'https://github.com/lewis6991/gitsigns.nvim',        name = 'gitsigns' },
    { src = 'https://github.com/nvim-lualine/lualine.nvim',      name = 'lualine' },
    { src = 'https://github.com/navarasu/onedark.nvim',          name = 'onedark' },
    { src = 'https://github.com/MagicDuck/grug-far.nvim',        name = 'grug-far' },
    { src = 'https://github.com/ibhagwan/fzf-lua',               name = 'fzf-lua' },
    { src = 'https://github.com/mason-org/mason.nvim',           name = 'mason' },
    { src = 'https://github.com/stevearc/oil.nvim',              name = 'oil' },
    { src = 'https://github.com/nvim-treesitter/nvim-treesitter' },
    { src = 'https://github.com/seblyng/roslyn.nvim' },
})
vim.cmd.packadd('nvim-treesitter')

require('grug-far').setup({
})

vim.keymap.set('n', '<leader>gf', '<cmd>GrugFar<CR>', { desc = 'Search and Replace' })

require('csvview').setup({})

--
-- :MasonInstall clangd basedpyright css-lsp html-lsp lemminx lua-language-server roslyn typescript-language-server zls
--
require('mason').setup({
    registries = {
        'github:mason-org/mason-registry',
        'github:Crashdummyy/mason-registry',
    }
})

require('oil').setup()
require('gitsigns').setup()
require('markview').setup()

require('mini.completion').setup({
    lsp_completion = {
        source_func = 'omnifunc',
        auto_setup = true
    },
})

local MiniIcons = require('mini.icons')
MiniIcons.setup({
    extension = {
        hpp = { glyph = '𝗛', hl = 'MiniIconsPurple' },
        h = { glyph = '𝗛', hl = 'MiniIconsPurple' },
    },
})
MiniIcons.tweak_lsp_kind()

local ts = require('nvim-treesitter')
ts.install({
    'dockerfile',
    'javascript',
    'typescript',
    'c_sharp',
    'python',
    'typst',
    'razor',
    'java',
    'dart',
    'odin',
    'rust',
    'html',
    'yaml',
    'json',
    'bash',
    'css',
    'xml',
    'lua',
    'sql',
    'zig',
    'cpp',
    'vue',
    'go',
    'c'
}):wait()

ts.setup({
    install_dir = vim.fn.stdpath('data') .. '/site',
})

local onedark = require('onedark')
onedark.setup({
    style = 'deep',
    transparent = true,
    code_style = {
        keywords = 'bold',
        functions = 'bold',
    },
    highlights = {
        ['@variable'] = { fg = '$red' },
    },
})
onedark.load()

require('lualine').setup({})

-- vim.g.copilot_enabled = false

-- Helpers made by: Claude
-- Client completion cache
local orig_request_all = vim.lsp.buf_request_all
local cache = {}

vim.api.nvim_create_autocmd({ 'InsertLeave', 'BufLeave' }, {
    callback = function() cache = {} end,
})

vim.lsp.buf_request_all = function(bufnr, method, params, handler)
    if method ~= 'textDocument/completion' then
        return orig_request_all(bufnr, method, params, handler)
    end

    local buf = (bufnr == nil or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr
    local line = vim.api.nvim_get_current_line()
    local col = vim.fn.col('.') - 1
    local word = line:sub(1, col):match('[%w_]*$')
    local key = buf .. ':' .. vim.fn.line('.') .. ':' .. line:sub(1, col - #word)

    local hit = cache[buf]
    if hit and hit.key == key and #word >= hit.wordlen then
        vim.schedule(function() handler(hit.result) end)
        return function() end
    end

    return orig_request_all(bufnr, method, params, function(result, ...)
        local complete = true
        for _, r in pairs(result) do
            if type(r.result) == 'table' and r.result.isIncomplete then complete = false end
        end
        cache[buf] = complete and { key = key, wordlen = #word, result = result } or nil
        return handler(result, ...)
    end)
end
