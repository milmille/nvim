return {
   'saghen/blink.cmp',
   dependencies = {
      'rafamadriz/friendly-snippets',
      { 'L3MON4D3/LuaSnip', version = 'v2.*' }
   },

   version = '1.*',
   opts = {
      snippets = { preset = 'luasnip' },
      signature = { enabled = true }
   },
   opts_extend = { "sources.default" }
}
