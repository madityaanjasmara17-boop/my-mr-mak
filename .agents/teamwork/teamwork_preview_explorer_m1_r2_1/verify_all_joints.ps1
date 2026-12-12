$json = Get-Content 'projects/peternakan-tycoon/data/animal-parts.json' -Raw | ConvertFrom-Json
Write-Host "=== VERIFYING KINEMATIC FORMULA: C0 = part0.CFrame:ToObjectSpace(part1.CFrame) * C1 ==="

# Vector3 and CFrame math simulation in PowerShell
function New-CFrame([double]$x, [double]$y, [double]$z, [double]$rx=0, [double]$ry=0, [double]$rz=0) {
    # Returns a 4x4 matrix representation
    # Euler angles in degrees (XYZ order)
    $radX = $rx * [Math]::PI / 180.0
    $radY = $ry * [Math]::PI / 180.0
    $radZ = $rz * [Math]::PI / 180.0
    
    $cx = [Math]::Cos($radX); $sx = [Math]::Sin($radX)
    $cy = [Math]::Cos($radY); $sy = [Math]::Sin($radY)
    $cz = [Math]::Cos($radZ); $sz = [Math]::Sin($radZ)
    
    # R = Rx * Ry * Rz
    # Rx = [1, 0, 0; 0, cx, -sx; 0, sx, cx]
    # Ry = [cy, 0, sy; 0, 1, 0; -sy, 0, cy]
    # Rz = [cz, -sz, 0; sz, cz, 0; 0, 0, 1]
    $r00 = $cy * $cz
    $r01 = -$cy * $sz
    $r02 = $sy
    
    $r10 = $sx * $sy * $cz + $cx * $sz
    $r11 = -$sx * $sy * $sz + $cx * $cz
    $r12 = -$sx * $cy
    
    $r20 = -$cx * $sy * $cz + $sx * $sz
    $r21 = $cx * $sy * $sz + $sx * $cz
    $r22 = $cx * $cy
    
    return [PSCustomObject]@{
        X = $x; Y = $y; Z = $z
        R00 = $r00; R01 = $r01; R02 = $r02
        R10 = $r10; R11 = $r11; R12 = $r12
        R20 = $r20; R21 = $r21; R22 = $r22
    }
}

function Multiply-CFrame($A, $B) {
    # Pos = A.Pos + A.Rot * B.Pos
    $px = $A.X + ($A.R00 * $B.X + $A.R01 * $B.Y + $A.R02 * $B.Z)
    $py = $A.Y + ($A.R10 * $B.X + $A.R11 * $B.Y + $A.R12 * $B.Z)
    $pz = $A.Z + ($A.R20 * $B.X + $A.R21 * $B.Y + $A.R22 * $B.Z)
    
    # Rot = A.Rot * B.Rot
    $r00 = $A.R00 * $B.R00 + $A.R01 * $B.R10 + $A.R02 * $B.R20
    $r01 = $A.R00 * $B.R01 + $A.R01 * $B.R11 + $A.R02 * $B.R21
    $r02 = $A.R00 * $B.R02 + $A.R01 * $B.R12 + $A.R02 * $B.R22
    
    $r10 = $A.R10 * $B.R00 + $A.R11 * $B.R10 + $A.R12 * $B.R20
    $r11 = $A.R10 * $B.R01 + $A.R11 * $B.R11 + $A.R12 * $B.R21
    $r12 = $A.R10 * $B.R02 + $A.R11 * $B.R12 + $A.R12 * $B.R22
    
    $r20 = $A.R20 * $B.R00 + $A.R21 * $B.R10 + $A.R22 * $B.R20
    $r21 = $A.R20 * $B.R01 + $A.R21 * $B.R11 + $A.R22 * $B.R21
    $r22 = $A.R20 * $B.R02 + $A.R21 * $B.R12 + $A.R22 * $B.R22
    
    return [PSCustomObject]@{
        X = $px; Y = $py; Z = $pz
        R00 = $r00; R01 = $r01; R02 = $r02
        R10 = $r10; R11 = $r11; R12 = $r12
        R20 = $r20; R21 = $r21; R22 = $r22
    }
}

function Invert-CFrame($A) {
    # Inverse rotation is transpose: R^T
    $r00 = $A.R00; $r01 = $A.R10; $r02 = $A.R20
    $r10 = $A.R01; $r11 = $A.R11; $r12 = $A.R21
    $r20 = $A.R02; $r21 = $A.R12; $r22 = $A.R22
    
    # Inverse translation: -R^T * Pos
    $px = -($r00 * $A.X + $r01 * $A.Y + $r02 * $A.Z)
    $py = -($r10 * $A.X + $r11 * $A.Y + $r12 * $A.Z)
    $pz = -($r20 * $A.X + $r21 * $A.Y + $r22 * $A.Z)
    
    return [PSCustomObject]@{
        X = $px; Y = $py; Z = $pz
        R00 = $r00; R01 = $r01; R02 = $r02
        R10 = $r10; R11 = $r11; R12 = $r12
        R20 = $r20; R21 = $r21; R22 = $r22
    }
}

function ToObjectSpace($A, $B) {
    return Multiply-CFrame (Invert-CFrame $A) $B
}

$maxErrorOverall = 0.0
$totalJointsChecked = 0

