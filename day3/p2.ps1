# i took a small look at https://github.com/acquitelol/aoc2026/blob/mistress/solutions/03/explanation.md
# lets see how it goes

[string[]]$plane = (Get-Content input).Trim().Split("`n")
[int]$squares = 0
[int]$rows = $plane.Length
[int]$columns = $plane[0].Length
[System.Tuple[int, int][]]$trees = @()
for ($row = 0; $row -lt $rows; $row++) {
    for ($col = 0; $col -lt $columns; $col++) {
        if ($plane[$row][$col] -eq "#") {
            $trees += [System.Tuple[int, int]]::new($row, $col)
        }
    }
}

function Get-Point {
    param ([int]$row, [int]$col)
    if (
        ($row -lt 0 -or $row -ge $rows) -or
        ($col -lt 0 -or $col -ge $columns)
    ) { return $null }
    return $plane[$row][$col]
}

foreach ($targettree in $trees) {
    foreach ($tree in $trees) {
        if ($targettree -ne $tree) {
            $dr = $tree.Item1 - $targettree.Item1
            $dc = $tree.Item2 - $targettree.Item2

            if (
                ((Get-Point ($targettree.Item1 + $dc) ($targettree.Item2 - $dr)) -eq "#") -and
                ((Get-Point ($tree.Item1 + $dc) ($tree.Item2 - $dr)) -eq "#")
            ) { $squares++ }

            # literally unnecessary check
            # if (
            #     ((Get-Point ($targettree.Item1 - $dc) ($targettree.Item2 + $dr)) -eq "#") -and
            #     ((Get-Point ($tree.Item1 - $dc) ($tree.Item2 + $dr)) -eq "#")
            # ) { $squares++ }
        }
    }
}

$squares / 4

# notes from this part:
# dont check the $trees for a point, thats just a waste of time, check the $plane itself
# tuples exist apparently (the type hint is cool af)
# there could probably be a way to do this without checking every tree against every
# other tree, but i dont wanna do that yet, maybe gpt 6.2 astra xhigh can help trust
