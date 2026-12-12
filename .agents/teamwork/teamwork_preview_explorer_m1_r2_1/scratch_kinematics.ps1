$json = Get-Content 'projects/peternakan-tycoon/data/animal-parts.json' -Raw | ConvertFrom-Json
Write-Host "=== WING / ARM DETAILS FOR ALL SPECIES ==="
foreach ($sp in $json.species) {
    $wL = $sp.parts | Where-Object { $_.name -in @('WingLeft', 'WingLeftUpper', 'ArmLeft', 'TinyArmL') } | Select-Object -First 1
    $wR = $sp.parts | Where-Object { $_.name -in @('WingRight', 'WingRightUpper', 'ArmRight', 'TinyArmR') } | Select-Object -First 1
    if ($wL -or $wR) {
        $wLName = if ($wL) { $wL.name } else { "none" }
        $wRName = if ($wR) { $wR.name } else { "none" }
        $rotL = if ($wL.rot) { ($wL.rot -join ',') } else { "none" }
        Write-Host ('{0,-15}: L={1,-14} pos=[{2}] rot=[{3}] | R={4,-14}' -f $sp.id, $wLName, ($wL.pos -join ','), $rotL, $wRName)
    } else {
        Write-Host ('{0,-15}: NO WINGS / ARMS' -f $sp.id)
    }
}
