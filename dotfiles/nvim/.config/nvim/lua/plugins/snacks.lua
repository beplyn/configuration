-- the start screen: shortcuts on the left; recent files, projects and the repo's
-- git status on the right
require("snacks").setup({
  dashboard = {
    enabled = true,
    preset = {
      header = [[
      _     _
 _ _ (_)_ _| |_ __ _ _ __  ___
| ' \| \ \ /  _/ _` | '_ \/ -_)
|_||_|_/_\_\\__\__,_| .__/\___|
                    |_|
]],
      keys = {
        { icon = " ", key = "n", desc = "New file", action = ":ene | startinsert" },
        { icon = "󰈞 ", key = "f", desc = "Find file", action = ":Telescope find_files" },
        { icon = "󰄉 ", key = "r", desc = "Recent files", action = ":Telescope oldfiles" },
        { icon = "󰊄 ", key = "g", desc = "Live grep", action = ":Telescope live_grep" },
        { icon = " ", key = "s", desc = "Restore session", action = ":AutoSession restore" },
        { icon = " ", key = "c", desc = "Config", action = ":cd /etc/nixos | e flake.nix" },
        { icon = "󰩈 ", key = "q", desc = "Quit", action = ":qa" },
      },
    },
    sections = {
      { section = "header" },
      { section = "keys", gap = 1, padding = 1 },
      { section = "startup" },
      { pane = 2, icon = " ", title = "Recent files", section = "recent_files", indent = 2, padding = 1 },
      { pane = 2, icon = " ", title = "Projects", section = "projects", indent = 2, padding = 1 },
      {
        pane = 2,
        icon = " ",
        title = "Git status",
        section = "terminal",
        enabled = function()
          return Snacks.git.get_root() ~= nil
        end,
        cmd = "git status --short --branch --renames",
        height = 5,
        padding = 1,
        ttl = 300,
        indent = 3,
      },
    },
  },
})
