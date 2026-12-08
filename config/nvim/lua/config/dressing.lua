local themes = require("telescope.themes")

require("dressing").setup {
  select = {
    telescope = themes.get_dropdown {
      initial_mode = "normal",
      attach_mappings = function(_, map)
        local actions = require("telescope.actions")
        map({ "i", "n" }, "<Tab>", actions.move_selection_next)
        map({ "i", "n" }, "<S-Tab>", actions.move_selection_previous)
        return true
      end,
    },
  },
}
