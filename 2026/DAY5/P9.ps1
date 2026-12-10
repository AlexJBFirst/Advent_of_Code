[CmdletBinding()]
param (
    [Parameter(ValueFromPipeline, Position = 0)][String]$FILE_NAME
)


begin {
    function file_parser(
        $FILE_NAME = $FILE_NAME
    ) {
        [string]$ABSOLUTE_PATH_TO_FILE = Resolve-Path $FILE_NAME
        [array]$FILE_CONTENT = [System.IO.File]::ReadAllLines($ABSOLUTE_PATH_TO_FILE)
        [string]$line = $null
        foreach ($line in $FILE_CONTENT) {
            [array]$BUTTONS = , $line -split ' ' -replace '[\[\]]', ''
        }

        $BUTTONS, $BUTTONS.Count
    }


    function microwave_solver(
        [array]$BUTTONS,
        [array]$PATTERNS
    ) {
        [int]$PATTERNS_Length = $PATTERNS[0].Length
        [int]$SUM = 0
        [hashtable]$NUM_HASH = @{}
        foreach ($IDxs in $PATTERNS) {
            [int]$NUM = 0
            for ([int]$op = 0; $op -lt $PATTERNS_Length; $op++) {
                [int]$BUTTON_IDx = [int]"$($IDxs[$op])"
                [string]$BUTTON = $BUTTONS[$BUTTON_IDx]
                switch -Regex ($BUTTON) {
                    '^\d$' {
                        if ($NUM -eq 0) {
                            $NUM = [int]$_
                            break
                        }

                        $NUM = [int]"${NUM}$_"
                        break
                    }

                    '^[*]\d$' {
                        if ($NUM -eq 0) {
                            break
                        }

                        [int]$MULTIPLICATOR = [int]"$($_[1])"
                        $NUM *= $MULTIPLICATOR
                        break
                    }

                    '^[/]\d$' {
                        if ($NUM -eq 0) {
                            break
                        }

                        [int]$DIVISOR = [int]"$($_[1])"
                        $NUM = [System.Math]::Floor($NUM / $DIVISOR)
                        break
                    }

                    '^\d[-][>]\d$' {
                        [int]$FIRST_NUM = [int]"$($_[0])"
                        [int]$SECOND_NUM = [int]"$($_[-1])"

                        $NUM = [int]"$($NUM -replace $FIRST_NUM,$SECOND_NUM)"
                        break
                    }

                    'oct' {
                        if ($NUM -eq 0) {
                            break
                        }

                        $NUM = [int]"$([System.Convert]::ToString($NUM, 8))"
                        break
                    }

                    'bksp' {
                        if ($NUM -eq 0) {
                            break
                        }

                        $NUM_Length = "$NUM".Length
                        if ($NUM_Length -eq 1) {
                            $NUM = 0
                            break
                        }

                        $NUM = [int]"$NUM".Substring(0, $NUM_Length - 1)
                        break
                    }
                }
            }

            $NUM_HASH[$NUM] = 0
        }

        foreach ($NUM in $NUM_HASH.Keys) {
            $SUM += $NUM
        }

        $SUM
    }


    function recursion(
        [int]$GOAL,
        [int]$STOP,
        [int]$START,
        [string]$NUM
    ) {
        if ($START -ge $STOP) {
            "$NUM"
            return
        }

        for ([int]$a = 0; $a -lt $GOAL; $a++) {
            [hashtable]$recursion_args = @{
                GOAL      = $GOAL
                STOP      = $STOP
                START     = $START + 1
                NUM       = "$NUM$a"
            }

            recursion @recursion_args
        }
    }


    function patterns_creator(
        [int]$BUTTONS_COUNT,
        [int]$BASE_NUMBER = 3
    ) {
        [hashtable]$recursion_args = @{
            GOAL      = $BUTTONS_COUNT
            STOP      = $BASE_NUMBER
            START     = [int]0
        }

        $PATTERNS = recursion @recursion_args

        $PATTERNS
    }
}


process {
    [array]$BUTTONS, [int]$BUTTONS_COUNT = file_parser -FILE_NAME $FILE_NAME
    [array]$PATTERNS = patterns_creator -BUTTONS_COUNT $BUTTONS_COUNT
    [int]$SUM = microwave_solver -BUTTONS $BUTTONS -PATTERNS $PATTERNS

    Write-Host ( "The sum of every number reachable" +
        "in at most three button presses is $SUM" ) -ForegroundColor Green
}
