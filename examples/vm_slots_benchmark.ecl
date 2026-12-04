// Measures VM variable-slot load/store throughput.
// Uses all 64 integer slots: 58 counters plus six benchmark/control values.
let iteration = 0
let started = time_ms()
let elapsed = 0
let updatesPerSec = 0
let checksum = 0
let totalUpdates = 0
let v0 = 0
let v1 = 0
let v2 = 0
let v3 = 0
let v4 = 0
let v5 = 0
let v6 = 0
let v7 = 0
let v8 = 0
let v9 = 0
let v10 = 0
let v11 = 0
let v12 = 0
let v13 = 0
let v14 = 0
let v15 = 0
let v16 = 0
let v17 = 0
let v18 = 0
let v19 = 0
let v20 = 0
let v21 = 0
let v22 = 0
let v23 = 0
let v24 = 0
let v25 = 0
let v26 = 0
let v27 = 0
let v28 = 0
let v29 = 0
let v30 = 0
let v31 = 0
let v32 = 0
let v33 = 0
let v34 = 0
let v35 = 0
let v36 = 0
let v37 = 0
let v38 = 0
let v39 = 0
let v40 = 0
let v41 = 0
let v42 = 0
let v43 = 0
let v44 = 0
let v45 = 0
let v46 = 0
let v47 = 0
let v48 = 0
let v49 = 0
let v50 = 0
let v51 = 0
let v52 = 0
let v53 = 0
let v54 = 0
let v55 = 0
let v56 = 0
let v57 = 0

screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "64 VM SLOT BENCH")
screen_text_color(WHITE)
screen_text(8, 40, "Running 1000 rounds")
while (iteration < 1000) {
    v0 = v0 + 1
    v1 = v1 + 1
    v2 = v2 + 1
    v3 = v3 + 1
    v4 = v4 + 1
    v5 = v5 + 1
    v6 = v6 + 1
    v7 = v7 + 1
    v8 = v8 + 1
    v9 = v9 + 1
    v10 = v10 + 1
    v11 = v11 + 1
    v12 = v12 + 1
    v13 = v13 + 1
    v14 = v14 + 1
    v15 = v15 + 1
    v16 = v16 + 1
    v17 = v17 + 1
    v18 = v18 + 1
    v19 = v19 + 1
    v20 = v20 + 1
    v21 = v21 + 1
    v22 = v22 + 1
    v23 = v23 + 1
    v24 = v24 + 1
    v25 = v25 + 1
    v26 = v26 + 1
    v27 = v27 + 1
    v28 = v28 + 1
    v29 = v29 + 1
    v30 = v30 + 1
    v31 = v31 + 1
    v32 = v32 + 1
    v33 = v33 + 1
    v34 = v34 + 1
    v35 = v35 + 1
    v36 = v36 + 1
    v37 = v37 + 1
    v38 = v38 + 1
    v39 = v39 + 1
    v40 = v40 + 1
    v41 = v41 + 1
    v42 = v42 + 1
    v43 = v43 + 1
    v44 = v44 + 1
    v45 = v45 + 1
    v46 = v46 + 1
    v47 = v47 + 1
    v48 = v48 + 1
    v49 = v49 + 1
    v50 = v50 + 1
    v51 = v51 + 1
    v52 = v52 + 1
    v53 = v53 + 1
    v54 = v54 + 1
    v55 = v55 + 1
    v56 = v56 + 1
    v57 = v57 + 1
    iteration = iteration + 1
}
checksum = v0 + v1 + v2 + v3 + v4 + v5 + v6 + v7 + v8 + v9 + v10 + v11 + v12 + v13 + v14 + v15 + v16 + v17 + v18 + v19 + v20 + v21 + v22 + v23 + v24 + v25 + v26 + v27 + v28 + v29 + v30 + v31 + v32 + v33 + v34 + v35 + v36 + v37 + v38 + v39 + v40 + v41 + v42 + v43 + v44 + v45 + v46 + v47 + v48 + v49 + v50 + v51 + v52 + v53 + v54 + v55 + v56 + v57
elapsed = time_ms() - started
totalUpdates = 58000
if (elapsed > 0) { updatesPerSec = totalUpdates * 1000 / elapsed }
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8, 8, "64 VM SLOT BENCH")
screen_text_color(WHITE)
screen_text(8, 44, "58000 variable updates")
screen_text(8, 76, "Checksum:")
screen_number(132, 76, checksum)
screen_text(8, 100, "Elapsed ms:")
screen_number(132, 100, elapsed)
screen_text(8, 124, "Updates per second:")
screen_number(132, 124, updatesPerSec)
screen_text(8, 286, "Use HOME button to return")
while (1) {
    if (touch_pressed()) {
        while (touch_pressed()) { wait(20) }
        app_menu()
    }
    wait(50)
}