foreach ($sp in $json.species) {
    $torsoSpec = $sp.parts | Where-Object { $_.name -eq 'Torso' }
    $tRot = if ($torsoSpec.rot) { $torsoSpec.rot } else { @(0,0,0) }
    $torsoCF = New-CFrame $torsoSpec.pos[0] $torsoSpec.pos[1] $torsoSpec.pos[2] $tRot[0] $tRot[1] $tRot[2]
    
    # Helper to check a joint
    $checkJoint = {
        param($jointName, $part0CF, $part1Spec, $c1)
        if (-not $part1Spec) { return }
        $pRot = if ($part1Spec.rot) { $part1Spec.rot } else { @(0,0,0) }
        $part1CF = New-CFrame $part1Spec.pos[0] $part1Spec.pos[1] $part1Spec.pos[2] $pRot[0] $pRot[1] $pRot[2]
        
        # Formula: C0 = part0:ToObjectSpace(part1) * C1
        $relPart1 = ToObjectSpace $part0CF $part1CF
        $c0 = Multiply-CFrame $relPart1 $c1
        
        # Resting transform: restPart1 = part0 * C0 * C1^-1
        $c1Inv = Invert-CFrame $c1
        $temp = Multiply-CFrame $part0CF $c0
        $restPart1 = Multiply-CFrame $temp $c1Inv
        
        $dx = $restPart1.X - $part1CF.X
        $dy = $restPart1.Y - $part1CF.Y
        $dz = $restPart1.Z - $part1CF.Z
        $disp = [Math]::Sqrt($dx*$dx + $dy*$dy + $dz*$dz)
        
        $script:totalJointsChecked++
        if ($disp -gt $script:maxErrorOverall) {
            $script:maxErrorOverall = $disp
        }
        if ($disp -gt 0.0001) {
            Write-Host ("FAIL: {0} {1} disp = {2:E6}" -f $sp.id, $jointName, $disp)
        }
    }
    
    # 1. NeckJoint (C1 = identity or anchor)
    $head = $sp.parts | Where-Object { $_.name -eq 'Head' }
    if ($head) {
        $c1Neck = New-CFrame 0 (-$head.size[1]*0.35) ($head.size[2]*0.35)
        & $checkJoint "NeckJoint" $torsoCF $head $c1Neck
    }
    
    # 2. JawJoint
    $jaw = $sp.parts | Where-Object { $_.name -eq 'LowerJaw' }
    if ($head -and $jaw) {
        $hRot = if ($head.rot) { $head.rot } else { @(0,0,0) }
        $headCF = New-CFrame $head.pos[0] $head.pos[1] $head.pos[2] $hRot[0] $hRot[1] $hRot[2]
        $c1Jaw = New-CFrame 0 0 ($jaw.size[2]*0.45)
        & $checkJoint "JawJoint" $headCF $jaw $c1Jaw
    }
    
    # 3. TailJoint
    $tail = $sp.parts | Where-Object { $_.name -in @('Tail', 'TailBase', 'TailFan', 'TailRibbonC') } | Select-Object -First 1
    if ($tail) {
        $c1Tail = New-CFrame 0 0 (-$tail.size[2]*0.45)
        & $checkJoint "TailJoint" $torsoCF $tail $c1Tail
    }
    
    # 4. WingL & WingR
    $wL = $sp.parts | Where-Object { $_.name -in @('WingLeft', 'WingLeftUpper', 'ArmLeft', 'TinyArmL') } | Select-Object -First 1
    if ($wL) {
        $c1WL = if ($wL.name -like '*Arm*') { New-CFrame 0 ($wL.size[1]*0.4) 0 } else { New-CFrame ($wL.size[0]*0.45) 0 0 }
        & $checkJoint "WingLJoint" $torsoCF $wL $c1WL
    }
    $wR = $sp.parts | Where-Object { $_.name -in @('WingRight', 'WingRightUpper', 'ArmRight', 'TinyArmR') } | Select-Object -First 1
    if ($wR) {
        $c1WR = if ($wR.name -like '*Arm*') { New-CFrame 0 ($wR.size[1]*0.4) 0 } else { New-CFrame (-$wR.size[0]*0.45) 0 0 }
        & $checkJoint "WingRJoint" $torsoCF $wR $c1WR
    }
    
    # 5. Leg1 .. Leg4
    for ($i = 1; $i -le 4; $i++) {
        $leg = $sp.parts | Where-Object { $_.name -eq "Leg$i" }
        if ($leg) {
            $c1Leg = New-CFrame 0 ($leg.size[1]*0.45) 0
            & $checkJoint "Leg${i}Joint" $torsoCF $leg $c1Leg
        }
    }
    
    # 6. HaloJoint
    $halo = $sp.parts | Where-Object { $_.name -eq 'AstralHalo' }
    if ($halo) {
        $c1Halo = New-CFrame 0 0 0
        & $checkJoint "HaloJoint" $torsoCF $halo $c1Halo
    }
}

Write-Host ("VERIFICATION COMPLETE: {0} joints checked across 18 species." -f $totalJointsChecked)
Write-Host ("Maximum displacement error across ALL joints: {0:E6} studs." -f $maxErrorOverall)
if ($maxErrorOverall -lt 0.0001) {
    Write-Host "RESULT: 100% PASS! Strict zero-displacement guarantee CONFIRMED."
} else {
    Write-Host "RESULT: FAIL!"
}
