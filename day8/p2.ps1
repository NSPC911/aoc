[string[]]$in = Get-Content "input"
[string]$seed = ($in[0] -split " ")[1]
[int64]$start = ($in[1] -split " ")[2]
# this obviously doesn't work well
$start += 100000000000000
[int]$length = ($in[2] -split " ")[2]
[string[]]$password = $seed.ToCharArray()
[int]$iteration = -1
while ($password.Length -lt ($start + $length)) {
    $iteration++
    $new = $password[$iteration..(($iteration * 2))]
    [array]::Reverse($new)
    $password += $new
}
$password -join ""
$password[($start - 1)..($start + $length - 2)] -join ""
