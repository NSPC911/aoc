[string[]]$operations = (Get-Content input) -split " " | Sort-object
$values = [System.Collections.Generic.HashSet[int]]::new()
[System.Collections.Generic.Dictionary[string, scriptblock]]$operable = @{}

function HandleOperation {
    [OutputType([scriptblock])]
    param ([string]$operation, [int]$value)
    switch -Regex ($operation) {
        "^\[(\d)\]$"       { { param ($v) [int]("$v$($matches[1])")                   }.GetNewClosure() }
        "^\[\*(\d)\]$"     { { param ($v) $v * [int]$matches[1]                       }.GetNewClosure() }
        "^\[/(\d)\]$"      { { param ($v) [math]::Floor($v / [int]$matches[1])        }.GetNewClosure() }
        "^\[(\d)->(\d)\]$" { { param ($v) [int]($v -replace $matches[1], $matches[2]) }.GetNewClosure() }
        "^\[oct\]$"        { { param ($v) [int][Convert]::ToString($v, 8)             }.GetNewClosure() }
        "^\[bksp\]$"       { { param ($v) ($v -lt 10) ? 0 : [math]::Floor($v / 10)    }.GetNewClosure() }
    }
}

# using a closure/anonymous function is better for performance since it
# it doesn't need to regex the operation every time, just once at the start
foreach ($op in $operations) {
    $operable[$op] = HandleOperation -operation $op -value 0
}

function Looper {
    param ([int]$value)
    foreach ($op in $operations) {
        $newValue = & $operable[$op] $value
        if ($newValue -lt 10000 -and $values.Add($newValue)) {
            Looper $newValue
        }
    }
}

Looper 0 0

$values | Measure-Object -Sum
