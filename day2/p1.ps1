[int]$dist = 0
[string]$path = "roygbv"
# it seems like -split keeps a "" at the front and back
# but i didn't want to risk it being anywhere in-between
[string[]]$code = ((Get-Content input) -split "") | Where-Object { $_ -ne "" }

foreach ($c in $code) {
    $current = $path[$dist % 6]
    if ($c -eq $current) { $dist += 6 }
    else {
        while ($c -ne $current) {
            $dist++
            $current = $path[$dist % 6]
        }
    }
}

$dist
