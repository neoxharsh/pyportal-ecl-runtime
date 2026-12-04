$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Examples = Join-Path $Root 'examples'
$Output = Join-Path $Root 'build/sdcard-final'
$Apps = Join-Path $Output 'apps'
New-Item -ItemType Directory -Force -Path $Apps | Out-Null
$Compiler = Join-Path $PSScriptRoot 'eclc.py'
& python (Join-Path $PSScriptRoot 'generate-image-demo-assets.py')
if ($LASTEXITCODE -ne 0) { throw 'Failed to generate image demo assets' }
Copy-Item (Join-Path $Examples 'calibration.txt') (Join-Path $Output 'calibration.txt') -Force
Copy-Item (Join-Path $Examples 'wifi.example.txt') (Join-Path $Output 'wifi.example.txt') -Force
Get-ChildItem $Apps -File -Filter '*.ecb' | Remove-Item -Force
Get-ChildItem $Apps -Recurse -File -Filter '*.ecb' | Remove-Item -Force
$CategoryByName = @{
    'analog_light' = 'hardware'; 'array_random_analog' = 'hardware'; 'blink' = 'hardware'
    'neopixel' = 'hardware'; 'sensor_logger' = 'hardware'; 'speaker' = 'hardware'; 'temperature' = 'hardware'
    'bounce' = 'display'; 'display' = 'display'; 'fractal_benchmark' = 'display'; 'image_demo' = 'display'; 'pyportal_check' = 'display'
    'calculator' = 'tools'; 'dice' = 'tools'; 'dashboard' = 'tools'; 'display_settings' = 'tools'; 'float_math' = 'math'
    'file_demo' = 'storage'; 'file_readback' = 'storage'
    'wifi_http' = 'network'; 'wifi_json_api' = 'network'
    'ble_scanner' = 'network'; 'ble_uart_peripheral' = 'network'
    'cooperative_tasks' = 'system'; 'performance' = 'system'; 'usb_serial' = 'system'; 'vm_slots_benchmark' = 'system'
    'touch_calibrate' = 'touch'; 'touch_draw' = 'touch'; 'touch_monitor' = 'touch'
    'interactive_physics' = 'physics'; 'interactive_math' = 'math'; 'game_of_life' = 'games'
    'i2c_scanner' = 'hardware'; 'spi_loopback' = 'hardware'; 'uart_loopback' = 'hardware'
    'neopixel_selector' = 'hardware'; 'serial_send_receive' = 'hardware'; 'coop_task_suite' = 'system'
    'wifi_ap_scanner' = 'network'; 'wifi_http_poll' = 'network'; 'wifi_status' = 'network'
    'wifi_weather' = 'network'; 'kolkata_clock' = 'network'; 'random_web_image' = 'network'
    'image_gallery' = 'display'; 'usb_serial_chat' = 'system'; 'keyboard_demo' = 'tools'
    'orientation_demo' = 'system'; 'smooth_color' = 'display'; 'coop_sensor_fast' = 'system'
    'gui_components' = 'tools'
    'usb_flash_drive' = 'tools'
    'coop_network_sensor' = 'network'
    'math_voronoi' = 'math'; 'math_pascal_explorer' = 'math'; 'math_sieve_interactive' = 'math'
    'math_fibonacci_explorer' = 'math'; 'math_number_theory' = 'math'; 'math_probability' = 'math'
    'math_geometry' = 'math'; 'math_matrix_visualizer' = 'math'; 'math_graph_theory' = 'math'
    'math_sort_visualizer' = 'math'; 'math_binary_hex' = 'math'; 'math_conics' = 'math'
    'physics_particle_sandbox' = 'physics'; 'physics_fluid_grid' = 'physics'
    'physics_pendulum_interactive' = 'physics'; 'physics_target_game' = 'physics'
    'physics_bouncing_ball' = 'physics'; 'physics_projectile' = 'physics'; 'physics_spring' = 'physics'
    'physics_collisions' = 'physics'; 'physics_gas' = 'physics'; 'physics_wave' = 'physics'
    'math_ulam_spiral' = 'math'; 'math_sieve' = 'math'; 'math_pascal' = 'math'
    'math_lissajous' = 'math'; 'math_euclidean' = 'math'; 'math_fourier_series' = 'math'
}
Get-ChildItem $Examples -File -Filter '*.ecl' | ForEach-Object {
    $Name = if ($_.BaseName -eq 'start') { 'start' } else { $_.BaseName.ToLowerInvariant().Replace('_','-') }
    if ($Name -eq 'start') {
        $Destination = Join-Path $Output 'start.ecb'
    } else {
        $Category = $CategoryByName[$_.BaseName.ToLowerInvariant()]
        if (-not $Category) { $Category = 'misc' }
        $CategoryPath = Join-Path $Apps $Category
        New-Item -ItemType Directory -Force -Path $CategoryPath | Out-Null
        $Destination = Join-Path $CategoryPath ($Name + '.ecb')
    }
    & python $Compiler $_.FullName -o $Destination
    if ($LASTEXITCODE -ne 0) { throw "Failed to compile $($_.Name)" }
}
$Gallery = Join-Path $Examples 'display_gallery'
Get-ChildItem $Gallery -File -Filter '*.ecl' | ForEach-Object {
    $DisplayPath = Join-Path $Apps 'display'
    New-Item -ItemType Directory -Force -Path $DisplayPath | Out-Null
    $Destination = Join-Path $DisplayPath ('gallery-' + $_.BaseName.ToLowerInvariant().Replace('_','-') + '.ecb')
    & python $Compiler $_.FullName -o $Destination
    if ($LASTEXITCODE -ne 0) { throw "Failed to compile $($_.Name)" }
}
$Archive = Join-Path $Root 'build/pyportal-app-bundle.zip'
if (Test-Path $Archive) { Remove-Item -LiteralPath $Archive -Force }
Compress-Archive -Path (Join-Path $Output '*') -DestinationPath $Archive -Force
Write-Host "SD bundle ready: $Output"
Write-Host "ZIP bundle ready: $Archive"
