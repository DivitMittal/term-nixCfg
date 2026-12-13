-- ── Prefix sequences: ctrl+a is the leader ──────────────────────────────

-- Pass ctrl+a through to programs that use it themselves
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Pane splits
rex.bind("ctrl+a>v", "pane.split", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })

-- Tab management
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>r", "client.tab.rename")
rex.bind("ctrl+a>d", "client.tab.close")
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")

-- Session management (shift layer)
rex.bind("ctrl+a>shift+c", "session.new")
rex.bind("ctrl+a>shift+r", "session.rename")
rex.bind("ctrl+a>shift+d", "session.close")
rex.bind("ctrl+a>shift+n", "session.next")
rex.bind("ctrl+a>shift+p", "session.previous")

-- Tab by index (0 → tab 10)
rex.bind("ctrl+a>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+a>2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+a>3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+a>4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+a>5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+a>6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+a>7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+a>8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+a>9", "client.tab.goto", { index = 9 })
rex.bind("ctrl+a>0", "client.tab.goto", { index = 10 })

-- Pane focus
rex.bind("ctrl+a>left", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>down", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>up", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>right", "pane.focus", { direction = "right" })

-- Pane cycle
rex.bind("ctrl+a>tab", "pane.focus_next")
rex.bind("ctrl+a>shift+tab", "pane.focus_previous")

-- Config reload
rex.bind("ctrl+a>ctrl+r", "client.config.reload")

-- ── Prefix-free alt layer ────────────────────────────────────────────────

-- Tab shortcuts
rex.bind("alt+c", "client.tab.new")
rex.bind("alt+r", "client.tab.rename")
rex.bind("alt+d", "client.tab.close")
rex.bind("alt+n", "client.tab.next")
rex.bind("alt+p", "client.tab.previous")
rex.bind("alt+1", "client.tab.goto", { index = 1 })
rex.bind("alt+2", "client.tab.goto", { index = 2 })
rex.bind("alt+3", "client.tab.goto", { index = 3 })
rex.bind("alt+4", "client.tab.goto", { index = 4 })
rex.bind("alt+5", "client.tab.goto", { index = 5 })
rex.bind("alt+6", "client.tab.goto", { index = 6 })
rex.bind("alt+7", "client.tab.goto", { index = 7 })
rex.bind("alt+8", "client.tab.goto", { index = 8 })
rex.bind("alt+9", "client.tab.goto", { index = 9 })
rex.bind("alt+0", "client.tab.goto", { index = 10 })

-- Sidebar
rex.bind("alt+t", "client.sidebar.toggle")

-- Session shortcuts
rex.bind("alt+shift+c", "session.new")
rex.bind("alt+shift+r", "session.rename")
rex.bind("alt+shift+d", "session.close")
rex.bind("alt+shift+n", "session.next")
rex.bind("alt+shift+p", "session.previous")

-- ── WezTerm ctrl+b leader sequences ─────────────────────────────────────

-- Pass ctrl+b through to programs that use it themselves
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

rex.bind("ctrl+b>s", "pane.split", { direction = "down" })
rex.bind("ctrl+b>v", "pane.split", { direction = "right" })
rex.bind("ctrl+b>5", "pane.zoom")
rex.bind("ctrl+b>f", "client.find.open")
rex.bind("ctrl+b>enter", "pane.copy_mode.enter")

-- Native Rex pane navigation (not Neovim-aware)

-- ctrl+arrow: focus a Rex pane
rex.bind("ctrl+left", "pane.focus", { direction = "left" })
rex.bind("ctrl+down", "pane.focus", { direction = "down" })
rex.bind("ctrl+up", "pane.focus", { direction = "up" })
rex.bind("ctrl+right", "pane.focus", { direction = "right" })

-- alt+arrow: resize pane, replacing Rex's shell word-movement defaults
rex.bind("alt+left", "pane.resize", { direction = "left" })
rex.bind("alt+down", "pane.resize", { direction = "down" })
rex.bind("alt+up", "pane.resize", { direction = "up" })
rex.bind("alt+right", "pane.resize", { direction = "right" })
