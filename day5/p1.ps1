[string[]]$operations = (Get-Content input) -split " " | Sort-object
[string[]]$starting = $operations | Where-Object { $_.length -eq 3 -or $_[1] -eq "0" }

# its probably a performance problem to continuously cast to an [int]
function HandleOperation {
    [OutputType([int])]
    param ([string]$operation, [int]$value)
    switch -Regex ($operation) {
        "^\[\d\]$"         { return [int]("$value$($operation[1])") }
        "^\[\*(\d)\]$"     { return $value * [int]$matches[1] }
        "^\[/(\d)\]$"      { return [math]::Floor($value / [int]$matches[1]) }
        "^\[(\d)->(\d)\]$" { return [int]$value -replace $matches[1], $matches[2] }
        "^\[oct\]$"        { return [int][Convert]::ToString($value, 8) }
        "^\[bksp\]$"       { return ($value -lt 10) ? 0 : [math]::Floor($value / 10)  }
    }
}

# consider commenting this out if you want to see the output
function Write-Host {}

$numbers = [System.Collections.Generic.HashSet[int]]::new()
foreach ($start in $starting) {
    [int]$num1 = HandleOperation $start 0
    write-host "0 $start $num1"
    foreach ($op1 in $operations) {
        [int]$num2 = HandleOperation $op1 $num1
        write-host "  $num1 $op1 $num2"
        foreach ($op2 in $operations) {
            [int]$num3 = HandleOperation $op2 $num2
            write-host "    $num2 $op2 $num3"
            [void]$numbers.Add($num3)
        }
    }
}

$numbers | measure-object -sum | Select-Object -expand sum

# cool stuff from today:
# sets exist, but as a dotnet object, still cool anyways
#    if you do $set.Add(1), it will return True if added, False if not.
#    to prevent it, you can cast it to [void] or $null, but [void] is cooler
#    (and also takes lesser bytes :kekw:)
# switch case supports flags! thats completely unexpected and awesome, i want
#    something like this in python lowk but anyways
#    also if you switch -regex, if you have a regex matching group (using ()),
#    you can access the matched group using $matches[1], $matches[2], etc.
#      (yeah for some reason matches is first index 1, not 0, inconsistent, but wtv)
# also make sure to follow your logs!
