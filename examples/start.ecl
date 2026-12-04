// Folder launcher. The fixed parent row remains visible on every page.
let currentFolder = launcher_state_get(0.0)
let first = launcher_state_get(1.0)
let folderTotal = 0.0
let appTotal = 0.0
let total = 0.0
let redraw = 1.0
let row = 0.0
let selected = 0.0
let childFolder = 0.0
let x = 0.0
let y = 0.0

if (!folder_valid(currentFolder)) {
    currentFolder = 0.0
    first = 0.0
    launcher_state_set(0.0, currentFolder)
    launcher_state_set(1.0, first)
}

while (1.0) {
    folderTotal = folder_count(currentFolder)
    appTotal = app_count_in(currentFolder)
    total = folderTotal + appTotal

    if (first < 0.0) { first = 0.0; launcher_state_set(1.0, first) }
    if (total > 0.0) {
        if (first >= total) { first = ((total - 1.0) / 7.0) * 7.0; launcher_state_set(1.0, first) }
    } else { first = 0.0; launcher_state_set(1.0, first) }

    if (redraw) {
        screen_clear(BLACK)
        screen_text_color(CYAN)
        screen_text(8.0, 6.0, "ECL APP LAUNCHER")
        screen_text_color(WHITE)
        screen_text(8.0, 25.0, "Folder:")
        folder_title(currentFolder, 54.0, 25.0)
        screen_text(174.0, 8.0, "Items:")
        screen_number(211.0, 8.0, total)

        screen_rect(10.0, 46.0, 220.0, 26.0, BLUE)
        if (currentFolder > 0.0) { screen_text(20.0, 53.0, "..  Parent folder") }
        else { screen_text(20.0, 53.0, "..  Root folder") }

        if (total == 0.0) {
            screen_text(8.0, 96.0, "This folder is empty")
        } else {
            row = 0.0
            while (row < 7.0) {
                selected = first + row
                if (selected < folderTotal) {
                    folder_draw(currentFolder, selected, 12.0, 80.0 + row * 30.0)
                } else {
                    if (selected < total) {
                        app_draw_in(currentFolder, selected - folderTotal, 12.0, 80.0 + row * 30.0)
                    }
                }
                row = row + 1.0
            }
        }

        screen_rect(6.0, 290.0, 106.0, 27.0, 8452.0)
        screen_rect(128.0, 290.0, 106.0, 27.0, 8452.0)
        screen_text(28.0, 298.0, "< PREV")
        screen_text(155.0, 298.0, "NEXT >")
        redraw = 0.0
    }

    if (touch_just_pressed()) {
        x = touch_x()
        y = touch_y()
        if (y >= 46.0) {
            if (y < 76.0) {
                if (currentFolder > 0.0) { currentFolder = folder_parent(currentFolder) }
                first = 0.0
                launcher_state_set(0.0, currentFolder)
                launcher_state_set(1.0, first)
                redraw = 1.0
            } else {
                if (y >= 288.0) {
                    if (x < 120.0) {
                        if (first >= 7.0) { first = first - 7.0; launcher_state_set(1.0, first); redraw = 1.0 }
                    } else {
                        if (first + 7.0 < total) { first = first + 7.0; launcher_state_set(1.0, first); redraw = 1.0 }
                    }
                } else {
                    if (y >= 80.0) {
                        selected = first + (y - 80.0) / 30.0
                        if (selected < folderTotal) {
                            childFolder = folder_id(currentFolder, selected)
                            if (childFolder >= 0.0) {
                                currentFolder = childFolder
                                first = 0.0
                                launcher_state_set(0.0, currentFolder)
                                launcher_state_set(1.0, first)
                                redraw = 1.0
                            }
                        } else {
                            if (selected < total) {
                                launcher_state_set(0.0, currentFolder)
                                launcher_state_set(1.0, first)
                                app_run_in(currentFolder, selected - folderTotal)
                                redraw = 1.0
                            }
                        }
                    }
                }
            }
        }
    }
    wait(25.0)
}
