[int]$dist = 0
$preference = [string[]]@("r", "v", "b", "g", "y", "o")
# to ensure first one is 6
[int]$skipped = -1
[string[]]$code = ((Get-Content input) -split "") | Where-Object { $_ -ne "" }
foreach ($char in $preference) {
    $count = ($code | Where-Object { $_ -eq $char }).Count
    if ($count -eq 0) {
        $skipped++
        continue
    }
    $dist += 5 - $skipped
    $dist += ($count - 1) * 6
    $skipped = 0
}
$dist
