function Test-Code {
    [OutputType([int])]
    param([string]$code)
    for ($i = 0; $i -le $code.length; $i++) {
        [string[]]$chunks = for ($j = 0; $j -lt $code.length; $j += ($i + 1)) {
            $code.Substring($j, [Math]::Min($i + 1, $code.length - $j))
        }
        [string[]]$preferred = ("?" * ($i + 1)).ToCharArray()
        [bool]$allmatch = $true
        foreach ($chunk in $chunks) {
            if ($chunk.Length -ne ($i + 1)) {
                # last chunk is shorter than the rest, so we can add wildcards to it
                $chunk = $chunk + ("?" * ($i - $chunk.Length))
            }
            [string[]]$achunk = $chunk.ToCharArray()
            foreach ($pair in [System.Linq.Enumerable]::Zip($achunk, $preferred, [int[]](0..($i)))) {
                if ($pair.Item1 -eq $pair.Item2) {
                    continue
                } elseif ($pair.Item1 -eq "?" -and $pair.Item2 -ne "?") {
                    continue
                }
                elseif ($pair.Item1 -ne $pair.Item2 -and $pair.Item2 -ne "?") {
                    $allmatch = $false
                    break
                } elseif ($pair.Item1 -ne "?" -and $pair.Item2 -eq "?") {
                    $preferred[$pair.Item3] = $pair.Item1
                }
            }
        }
        if ($allmatch) {
            return $i + 1
        }
    }
    throw "No match found for code $code"
}

# yeah so the way to solve p2 is just add another bracket and join the lines together
(-join (Get-Content input)) | Where-Object { $_ -ne "" } | ForEach-Object {
    Test-Code $_
} | Measure-Object -Sum | Select-Object -Expand Sum
