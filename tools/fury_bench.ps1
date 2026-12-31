param([ValidateSet('desktop','apk')][string]$Target='desktop',[string]$Godot='godot')
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$bench = Join-Path $root 'tmp/fury/bench'
New-Item -ItemType Directory -Force $bench | Out-Null
Copy-Item -Path "$root/game/*" -Destination $bench -Recurse -Force
Copy-Item -LiteralPath "$PSScriptRoot/fury_bench.gd" -Destination "$bench/probe.gd"
$scene = @"
[gd_scene load_steps=2 format=3]
[ext_resource path="res://probe.gd" type="Script" id="1"]
[node name="Bench" type="Node"]
script = ExtResource("1")
"@
$utf8 = [Text.UTF8Encoding]::new($false)
[IO.File]::WriteAllText("$bench/probe.tscn",$scene,$utf8)
$ini=[IO.File]::ReadAllText("$bench/project.godot").Replace('res://fury/launch.tscn','res://probe.tscn').Replace('PirateFuryPrototype','PirateFuryProbe')
[IO.File]::WriteAllText("$bench/project.godot",$ini,$utf8)
$presets=[IO.File]::ReadAllText("$bench/export_presets.cfg").Replace('vn.sanho.piratefury.prototype','vn.sanho.piratefury.bench')
[IO.File]::WriteAllText("$bench/export_presets.cfg",$presets,$utf8)
if ($Target -eq 'apk') {
    & $Godot --headless --path $bench --export-debug Android ../bench.apk
} else {
    & $Godot --path $bench --resolution 540x1110 --position 3100,40 --audio-driver Dummy --quit-after 550
}
exit $LASTEXITCODE
