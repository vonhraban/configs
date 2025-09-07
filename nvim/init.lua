vim.opt.number = true
vim.opt.relativenumber = true

vim.cmd([[
  augroup NumberToggle
    autocmd!
    autocmd InsertEnter * set norelativenumber
    autocmd InsertLeave * set relativenumber
  augroup END
]])


-- bootstrap lazy.nvim plugin manager
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({"git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", lazypath})
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- colorscheme
  { "catppuccin/nvim", name = "catppuccin" },

  -- statusline
  { "feline-nvim/feline.nvim" },

  -- syntax highlighting
  { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate" },

  -- lsp support
  { "neovim/nvim-lspconfig" },

  -- autocompletion
  { "hrsh7th/nvim-cmp" },
  { "hrsh7th/cmp-nvim-lsp" },
  { "hrsh7th/cmp-buffer" },
  { "hrsh7th/cmp-path" },
  { "L3MON4D3/LuaSnip" },

  -- signature help
  { "ray-x/lsp_signature.nvim" },

  -- telescope fuzzy finder
  { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" } },

	{ "nvim-tree/nvim-tree.lua" }, 
})


-- colorscheme
vim.cmd.colorscheme "catppuccin-mocha"

-- treesitter
require("nvim-treesitter.configs").setup {
  ensure_installed = { "php", "lua", "javascript", "html", "css", "json" },
  highlight = { enable = true },
}

-- lsp setup
local lspconfig = require("lspconfig")
local cmp = require("cmp")

-- cmp setup
cmp.setup({
  snippet = {
    expand = function(args)
      require("luasnip").lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
  }),
  sources = cmp.config.sources({
    { name = "nvim_lsp" },
    { name = "buffer" },
    { name = "path" },
  })
})

-- intelephense for PHP
lspconfig.intelephense.setup {
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
  on_attach = function(client, bufnr)
    local bufmap = function(mode, lhs, rhs)
      vim.api.nvim_buf_set_keymap(bufnr, mode, lhs, rhs, { noremap=true, silent=true })
    end
    bufmap("n", "gd", "<cmd>lua vim.lsp.buf.definition()<CR>")
    bufmap("n", "K", "<cmd>lua vim.lsp.buf.hover()<CR>")
  end
}

-- signature help
require("lsp_signature").setup({ bind = true, hint_enable = true })

-- telescope keymaps
vim.keymap.set('n', '<leader>ff', require('telescope.builtin').find_files, {})
vim.keymap.set('n', '<leader>fg', require('telescope.builtin').live_grep, {})
vim.keymap.set('n', '<leader>fb', require('telescope.builtin').buffers, {})

-- feline + catppuccin integration
local ctp_feline = require('catppuccin.groups.integrations.feline')
ctp_feline.setup()
require("feline").setup({
  components = ctp_feline.get_statusline(),
})




local telescope = require("telescope.builtin")

local function conditional_live_grep()
  local opts = {}
  local cwd = vim.fn.getcwd()

  -- Laravel project
  if vim.fn.filereadable(cwd .. "/artisan") == 1 then
    opts.additional_args = function()
      return { "--glob", "!vendor*/*" }
    end

  -- Node.js project
  elseif vim.fn.filereadable(cwd .. "/package.json") == 1 then
    opts.additional_args = function()
      return { "--glob", "!node_modules/*" }
    end

  -- Generic fallback
  else
    opts.additional_args = function()
      return {}
    end
  end

  telescope.live_grep(opts)
end


local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local conf = require("telescope.config").values
local telescope_builtin = require("telescope.builtin")
local include_only_php = true  -- change to false to search all files

local function search_everywhere()
  -- First, try to find files
  local ok = pcall(telescope_builtin.find_files, {
    prompt_title = "Search Files & Content",
    hidden = true,  -- include hidden files
    find_command = {
       "rg", "--files", "--hidden",
       "--glob", "!node_modules/*",  -- ignore node_modules
       "--glob", "!vendor*/**"        -- ignore all vendor subfolders recursively
   }
  })

  -- If no files found, fallback to live_grep
  if not ok then
    telescope_builtin.live_grep({
      prompt_title = "Search Files & Content",
      additional_args = function()
         local args = {
            "--glob", "!node_modules/*",  -- ignore node_modules
            "--glob", "!vendor*/**"        -- ignore all vendor subfolders recursively
        }
	if include_only_php then
		table.insert(args, "--glob")
		table.insert(args, "*.php")
	end

	return args
      end
    })
  end
end

-- Map to double leader or custom key
vim.keymap.set("n", "<leader><leader>", search_everywhere, { noremap = true, silent = true })


require("nvim-tree").setup({
  update_focused_file = {
    enable = true,   -- highlight current file in the tree
    update_cwd = true,
  },
  view = {
    width = 35,
    side = "left",
  },
  renderer = {
    highlight_opened_files = "all",
  },
  actions = {
    open_file = {
      quit_on_open = false, -- do NOT close tree automatically when opening a file
      resize_window = true, -- optionally resize tree on open
    },
  },
})


vim.keymap.set("n", "<leader>e", function()
  local api = require("nvim-tree.api")

  -- toggle the tree and reveal the current file
  api.tree.toggle({ find_file = true })
end, { noremap = true, silent = true })

