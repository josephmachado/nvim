vim.pack.add({
  {
    src = "https://github.com/xheisenbugx/org.nvim",
    -- Pinned to the revision in nvim-pack-lock.json (freeze plugin from updates)
    version = "6cd80221ec6487dc3656a939ed89abb5e2fe34d0",
  },
})
require("org").setup({
  org_directory = "~/org",
  agenda_files = { "~/org/**/*.org" },
  default_notes_file = "~/org/refile.org",
})
