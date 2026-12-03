$integers = (get-content input).split("`n").Trim()
[System.Collections.Generic.Dictionary[int, int]]$count = @{}
foreach ($int in $integers) {
    if ($count.ContainsKey($int)) { $count[$int]++ }
    else { $count[$int] = 1 }
}
# basically to solve p2, instead of -First, you use -Last :kekw:
$firstthree = $count.GetEnumerator() | Sort-Object -Property Value -Descending | Select-Object -Last 3 -ExpandProperty Key
$firstthree[0] * $firstthree[1] * $firstthree[2]
