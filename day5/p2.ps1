[string[]]$operations = (Get-Content input) -split " " | Sort-object
$values = [System.Collections.Generic.HashSet[int]]::new()
[System.Collections.Generic.Dictionary[string, scriptblock]]$operable = @{}
$checking = [System.Collections.Generic.Stack[int]]::new()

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

$checking.Push(0)
while ($checking.Count -gt 0) {
    $value = $checking.pop()
    foreach ($op in $operations) {
        $newValue = & $operable[$op] $value
        if ($newValue -lt 10000 -and $values.Add($newValue)) {
            $checking.push($newValue)
        }
    }
}


$values | Measure-Object -Sum

# Okay this was a very interesting speedup. So previously, what I had was the
# function Looper {
#     param ([int]$value)
#     foreach ($op in $operations) {
#         $newValue = & $operable[$op] $value
#         if ($newValue -lt 10000 -and $values.Add($newValue)) {
#             Looper $newValue
#         }
#     }
# }
# Looper 0 0
# function but then this was shit because it can enter depth 3000 at max, so preferably don't do that
# since we are already checking if a value already exists, and it is very likely that a value will exist
# nesting that many times is useless since multiple multiple values will point to the same new value
# using a stack for it means the value will likely only appear once in the stack

# what have i just yapped...
