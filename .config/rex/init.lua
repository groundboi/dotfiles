-- Preserve the shortcuts disabled in Rex Settings.
rex.unbind("shift+cmd+p", "client.palette.toggle")
rex.unbind("shift+cmd+,", "client.diagnostics")
rex.unbind("shift+cmd+u", "client.update.accept")
rex.unbind("shift+cmd+.", "client.notice.dismiss")
rex.unbind("cmd+r", "session.refresh")
rex.unbind("cmd+n", "session.new")
rex.unbind("shift+cmd+n", "client.window.new")
rex.unbind("shift+cmd+w", "client.window.close")
rex.unbind("cmd+w")
rex.unbind("alt+cmd+w", "client.tab.close")
rex.unbind("ctrl+tab", "client.tab.next")
rex.unbind("shift+cmd+]", "client.tab.next")
rex.unbind("shift+cmd+[", "client.tab.previous")
rex.unbind("ctrl+shift+tab", "client.tab.previous")
rex.unbind("ctrl+shift+up", "client.tab.move.backward")
rex.unbind("ctrl+shift+down", "client.tab.move.forward")
rex.unbind("cmd+k", "session.switch")
rex.unbind("cmd+]", "pane.focus_next")
rex.unbind("cmd+[", "pane.focus_previous")
rex.unbind("alt+shift+cmd+left", "pane.move.left")
rex.unbind("alt+shift+cmd+right", "pane.move.right")
rex.unbind("alt+shift+cmd+up", "pane.move.up")
rex.unbind("alt+shift+cmd+down", "pane.move.down")
rex.unbind("shift+cmd+s", "client.tab_style.toggle")
rex.unbind("shift+cmd+d", "pane.split.down")
rex.unbind("cmd+enter", "pane.split.auto")
rex.unbind("cmd+d", "pane.split.right")
rex.unbind("shift+cmd+g", "pane.go_to_directory")

-- Command palette and tabs
rex.bind("cmd+p", "client.palette.toggle")
rex.bind("cmd+n", "client.tab.next")
rex.bind("shift+cmd+n", "client.tab.previous")
rex.bind("cmd+r", "client.tab.rename")

-- Panes
rex.bind("cmd+z", "pane.zoom")

local directions = { h = "left", j = "down", k = "up", l = "right" }
for key, direction in pairs(directions) do
    rex.bind("cmd+" .. key, "pane.focus." .. direction)
    rex.bind("alt+cmd+" .. key, "pane.move", { direction = direction })
    rex.bind("shift+cmd+" .. key, "pane.resize", { direction = direction })

    -- Press Cmd+S, release Cmd, then press the direction key.
    rex.bind("cmd+s>" .. key, "pane.split", { direction = direction })
end
