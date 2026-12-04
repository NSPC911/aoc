# thought I'd add a bit of comments for this
# thanks to https://github.com/acquitelol/aoc2026/blob/mistress/solutions/03/explanation.md, but i lowk didnt
# read all of it, i just saw "you can check diagonals" and this solution just clicked
# in a square like
# ```
# #..#
# ....
# ....
# #..#
# ```
# assuming `O` is your target
# ```
# O..#
# ....
# ....
# #..#
# ```
# you can just check the diagonals
# ```
# O..#
# .o..
# ..o.
# #..#
# ```
# and when you reach a tree in that diagonal, use the diff and check for the row and column trees

# also consider commenting the below if you want to see some color
function Write-Host {}

[string[]]$plane = (Get-Content input).Trim().Split("`n")
[int]$squares = 0
[int]$rows = $plane.Length
[int]$columns = $plane[0].Length
for ($row = 0; $row -lt $rows; $row++) {
    for ($col = 0; $col -lt $columns; $col++) {
        if ($plane[$row][$col] -eq "#") {
            write-host "New Tree Found: Row: $row, Col: $col" -ForegroundColor Green
            ### we need to check the diagonals for tree
            ### limited by edges, so check which is shorter for iteration
            ### -1 for iteration
            $shorter = [Math]::Min($plane.Length - $row, $plane[0].Length - $col) - 1
            for ($i = 1; $i -le $shorter; $i++) {
                if ($plane[$row + $i][$col + $i] -eq "#") {
                    write-host "Diagonal Found: Row: $($row + $i), Col: $($col + $i)" -ForegroundColor Blue
                    ### now that this is found, check the row and column for trees
                    ### if it exists, then a square is formed, we can finally add it
                    if ($plane[$row + $i][$col] -eq "#" -and $plane[$row][$col + $i] -eq "#") {
                        write-host "Square Found: Row: $row, Col: $col, Size: $i" -ForegroundColor Yellow
                        $squares++
                    }
                }
            }
        }
    }
}
$squares
