require("nvim-treesitter").install {
  "python",
  "cpp",
  "lua",
  "vim",
  "json",
  "toml",
  "markdown",
  "markdown_inline",
}

-- c, lua, markdown, markdown_inline, query, vim and vimdoc parsers ship with Neovim
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "cpp", "json", "lua", "markdown", "python", "query", "toml", "vim" },
  callback = function(ev)
    -- install() builds parsers asynchronously, so a parser can still be missing here
    pcall(vim.treesitter.start, ev.buf)
  end,
})
