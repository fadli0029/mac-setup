require("snacks").setup {
  terminal = {},
  styles = {
    terminal = {
      border = "rounded",
      width = 0.85,
      height = 0.85,
    },
  },
}

vim.keymap.set({ "n", "t" }, "<leader>tt", function()
  require("snacks").terminal.toggle(nil, { win = { position = "float" } })
end, { silent = true, desc = "toggle floating terminal" })
