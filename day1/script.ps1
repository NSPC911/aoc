$integers = (get-content input).split("`n").Trim()
[System.Collections.Generic.Dictionary[int, int]]$count = @{}
foreach ($int in $integers) {
    if ($count.ContainsKey($int)) { $count[$int]++ }
    else { $count[$int] = 1 }
}
$firstthree = $count.GetEnumerator() | Sort-Object -Property Value -Descending | Select-Object -First 3 -ExpandProperty Key
$firstthree[0] * $firstthree[1] * $firstthree[2]
