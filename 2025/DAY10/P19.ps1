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
        [array]$ALL_LIGHT_DIAGRAMS = [string[]]::new($STRING_COUNT)
        [array]$ALL_BUTTONS = [array[]]::new($STRING_COUNT)
        for ($a = 0; $a -lt $STRING_COUNT; $a++) {
            [array]$items_array = $FILE_CONTENT[$a] -split '\s'

            [System.Text.StringBuilder]$items_array_0 = [System.Text.StringBuilder]::new(
                $items_array[0]
            )

            [int]$items_array_0_GOAL_INDEX = $items_array_0.Length - 1
            [void]$items_array_0.Remove($items_array_0_GOAL_INDEX, 1)
            [void]$items_array_0.Remove(0, 1)
            [void]$items_array_0.Replace('.', [int]0)
            [void]$items_array_0.Replace('#', [int]1)
            $ALL_LIGHT_DIAGRAMS[$a] = "$items_array_0"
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

        $ALL_LIGHT_DIAGRAMS, $ALL_BUTTONS, $STRING_COUNT
    }


    function clicker (
        [string]$LIGHT_DIAGRAM,
        [int]$LIGHT_DIAGRAM_count,
        [array]$BUTTONS,
        [int]$BUTTONS_count,
        [int]$DEPTH,
        [int]$a_init_value,
        [hashtable]$CHECK
    ) {
        for ($a = $a_init_value; $a -lt $BUTTONS_count; $a++) {
            if ($DEPTH -ge $CHECK[0]) {
                return
            }

            [System.Text.StringBuilder]$TMP_LIGHT_DIAGRAM = [System.Text.StringBuilder]::new(
                $LIGHT_DIAGRAM
            )

            [array]$BUTTON = $BUTTONS[$a]
            [int]$BUTTON_Count = $BUTTON.Count
            for ($b = 0; $b -lt $BUTTON_Count; $b++) {
                [int]$INDEX = $BUTTON[$b]
                [int]$VALUE = [string]$TMP_LIGHT_DIAGRAM[$INDEX]
                $TMP_LIGHT_DIAGRAM[$INDEX] = "$(1 - $VALUE)"
            }

            if ([int]"$TMP_LIGHT_DIAGRAM" -eq 0) {
                $CHECK[0] = $DEPTH
            }

            [hashtable]$clicker_args = @{
                LIGHT_DIAGRAM       = "$TMP_LIGHT_DIAGRAM"
                LIGHT_DIAGRAM_count = $LIGHT_DIAGRAM_count
                BUTTONS             = $BUTTONS
                BUTTONS_count       = $BUTTONS_count
                DEPTH               = $DEPTH + 1
                a_init_value        = $a + 1
                CHECK               = $CHECK
            }

            clicker @clicker_args
        }
    }


    function light_diagram_solver(
        [array]$ALL_LIGHT_DIAGRAMS,
        [array]$ALL_BUTTONS,
        [int]$STRING_COUNT
    ) {
        [int]$SUM = 0
        #I’ve used a hash table here because it’s quicker than using the ‘ref’
        #of an [int] - 'simple' variable, or passing that variable to a recursive function,
        #and work with returned value from it.
        #I could also have simply used the ‘$script:’ scope, but I decided to do it this way.
        [hashtable]$CHECK = @{}
        for ($a = 0; $a -lt $STRING_COUNT; $a++) {
            [string]$LIGHT_DIAGRAM = $ALL_LIGHT_DIAGRAMS[$a]
            [int]$LIGHT_DIAGRAM_count = $LIGHT_DIAGRAM.Length
            [array]$BUTTONS = $ALL_BUTTONS[$a]
            [int]$BUTTONS_count = $BUTTONS.count
            $CHECK[0] = $BUTTONS_count - 1

            [hashtable]$clicker_args = @{
                LIGHT_DIAGRAM       = $LIGHT_DIAGRAM
                LIGHT_DIAGRAM_count = $LIGHT_DIAGRAM_count
                BUTTONS             = $BUTTONS
                BUTTONS_count       = $BUTTONS_count
                DEPTH               = 0
                a_init_value        = 0
                CHECK               = $CHECK
            }

            clicker @clicker_args

            $SUM += $CHECK[0] + 1
        }

        $SUM
    }
}


process {
    [array]$ALL_LIGHT_DIAGRAMS,
    [array]$ALL_BUTTONS,
    [int]$STRING_COUNT = file_parser -FILE_NAME $FILE_NAME

    [hashtable]$light_diagram_solver_args = @{
        ALL_LIGHT_DIAGRAMS = $ALL_LIGHT_DIAGRAMS
        ALL_BUTTONS        = $ALL_BUTTONS
        STRING_COUNT       = $STRING_COUNT
    }
    $SUM = light_diagram_solver @light_diagram_solver_args

    Write-Host (
        "The fewest button presses required to correctly " +
        "configure the indicator lights on all of the machines is: $SUM"
    ) -ForegroundColor Green
}