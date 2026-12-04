// Folder-based app launcher. Apps can be organized in nested /apps folders.
let currentFolder = launcher_state_get(0)
let first = launcher_state_get(1)
let folderTotal = 0
let appTotal = 0
let total = 0
let redraw = 1
let row = 0
let selected = 0
let childFolder = 0

if (!folder_valid(currentFolder)) {
    currentFolder = 0
    first = 0
    launcher_state_set(0, currentFolder)
    launcher_state_set(1, first)
}

while (1) {
    folderTotal = folder_count(currentFolder)
    appTotal = app_count_in(currentFolder)
    total = folderTotal + appTotal

    if (first < 0) { first = 0; launcher_state_set(1, first) }
    if (total > 0) {
        if (first >= total) { first = ((total - 1) / 8) * 8; launcher_state_set(1, first) }
    }

    if (redraw) {
        screen_clear(BLACK)
        screen_text_color(CYAN)
        screen_text(8, 6, "ECL APP LAUNCHER")
        screen_text_color(WHITE)
        screen_text(8, 25, "Folder:")
        folder_title(currentFolder, 54, 25)
        screen_rect(188, 20, 44, 24, BLUE)
        screen_text(196, 26, "UP")
        screen_text(174, 8, "Items:")
        screen_number(211, 8, total)

        if (total == 0) {
            screen_text(8, 72, "This folder is empty")
        } else {
            row = 0
            while (row < 8) {
                selected = first + row
                if (selected < folderTotal) {
                    folder_draw(currentFolder, selected, 12, 50 + row * 30)
                } else {
                    if (selected < total) {
                        app_draw_in(currentFolder, selected - folderTotal, 12, 50 + row * 30)
                    }
                }
                row = row + 1
            }
        }

        screen_rect(6, 290, 106, 27, 8452)
        screen_rect(128, 290, 106, 27, 8452)
        screen_text(28, 298, "< PREV")
        screen_text(155, 298, "NEXT >")
        redraw = 0
    }

    if (touch_pressed()) {
        let x = touch_x()
        let y = touch_y()
        while (touch_pressed()) { wait(20) }

        if (y < 48) {
            if (x >= 180) {
                if (currentFolder > 0) {
                    currentFolder = folder_parent(currentFolder)
                    first = 0
                    launcher_state_set(0, currentFolder)
                    launcher_state_set(1, first)
                    redraw = 1
                }
            }
        } else {
            if (y >= 288) {
                if (x < 120) {
                    if (first >= 8) {
                        first = first - 8
                        launcher_state_set(1, first)
                        redraw = 1
                    }
                } else {
                    if (first + 8 < total) {
                        first = first + 8
                        launcher_state_set(1, first)
                        redraw = 1
                    }
                }
            } else {
                if (y >= 48) {
                    selected = first + (y - 48) / 30
                    if (selected < folderTotal) {
                        childFolder = folder_id(currentFolder, selected)
                        if (childFolder >= 0) {
                            currentFolder = childFolder
                            first = 0
                            launcher_state_set(0, currentFolder)
                            launcher_state_set(1, first)
                            redraw = 1
                        }
                    } else {
                        if (selected < total) {
                            launcher_state_set(0, currentFolder)
                            launcher_state_set(1, first)
                            app_run_in(currentFolder, selected - folderTotal)
                            redraw = 1
                        }
                    }
                }
            }
        }
        // Remove the global touch marker after a tap by repainting the list.
        redraw = 1
    }
    wait(35)
}
