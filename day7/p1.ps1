$codes = [string[]](Get-Content "input")
$positions = [System.Collections.Generic.Dictionary[string, System.Tuple[int, int]]]::new()

function ParseLine {
    [OutputType([bool])]
    param([string]$line)
    switch -Regex ($line) {
        '(\w+) is at (\d+),(\d+)'{
            $positions[$matches[1]] = [System.Tuple[int, int]]::new([int]$matches[2], [int]$matches[3])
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

while (-not $positions.ContainsKey('SHOVEL')) {
    $newcodes = @()
    foreach ($code in $codes) {
        if (-not (ParseLine $code)) {
            $newcodes += $code
        }
    }
    $codes = $newcodes
}
$positions['SHOVEL']
