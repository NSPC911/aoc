[string[]]$in = Get-Content "input"
[string]$seed = ($in[0] -split " ")[1]
[int]$start = ($in[1] -split " ")[2]
[int]$length = ($in[2] -split " ")[2]
[string[]]$password = $seed.ToCharArray()
[int]$iteration = -1
while ($password.Length -lt ($start + $length)) {
    $iteration++
    $password -join ""
    $iteration
    $new = $password[$iteration..(($iteration * 2))]
    [array]::Reverse($new)
    $password += $new
    clear-host
}
$password -join ""
$password[($start - 1)..($start + $length - 2)] -join ""
