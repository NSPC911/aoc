$codes = [string[]](Get-Content "input")
$positions = [System.Collections.Generic.Dictionary[string, System.Tuple[int, int]]]::new()

function ParseLine {
    [OutputType([bool])]
    param([string]$line)
    switch -Regex ($line) {
        '(\w+) is at (\d+),(\d+)'{
            $positions[$matches[1]] = [System.Tuple[int, int]]::new(
                [int]$matches[2],
                [int]$matches[3]
            )
        }
        '(\w+) is ([^,]+),([^\s]+) from (\w+)' {
            $reference = $positions[$matches[4]]
            $target = $positions[$matches[1]]
            if ($null -eq $reference -and $null -eq $target) {
                return $false
            } elseif ($null -eq $target) {
                $positions[$matches[1]] = [System.Tuple[int, int]]::new(
                    $reference.Item1 + [int]$matches[2],
                    $reference.Item2 + [int]$matches[3]
                )
            } elseif ($null -eq $reference) {
                $positions[$matches[4]] = [System.Tuple[int, int]]::new(
                    $target.Item1 - [int]$matches[2],
                    $target.Item2 - [int]$matches[3]
                )
            } else {
                $positions[$matches[1]] = [System.Tuple[int, int]]::new(
                    $reference.Item1 + [int]$matches[2],
                    $reference.Item2 + [int]$matches[3]
                )
            }
        }
        '(\w+) is between (\w+) and (\w+)' {
            $ref1 = $positions[$matches[2]]
            $ref2 = $positions[$matches[3]]
            $target = $positions[$matches[1]]
            if (
                ($null -eq $ref1 -and $null -eq $ref2) -or
                ($null -eq $ref1 -and $null -eq $target) -or
                ($null -eq $ref2 -and $null -eq $target)
            ) {
                return $false
            } elseif ($null -eq $target) {
                $positions[$matches[1]] = [System.Tuple[int, int]]::new(
                    [math]::Round(($ref1.Item1 + $ref2.Item1) / 2),
                    [math]::Round(($ref1.Item2 + $ref2.Item2) / 2)
                )
            } elseif ($null -eq $ref1) {
                $positions[$matches[2]] = [System.Tuple[int, int]]::new(
                    (2 * $target.Item1) - $ref2.Item1,
                    (2 * $target.Item2) - $ref2.Item2
                )
            } elseif ($null -eq $ref2) {
                $positions[$matches[3]] = [System.Tuple[int, int]]::new(
                    (2 * $target.Item1) - $ref1.Item1,
                    (2 * $target.Item2) - $ref1.Item2
                )
            }
        }
    }
    return $true
}
[int]$lastlength = -1
while ($lastlength -ne $codes.length) {
    $lastlength = $codes.length
    $newcodes = @()
    foreach ($code in $codes) {
        if (-not (ParseLine $code)) {
            $newcodes += $code
        }
    }
    $codes = $newcodes
}

# now we need to handle unknowns
$relatives = @()
$middles = @()
$codes | ForEach-Object {
    if ($_ -match '(\w+) is ([^,]+),([^\s]+) from (\w+)') {
        $xoffset = [int]$matches[2]
        if ($xoffset -lt 0) {
            $relatives += [PSCustomObject]@{
                Target = $matches[4]
                XOffset = 0 - [int]$matches[2]
                YOffset = 0 - [int]$matches[3]
                Reference = $matches[1]
            }
        } else {
            $relatives += [PSCustomObject]@{
                Target = $matches[1]
                XOffset = [int]$matches[2]
                YOffset = [int]$matches[3]
                Reference = $matches[4]
            }
        }
    } elseif ($_ -match '(\w+) is between (\w+) and (\w+)') {
        $middles += [PSCustomObject]@{
            Target = $matches[1]
            Reference1 = $matches[2]
            Reference2 = $matches[3]
        }
    }
}

$eqoffsets = [System.Tuple[PSCustomObject, PSCustomObject][]]
for ($i = 0; $i -lt $relatives.Count; $i++) {
    $target = $relatives[$i].Target
    for ($j = $i + 1; $j -lt $relatives.Count; $j++) {
        $other = $relatives[$j].Target
        if ($target.XOffset -eq $other.XOffset -and $target.YOffset -eq $other.YOffset) {
            $eqoffsets += [System.Tuple[PSCustomObject, PSCustomObject]]::new(
                $target, $other
            )
        }
    }
}

exit 1
