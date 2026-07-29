Param(
  [Parameter(ValueFromPipeline, Position = 0)][String]$FILE_NAME
)

[string]$GREEN = "`e[32m"
[string]$RESET = "`e[0m"

function file_parser([String]$FILE_NAME) {
  [string]$ABSOLUTE_PATH = Resolve-Path $FILE_NAME
  [array]$FILE_CONTENT = [System.IO.File]::ReadAllLines($ABSOLUTE_PATH)
  [int]$STRING_COUNT = $FILE_CONTENT.count
  [array]$ALL_LIGHT_DIAGRAMS = [string[]]::new($STRING_COUNT)
  [array]$ALL_BUTTONS = [array[]]::new($STRING_COUNT)
  for ($a = 0; $a -lt $STRING_COUNT; $a++) {
    [array]$items_array = $FILE_CONTENT[$a] -split '\s'
    [System.Text.StringBuilder]$items_array_0 = [System.Text.StringBuilder]::new($items_array[0])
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
        if ($BUTTON_CHAR -eq ',') { continue }

        $BUTTON += [int]"$BUTTON_CHAR"
      }

      $BUTTONS[$b - 1] = $BUTTON
    }

    $ALL_BUTTONS[$a] += $BUTTONS
  }

  return $ALL_LIGHT_DIAGRAMS, $ALL_BUTTONS, $STRING_COUNT
}

function light_diagram_solver([array]$ALL_LIGHT_DIAGRAMS, [array]$ALL_BUTTONS, [int]$STRING_COUNT) {
  function clicker([string]$LIGHT_DIAGRAM, [int]$LIGHT_DIAGRAM_count, [array]$BUTTONS, [int]$BUTTONS_count, [int]$DEPTH, [int]$a_init_value) {
    if ($DEPTH -ge $Script:CHECK) { return }

    for ($a = $a_init_value; $a -lt $BUTTONS_count; $a++) {
      if ($DEPTH -ge $Script:CHECK) { return }
      
      [System.Text.StringBuilder]$TMP_LIGHT_DIAGRAM = [System.Text.StringBuilder]::new($LIGHT_DIAGRAM)
      [array]$BUTTON = $BUTTONS[$a]
      [int]$BUTTON_Count = $BUTTON.Count
      for ($b = 0; $b -lt $BUTTON_Count; $b++) {
        [int]$INDEX = $BUTTON[$b]
        [int]$VALUE = [string]$TMP_LIGHT_DIAGRAM[$INDEX]
        $TMP_LIGHT_DIAGRAM[$INDEX] = "$(1 - $VALUE)"
      }
      
      if (-not [int]"$TMP_LIGHT_DIAGRAM") { $Script:CHECK = $DEPTH }

      clicker -LIGHT_DIAGRAM "$TMP_LIGHT_DIAGRAM" `
        -LIGHT_DIAGRAM_count $LIGHT_DIAGRAM_count `
        -BUTTONS $BUTTONS `
        -BUTTONS_count $BUTTONS_count `
        -DEPTH ($DEPTH + 1) `
        -a_init_value ($a + 1)
    }
  }
  
  [int]$SUM = 0
  for ($a = 0; $a -lt $STRING_COUNT; $a++) {
    [string]$LIGHT_DIAGRAM = $ALL_LIGHT_DIAGRAMS[$a]
    [int]$LIGHT_DIAGRAM_count = $LIGHT_DIAGRAM.Length
    [array]$BUTTONS = $ALL_BUTTONS[$a]
    [int]$BUTTONS_count = $BUTTONS.count
    [int]$Script:CHECK = $BUTTONS_count - 1

    clicker -LIGHT_DIAGRAM $LIGHT_DIAGRAM `
      -LIGHT_DIAGRAM_count $LIGHT_DIAGRAM_count `
      -BUTTONS $BUTTONS `
      -BUTTONS_count $BUTTONS_count `
      -DEPTH 0 `
      -a_init_value 0
    
    $SUM += $Script:CHECK + 1
  }

  return $SUM
}

[array]$ALL_LIGHT_DIAGRAMS, [array]$ALL_BUTTONS, [int]$STRING_COUNT = file_parser -FILE_NAME $FILE_NAME

$SUM = light_diagram_solver -ALL_LIGHT_DIAGRAMS $ALL_LIGHT_DIAGRAMS `
  -ALL_BUTTONS $ALL_BUTTONS `
  -STRING_COUNT $STRING_COUNT

Write-Host "${GREEN}The fewest button presses required to correctly configure the indicator lights on all of the machines is: $SUM${RESET}"

