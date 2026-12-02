[CmdletBinding()]
Param(
    [Parameter(ValueFromPipeline, Position = 0)][String]$FILE_NAME,
    [Parameter()][String]$GOAL_DEPTH = 12
)


begin {
    function nested_sum(
        [int]$CURRENT_DEPTH,
        [int]$INDEX = 0
    ) {
        [int]$MAX = 0
        [int]$MAX_INDEX = 0
        [int]$JOLTAGE_BANK_Length = $JOLTAGE_BANK.Length
        [int]$a_goal = $JOLTAGE_BANK_Length - $GOAL_DEPTH + $CURRENT_DEPTH + 1
        for ($a = $INDEX; $a -lt $a_goal; $a++) {
            [int]$N = "$($JOLTAGE_BANK[$a])"
            if ($MAX -lt $N) {
                $MAX = $N
                $MAX_INDEX = $a
            }
        }

        $CURRENT_DEPTH++
        if ($CURRENT_DEPTH -le $GOAL_DEPTH) {
            "$MAX$(nested_sum -CURRENT_DEPTH $CURRENT_DEPTH -INDEX ($MAX_INDEX+1))"
        }
    }
}


process {
    [string]$ABSOLUTE_PATH = Resolve-Path $FILE_NAME
    [Int64]$SUM = 0
    foreach ($JOLTAGE_BANK in [System.IO.File]::ReadAllLines($ABSOLUTE_PATH)) {
        $SUM += nested_sum -CURRENT_DEPTH 0
    }

    Write-Host "^^SUM is $SUM^^" -ForegroundColor Green
}
