return {
   "neovim/nvim-lspconfig",
   dependencies = {
      'saghen/blink.cmp',
      'j-hui/fidget.nvim'
   },
   config = function()
      vim.lsp.config('lua_ls', {
         on_init = function(client)
            if client.workspace_folders then
               local path = client.workspace_folders[1].name
               if
                   path ~= vim.fn.stdpath('config')
                   and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc'))
               then
                  return
               end
            end

            client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
               runtime = {
                  -- Tell the language server which version of Lua you're using (most
                  -- likely LuaJIT in the case of Neovim)
                  version = 'LuaJIT',
                  -- Tell the language server how to find Lua modules same way as Neovim
                  -- (see `:h lua-module-load`)
                  path = {
                     'lua/?.lua',
                     'lua/?/init.lua',
                  },
               },
               -- Make the server aware of Neovim runtime files
               workspace = {
                  checkThirdParty = false,
                  library = {
                     vim.env.VIMRUNTIME
                     -- Depending on the usage, you might want to add additional paths
                     -- here.
                     -- '${3rd}/luv/library'
                     -- '${3rd}/busted/library'
                  }
                  -- Or pull in all of 'runtimepath'.
                  -- NOTE: this is a lot slower and will cause issues when working on
                  -- your own configuration.
                  -- See https://github.com/neovim/nvim-lspconfig/issues/3189
                  -- library = {
                  --   vim.api.nvim_get_runtime_file('', true),
                  -- }
               }
            })
         end,
         settings = {
            Lua = {
               format = {
                  enable = true
               }
            }
         }
      })
      vim.lsp.enable('lua_ls')

      vim.lsp.enable('gopls')
      vim.api.nvim_create_autocmd("BufWritePre", {
         pattern = "*.go",
         callback = function()
            local params = vim.lsp.util.make_range_params()
            params.context = { only = { "source.organizeImports" } }
            -- buf_request_sync defaults to a 1000ms timeout. Depending on your
            -- machine and codebase, you may want longer. Add an additional
            -- argument after params if you find that you have to write the file
            -- twice for changes to be saved.
            -- E.g., vim.lsp.buf_request_sync(0, "textDocument/codeAction", params, 3000)
            local result = vim.lsp.buf_request_sync(0, "textDocument/codeAction", params)
            for cid, res in pairs(result or {}) do
               for _, r in pairs(res.result or {}) do
                  if r.edit then
                     local enc = (vim.lsp.get_client_by_id(cid) or {}).offset_encoding or "utf-16"
                     vim.lsp.util.apply_workspace_edit(r.edit, enc)
                  end
               end
            end
            vim.lsp.buf.format({ async = false })
         end
      })

      -- autocmds
      vim.api.nvim_create_autocmd('LspAttach', {
         group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
         callback = function(event)
            local client = assert(vim.lsp.get_client_by_id(event.data.client_id))

            -- The following two autocommands are used to highlight references of the
            -- word under your cursor when your cursor rests there for a little while.
            if client and client.server_capabilities.documentHighlightProvider then
               local highlight_augroup = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
               vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
                  buffer = event.buf,
                  group = highlight_augroup,
                  callback = vim.lsp.buf.document_highlight,
               })

               vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
                  buffer = event.buf,
                  group = highlight_augroup,
                  callback = vim.lsp.buf.clear_references,
               })

               vim.api.nvim_create_autocmd('LspDetach', {
                  group = vim.api.nvim_create_augroup('lsp-detach', { clear = true }),
                  callback = function(event2)
                     vim.lsp.buf.clear_references()
                     vim.api.nvim_clear_autocmds { group = 'lsp-highlight', buffer = event2.buf }
                  end,
               })
            end

            -- Auto-format ("lint") on save.
            -- Usually not needed if server supports "textDocument/willSaveWaitUntil".
            if not client:supports_method('textDocument/willSaveWaitUntil')
                and client:supports_method('textDocument/formatting') then
               vim.api.nvim_create_autocmd('BufWritePre', {
                  group = vim.api.nvim_create_augroup('my.lsp', { clear = false }),
                  buffer = event.buf,
                  callback = function()
                     vim.lsp.buf.format({ bufnr = event.buf, id = client.id, timeout_ms = 1000 })
                  end,
               })
            end

            local map = function(keys, func, desc)
               vim.keymap.set('n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
            end

            -- LSP keymaps
            map('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')
            map('gr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
            map('gI', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')
            map('<leader>D', require('telescope.builtin').lsp_type_definitions, 'Type [D]efinition')
            map('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')
            map('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')
            map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
            map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction')
            map('K', vim.lsp.buf.hover, 'Hover Documentation')
            map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
         end
      })
   end,
}
