[int]$dist = 0
[string]$path = "roygbv"
# it seems like -split keeps a "" at the front and back
# but i didn't want to risk it being anywhere in-between
(Get-Content input)[0].ToCharArray() | ForEach-Object {
    $current = $path[$dist % 6]
    if ($_ -eq $current) { $dist += 6 }
    else {
        while ($_ -ne $current) {
            $dist++
            $current = $path[$dist % 6]
        }
    }
}

$dist
