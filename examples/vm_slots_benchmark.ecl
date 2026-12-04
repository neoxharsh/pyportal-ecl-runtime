// Measures VM variable-slot load/store throughput.
// Uses all 64 integer slots: 58 counters plus six benchmark/control values.
let iteration = 0.0
let started = time_ms()
let elapsed = 0.0
let updatesPerSec = 0.0
let checksum = 0.0
let totalUpdates = 0.0
let v0 = 0.0
let v1 = 0.0
let v2 = 0.0
let v3 = 0.0
let v4 = 0.0
let v5 = 0.0
let v6 = 0.0
let v7 = 0.0
let v8 = 0.0
let v9 = 0.0
let v10 = 0.0
let v11 = 0.0
let v12 = 0.0
let v13 = 0.0
let v14 = 0.0
let v15 = 0.0
let v16 = 0.0
let v17 = 0.0
let v18 = 0.0
let v19 = 0.0
let v20 = 0.0
let v21 = 0.0
let v22 = 0.0
let v23 = 0.0
let v24 = 0.0
let v25 = 0.0
let v26 = 0.0
let v27 = 0.0
let v28 = 0.0
let v29 = 0.0
let v30 = 0.0
let v31 = 0.0
let v32 = 0.0
let v33 = 0.0
let v34 = 0.0
let v35 = 0.0
let v36 = 0.0
let v37 = 0.0
let v38 = 0.0
let v39 = 0.0
let v40 = 0.0
let v41 = 0.0
let v42 = 0.0
let v43 = 0.0
let v44 = 0.0
let v45 = 0.0
let v46 = 0.0
let v47 = 0.0
let v48 = 0.0
let v49 = 0.0
let v50 = 0.0
let v51 = 0.0
let v52 = 0.0
let v53 = 0.0
let v54 = 0.0
let v55 = 0.0
let v56 = 0.0
let v57 = 0.0

screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "64 VM SLOT BENCH")
screen_text_color(WHITE)
screen_text(8.0, 40.0, "Running 1000 rounds")
while (iteration < 1000.0) {
    v0 = v0 + 1.0
    v1 = v1 + 1.0
    v2 = v2 + 1.0
    v3 = v3 + 1.0
    v4 = v4 + 1.0
    v5 = v5 + 1.0
    v6 = v6 + 1.0
    v7 = v7 + 1.0
    v8 = v8 + 1.0
    v9 = v9 + 1.0
    v10 = v10 + 1.0
    v11 = v11 + 1.0
    v12 = v12 + 1.0
    v13 = v13 + 1.0
    v14 = v14 + 1.0
    v15 = v15 + 1.0
    v16 = v16 + 1.0
    v17 = v17 + 1.0
    v18 = v18 + 1.0
    v19 = v19 + 1.0
    v20 = v20 + 1.0
    v21 = v21 + 1.0
    v22 = v22 + 1.0
    v23 = v23 + 1.0
    v24 = v24 + 1.0
    v25 = v25 + 1.0
    v26 = v26 + 1.0
    v27 = v27 + 1.0
    v28 = v28 + 1.0
    v29 = v29 + 1.0
    v30 = v30 + 1.0
    v31 = v31 + 1.0
    v32 = v32 + 1.0
    v33 = v33 + 1.0
    v34 = v34 + 1.0
    v35 = v35 + 1.0
    v36 = v36 + 1.0
    v37 = v37 + 1.0
    v38 = v38 + 1.0
    v39 = v39 + 1.0
    v40 = v40 + 1.0
    v41 = v41 + 1.0
    v42 = v42 + 1.0
    v43 = v43 + 1.0
    v44 = v44 + 1.0
    v45 = v45 + 1.0
    v46 = v46 + 1.0
    v47 = v47 + 1.0
    v48 = v48 + 1.0
    v49 = v49 + 1.0
    v50 = v50 + 1.0
    v51 = v51 + 1.0
    v52 = v52 + 1.0
    v53 = v53 + 1.0
    v54 = v54 + 1.0
    v55 = v55 + 1.0
    v56 = v56 + 1.0
    v57 = v57 + 1.0
    iteration = iteration + 1.0
}
checksum = v0 + v1 + v2 + v3 + v4 + v5 + v6 + v7 + v8 + v9 + v10 + v11 + v12 + v13 + v14 + v15 + v16 + v17 + v18 + v19 + v20 + v21 + v22 + v23 + v24 + v25 + v26 + v27 + v28 + v29 + v30 + v31 + v32 + v33 + v34 + v35 + v36 + v37 + v38 + v39 + v40 + v41 + v42 + v43 + v44 + v45 + v46 + v47 + v48 + v49 + v50 + v51 + v52 + v53 + v54 + v55 + v56 + v57
elapsed = time_ms() - started
totalUpdates = 58000.0
if (elapsed > 0.0) { updatesPerSec = totalUpdates * 1000.0 / elapsed }
screen_clear(BLACK)
screen_text_color(CYAN)
screen_text(8.0, 8.0, "64 VM SLOT BENCH")
screen_text_color(WHITE)
screen_text(8.0, 44.0, "58000 variable updates")
screen_text(8.0, 76.0, "Checksum:")
screen_number(132.0, 76.0, checksum)
screen_text(8.0, 100.0, "Elapsed ms:")
screen_number(132.0, 100.0, elapsed)
screen_text(8.0, 124.0, "Updates per second:")
screen_number(132.0, 124.0, updatesPerSec)
screen_text(8.0, 286.0, "Use HOME button to return")
while (1.0) {
    wait(50.0)
}
