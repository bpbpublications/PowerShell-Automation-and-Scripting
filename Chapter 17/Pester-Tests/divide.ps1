function Divide-Numbers {
    param (
        [int]$a,
        [int]$b
    )

    if ($b -eq 0) {
        throw "Divide by zero is not allowed"
    }

    return $a / $b
}