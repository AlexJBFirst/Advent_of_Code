[CmdletBinding()]
Param(
    [Parameter(ValueFromPipeline)][String]$FILE_NAME
)


begin {
    function file_parser(
        [String]$FILE_NAME
    ) {
        [string]$ABSOLUTE_PATH = Resolve-Path $FILE_NAME
        [array]$FILE_CONTENT = [System.IO.File]::ReadAllLines($ABSOLUTE_PATH)
        [int]$STRING_COUNT = $FILE_CONTENT.count
        [array]$ALL_JOLTAGES_DIAGRAMS = [array[]]::new($STRING_COUNT)
        [array]$ALL_BUTTONS = [array[]]::new($STRING_COUNT)
        for ($a = 0; $a -lt $STRING_COUNT; $a++) {
            [array]$items_array = $FILE_CONTENT[$a] -split '\s'

            [System.Text.StringBuilder]$items_array_0 = [System.Text.StringBuilder]::new(
                $items_array[-1]
            )

            [int]$items_array_0_GOAL_INDEX = $items_array_0.Length - 1
            [void]$items_array_0.Remove($items_array_0_GOAL_INDEX, 1)
            [void]$items_array_0.Remove(0, 1)
            $ALL_JOLTAGES_DIAGRAMS[$a] = $items_array_0 -split ','
            [int]$items_count_goal = $items_array.Count - 2
            [array]$BUTTONS = [array[]]::new($items_count_goal)
            for ($b = 1; $b -le $items_count_goal; $b++) {
                [string]$BUTTON_string = $items_array[$b]
                [int]$BUTTON_string_Length_goal = $BUTTON_string.Length - 1
                [array]$BUTTON = @()
                for ($c = 1; $c -lt $BUTTON_string_Length_goal; $c++) {
                    [char]$BUTTON_CHAR = $BUTTON_string[$c]
                    if ($BUTTON_CHAR -eq ',') {
                        continue
                    }

                    $BUTTON += [int]"$BUTTON_CHAR"
                }

                $BUTTONS[$b - 1] = $BUTTON
            }

            $ALL_BUTTONS[$a] += $BUTTONS
        }

        $ALL_JOLTAGES_DIAGRAMS, $ALL_BUTTONS, $STRING_COUNT
    }


    function clicker(
        [array]$BUTTONS,
        [int]$CURRENT_DEPTH,
        [int]$MAX_DEPTH,
        [int]$a_init_value,
        [array]$INIT_DIAGRAM,
        [int]$DIAGRAM_Length,
        [hashtable]$ALL_PATTERNS
    ) {
        for ($a = $a_init_value; $a -lt $MAX_DEPTH; $a++) {
            [array]$TMP_JOLTAGES_DIAGRAM = $INIT_DIAGRAM.clone()
            [array]$PATTERN = [int[]]::new($DIAGRAM_Length)
            [array]$BUTTON = $BUTTONS[$a]
            [int]$BUTTON_Count = $BUTTON.Count
            for ($b = 0; $b -lt $BUTTON_Count; $b++) {
                [int]$INDEX = $BUTTON[$b]
                [int]$DIAGRAM_VALUE = $TMP_JOLTAGES_DIAGRAM[$INDEX]
                $TMP_JOLTAGES_DIAGRAM[$INDEX] = 1 + $DIAGRAM_VALUE
            }

            for ($b = 0; $b -lt $DIAGRAM_Length; $b++) {
                [int]$DIAGRAM_VALUE = $TMP_JOLTAGES_DIAGRAM[$b]
                $PATTERN[$b] = $DIAGRAM_VALUE % 2
            }

            $ALL_PATTERNS["$PATTERN"] += , @($CURRENT_DEPTH, $TMP_JOLTAGES_DIAGRAM)

            [hashtable]$clicker_args = @{
                CURRENT_DEPTH  = $CURRENT_DEPTH + 1
                MAX_DEPTH      = $MAX_DEPTH
                BUTTONS        = $BUTTONS
                a_init_value   = $a + 1
                INIT_DIAGRAM   = $TMP_JOLTAGES_DIAGRAM
                DIAGRAM_Length = $DIAGRAM_Length
                ALL_PATTERNS   = $ALL_PATTERNS
            }

            clicker @clicker_args
        }
    }


    function joltage_solver(
        [hashtable]$ALL_PATTERNS,
        [array]$JOLTAGES_DIAGRAM,
        [int]$JOLTAGES_DIAGRAM_count
    ) {
        [array]$TMP_JOLTAGES_DIAGRAM = [int[]]::new($JOLTAGES_DIAGRAM_count)
        [int]$CURRENT_SUM = 0
        for ($a = 0; $a -lt $JOLTAGES_DIAGRAM_count; $a++) {
            [int]$JOLTAGES_DIAGRAM_a = $JOLTAGES_DIAGRAM[$a]
            [int]$VALUE = $JOLTAGES_DIAGRAM_a % 2
            $TMP_JOLTAGES_DIAGRAM[$a] = $VALUE
            $CURRENT_SUM += $JOLTAGES_DIAGRAM_a
        }

        if ($CURRENT_SUM -eq 0) {
            [int]0
            return
        }

        [array]$PATTERNS = $ALL_PATTERNS["$TMP_JOLTAGES_DIAGRAM"]
        [int]$PATTERNS_count = $PATTERNS.Count
        [int]$answer = [Int16]::MaxValue
        :main for ($a = 0; $a -lt $PATTERNS_count; $a++) {
            [array]$PATTERN = $PATTERNS[$a]
            [array]$NEW_GOAL = @()
            for ($b = 0; $b -lt $JOLTAGES_DIAGRAM_count; $b++) {
                [int]$PATTERN_b = [string]$PATTERN[1][$b]
                [int]$JOLTAGES_DIAGRAM_b = $JOLTAGES_DIAGRAM[$b]
                [int]$VALUE = $JOLTAGES_DIAGRAM_b - $PATTERN_b
                if ($VALUE -lt 0) {
                    continue main
                }

                $NEW_GOAL += $VALUE / 2
            }

            [hashtable]$joltage_solver_args = @{
                ALL_PATTERNS           = $ALL_PATTERNS
                JOLTAGES_DIAGRAM       = $NEW_GOAL
                JOLTAGES_DIAGRAM_count = $JOLTAGES_DIAGRAM_count
            }

            $answer = [System.Math]::Min(
                $answer,
                ($PATTERN[0] + 2 * (joltage_solver @joltage_solver_args))
            )
        }

        $answer
    }


    function pattern_calculator(
        [array]$ALL_JOLTAGES_DIAGRAMS,
        [array]$ALL_BUTTONS,
        [int]$STRING_COUNT
    ) {
        [int]$SUM = 0
        for ($a = 0; $a -lt $STRING_COUNT; $a++) {
            [array]$JOLTAGES_DIAGRAM = $ALL_JOLTAGES_DIAGRAMS[$a]
            [int]$JOLTAGES_DIAGRAM_count = $JOLTAGES_DIAGRAM.Count
            [array]$INIT_DIAGRAM = [int[]]::new($JOLTAGES_DIAGRAM_count)
            [array]$BUTTONS = $ALL_BUTTONS[$a]
            [int]$MAX_DEPTH = $BUTTONS.Count
            [hashtable]$ALL_PATTERNS = @{}
            $ALL_PATTERNS["$INIT_DIAGRAM"] += , @(0, $INIT_DIAGRAM)

            [hashtable]$clicker_args = @{
                CURRENT_DEPTH  = 1
                MAX_DEPTH      = $MAX_DEPTH
                BUTTONS        = $BUTTONS
                a_init_value   = 0
                INIT_DIAGRAM   = $INIT_DIAGRAM
                DIAGRAM_Length = $JOLTAGES_DIAGRAM_count
                ALL_PATTERNS   = $ALL_PATTERNS
            }

            clicker @clicker_args

            [hashtable]$joltage_solver_args = @{
                ALL_PATTERNS           = $ALL_PATTERNS
                JOLTAGES_DIAGRAM       = $JOLTAGES_DIAGRAM
                JOLTAGES_DIAGRAM_count = $JOLTAGES_DIAGRAM_count
            }

            [int]$TMP_SUM = joltage_solver @joltage_solver_args

            $SUM += $TMP_SUM
            Write-Debug "$($a + 1)/$STRing_count - $TMP_SUM"
        }

        $SUM
    }
}


process {
    [array]$ALL_JOLTAGES_DIAGRAMS,
    [array]$ALL_BUTTONS,
    [int]$STRING_COUNT = file_parser -FILE_NAME $FILE_NAME

    [hashtable]$pattern_calculator_args = @{
        ALL_JOLTAGES_DIAGRAMS = $ALL_JOLTAGES_DIAGRAMS
        ALL_BUTTONS           = $ALL_BUTTONS
        STRING_COUNT          = $STRING_COUNT
    }
    [int]$SUM = pattern_calculator @pattern_calculator_args

    Write-Host (
        "The fewest button presses required to correctly " +
        "configure the joltage level counters on all of the machines: $SUM"
    ) -ForegroundColor Green
}
