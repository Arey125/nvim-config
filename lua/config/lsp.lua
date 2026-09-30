local util = require 'lspconfig.util'
local lspconfig = vim.lsp.config
local null_ls = require('null-ls')


-- Reserve a space in the gutter
-- This will avoid an annoying layout shift in the screen
vim.opt.signcolumn = 'yes'

-- Add cmp_nvim_lsp capabilities settings to lspconfig
-- This should be executed before you configure any language server
local lspconfig_defaults = require('lspconfig').util.default_config
lspconfig_defaults.capabilities = vim.tbl_deep_extend(
  'force',
  lspconfig_defaults.capabilities,
  require('cmp_nvim_lsp').default_capabilities()
)

vim.lsp.enable('julials')

-- This is where you enable features that only work
-- if there is a language server active in the file
vim.api.nvim_create_autocmd('LspAttach', {
  desc = 'LSP actions',
  callback = function(event)
    local opts = {buffer = event.buf}

    vim.keymap.set('n', 'K', '<cmd>lua vim.lsp.buf.hover()<cr>', opts)
    vim.keymap.set('n', 'gd', '<cmd>lua vim.lsp.buf.definition()<cr>', opts)
    vim.keymap.set('n', 'gD', '<cmd>lua vim.lsp.buf.declaration()<cr>', opts)
    vim.keymap.set('n', 'gi', '<cmd>lua vim.lsp.buf.implementation()<cr>', opts)
    vim.keymap.set('n', 'go', '<cmd>lua vim.lsp.buf.type_definition()<cr>', opts)
    vim.keymap.set('n', 'gr', '<cmd>lua vim.lsp.buf.references()<cr>', opts)
    vim.keymap.set('n', 'gs', '<cmd>lua vim.lsp.buf.signature_help()<cr>', opts)
    vim.keymap.set('n', '<F2>', '<cmd>lua vim.lsp.buf.rename()<cr>', opts)
    vim.keymap.set('n', '<F4>', '<cmd>lua vim.lsp.buf.code_action()<cr>', opts)

    vim.keymap.set({'n', 'x'}, '<leader>r', function()
        vim.lsp.buf.format({async = true, timeout_ms = 3000})
    end, opts)
    vim.keymap.set('n', '<leader>l', function()
        vim.lsp.buf.code_action()
    end, opts)

    vim.keymap.set('n', 'gl', vim.diagnostic.open_float, opts)
  end,
})

local null_ls = require("null-ls")

null_ls.setup({
    sources = {
        null_ls.builtins.formatting.phpcsfixer,
    },
    debug = true,
})

-- require('lspconfig').tsserver.setup({
--   handlers = {
--     ["textDocument/definition"] = function (_, results, params)
--       if results == nil or vim.tbl_isempty(results) then
--          local _ = vim.lsp.log.info() and vim.lsp.log.info(params.method, 'No location found')
--          return nil
--       end
-- 
--       if vim.tbl_islist(results) then
--          vim.lsp.util.jump_to_location(results[1])
--          if #results > 1 then
--             local isReactDTs = false
-- 
--             for _, result in pairs(results) do
--                if string.match(result.uri, "react/index.d.ts") then
--                   isReactDTs = true
--                   break
--                end
--             end
-- 
--             if not isReactDTs then
--                vim.lsp.util.set_qflist(util.locations_to_items(results))
--                vim.api.nvim_command("copen")
--                vim.api.api.nvim_command("wincmd p")
--             end
--          end
--       else
--          vim.lsp.util.jump_to_location(results)
--       end
--     end
--   }
-- })

-- require'lspconfig'.ts_ls.setup{
--   init_options = {
--     plugins = {
--       {
--         name = "@vue/typescript-plugin",
--         location = "/home/g55060-084/.nvm/versions/node/v20.7.0/lib/node_modules/@vue/language-service",
--         languages = {"javascript", "typescript", "vue"},
--       },
--     },
--   },
--   filetypes = {
--     "javascript",
--     "typescript",
--     "vue",
--   },
-- }

-- lspconfig.vue_ls.setup{}

local cmp = require('cmp')

cmp.setup({
  sources = {
    {name = 'nvim_lsp'},
    {name = 'buffer'},
    {name = 'path'},
  },
  snippet = {
    expand = function(args)
      -- You need Neovim v0.10 to use vim.snippet
      vim.snippet.expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({}),
})


-- GDScript ----------------------------

-- paths to check for project.godot file
local paths_to_check = {'/', '/../'}
local is_godot_project = false
local godot_project_path = ''
local cwd = vim.fn.getcwd()

-- iterate over paths and check
for key, value in pairs(paths_to_check) do
    if vim.uv.fs_stat(cwd .. value .. 'project.godot') then
        is_godot_project = true
        godot_project_path = cwd .. value
        break
    end
end

-- check if server is already running in godot project path
local is_server_running = vim.uv.fs_stat(godot_project_path .. '/server.pipe')
-- start server, if not already running
if is_godot_project and not is_server_running then
    vim.fn.serverstart(godot_project_path .. '/server.pipe')
end

if is_godot_project then
    vim.lsp.enable('gdscript')
end
