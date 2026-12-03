# Advent_of_Code
PowerShell way to solve this challenges!

# My PowerShell Style Guide

## 1. Code Layout and Formatting

* **Indentation:** Use 4 spaces per indentation level.
* **Line Length:** Maximum line length is 100 characters (including spaces).
* **Auto-formatting:** Every file must be formatted using the VS Code PowerShell extension formatter upon completion (this also normalizes type accelerator casing and spacing).
* **Braces:**
  * Use the One True Brace Style (OTBS) for control structures (`if`, `for`, `while`, `switch`, etc.): place the opening brace on the same line, preceded by a space, and the closing brace on a new line.
  * Place `elseif` and `else` on a **new line** immediately following the closing brace `}` of the preceding block:
    ```powershell
    if ($VAR[$V_0]) {
        # ...
    }
    elseif ($VAR[$V_1]) {
        # ...
    }
    ```
  * For helper functions, place parameters inside parentheses on separate lines, with the closing parenthesis and opening brace `) {` on the same line:
    ```powershell
    function file_parser(
        [String]$FILE_NAME
    ) {
        [string]$ABSOLUTE_PATH = Resolve-Path $FILE_NAME

        $ABSOLUTE_PATH
    }

    file_parser -FILE_NAME ..\test.txt
    file_parser -FILE_NAME 'd:\test.txt'
    ```
* **Line Continuation & Wrapping:**
  * Backticks (`` ` ``) are **strictly prohibited** for line continuation.
  * **Splatting:** If a command or function call exceeds 100 characters, use splatting (`@args`).
  * **Long Strings:** If a string expression exceeds 100 characters, wrap it inside parentheses `(...)`, split it into separate quoted strings, and concatenate with `+` at the end of each line:
    ```powershell
    Write-Host (
        "Some long text example with multiple" +
        " lines in it that goes to your terminal; do not forget to put a space" +
        ' at the start of the line if you do not put one at the end.'
    ) -ForegroundColor Blue
    ```
  * **Long Pipelines / Chained Calls:** Wrap the expression inside parentheses `(...)` if it exceeds 100 characters:
    ```powershell
    $IDs = (
        $TIDs.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 3
    ).Key
    ```
    or:
    ```powershell
    $IDs = (
        $TIDs.GetEnumerator() |
        Sort-Object Value -Descending |
        Select-Object -First 3
    ).Key
    ```
  * **Long Type Definitions & Method Calls:** When lengthy or nested type declarations (e.g., generic collections or tuples) exceed 100 characters, break the line after an opening `[` without using backticks. Wrap long method argument lists inside `(...)` as well:
    ```powershell
    [type]$Value_Tuple_type = [System.ValueTuple[int64, string, string, int, int][]]
    [System.Object]$Initializator_of_value_tuple = $Value_Tuple_type::new($Termial)

    [type]$List_type = [System.Collections.Generic.List[
    [System.ValueTuple[int64, string, string, int, int]]]]
    [System.Object]$Distances = $List_type::new($Initializator_of_value_tuple)

    [System.Object]$Value_Tuple = [System.ValueTuple]::Create(
        [int64]0, [string]'', [string]'', [int]0, [int]0
    )
    ```
* **Whitespace, Blank Lines & Alignment:**
  * Always place a single space before and after operators (`=`, `-lt`, `-split`, etc.) and after commas.
  * Separate functions and top-level script blocks (`Param(...)`, `begin`, `process`, `end`, `clean`) with **2 blank lines**.
  * Place **1 blank line** after closing braces `}` of nested control-flow blocks (when followed by more code) and before an implicit return expression at the end of a function.
  * Additional blank lines may be used freely between logical blocks of code at your discretion to improve readability.
  * Align assignment operators (`=`) vertically in multi-line hashtables:
    ```powershell
    [hashtable]$HT_args = @{
        FIRST  = $VAR1
        SECOND = $VAR2
        THIRD  = $VAR3
    }

    [int]$SUM = some_function @HT_args
    ```

---

## 2. Naming Conventions and Typing

* **Functions:** Use `snake_case` for all function names (e.g., `file_parser`, `naive_solver`) instead of the standard PowerShell `Verb-Noun` convention.
* **Variables:**
  * There are no strict casing rules for variable names (e.g., `UPPER_SNAKE_CASE`, `snake_case`, or mixed casing may be used as appropriate).
  * Single-letter variable names (e.g., `$a` in loops) are permitted.
* **Explicit Typing:**
  * Explicit type annotations are **mandatory** for all variables and parameters, with no space between the type and the variable (e.g., `[string]$ABSOLUTE_PATH`, `[int]$SUM`).

---

## 3. Script Structure, Functions, and Output

* **Script Entry Point:**
  * Scripts should use `[CmdletBinding()]` and a `Param(...)` block with `[Parameter(...)]` attributes for input arguments (including `ValueFromPipeline` where applicable):
    ```powershell
    [CmdletBinding()]
    Param(
        [Parameter(ValueFromPipeline)][String]$FILE_NAME
    )
    ```
    or:
    ```powershell
    [CmdletBinding(DefaultParameterSetName = 'FILE')]
    Param(
        [Parameter(ValueFromPipeline, Mandatory, Position = 0, ParameterSetName = 'FILE')]
        [Parameter(ValueFromPipeline, Mandatory, Position = 0, ParameterSetName = 'PIPE')]
        [String]$FILE_NAME1,

        [Parameter(Position = 1, ParameterSetName = 'FILE')]
        [String]$FILE_NAME2,

        [Parameter(Position = 1, ParameterSetName = 'PIPE')]
        [String]$INSTRUCTION
    )
    ```
  * Organize script execution using `begin { ... }` (for helper function definitions) and `process { ... }` (for the main execution logic) whenever `[Parameter(ValueFromPipeline)]` is used—without a `process` block, earlier pipeline items are overwritten and only the final item is processed:
    ```powershell
    [CmdletBinding()]
    Param(
        [Parameter(ValueFromPipeline)][String]$FILE_NAME
    )


    process {
        "File name is - $FILE_NAME"
    }
    ```
    or:
    ```powershell
    [CmdletBinding()]
    Param(
        [Parameter(ValueFromPipeline)][String]$FILE_NAME
    )


    begin {
        function file_parser(
            [String]$FILE_NAME
        ) {
            [string]$ABSOLUTE_PATH = Resolve-Path $FILE_NAME

            $ABSOLUTE_PATH
        }
    }


    process {
        file_parser -FILE_NAME $FILE_NAME
    }
    ```
* **Function Design & Parameters:**
  * Treat functions as self-contained, modular units of logic (similar to OOP class methods).
  * Define helper function parameters inline inside parentheses `(...)` rather than using a separate `Param()` block:
    ```powershell
    function test(
        [Parameter(AttributeValues)][ParameterType]$ParameterName,
        [Parameter(AttributeValues)][ParameterType]$ParameterName2,
        [Parameter(AttributeValues)][ParameterType]$ParameterName3
    ) {
        if ($ParameterName -eq $ParameterName2) {
            [Int64]$TEST = $ParameterName3 * 24
        }

        $TEST
    }
    ```
  * **Exception:** Use a `Param()` block inside a function when `[CmdletBinding()]` is required (e.g., for `SupportsShouldProcess`, `DefaultParameterSetName`, `ConfirmImpact`), as `[CmdletBinding()]` must precede a `Param()` block and does not work with inline parentheses syntax:
    ```powershell
    function remove_temp_file {
        [CmdletBinding(SupportsShouldProcess)]
        Param(
            [Parameter(Mandatory)][string]$FILE_PATH
        )

        if ($PSCmdlet.ShouldProcess($FILE_PATH, 'Remove temporary file')) {
            Remove-Item -Path $FILE_PATH
        }
    }
    ```
  * When unpacking multiple return values from a function, explicitly type each target variable:
    ```powershell
    [array]$X, [array]$Y, [array]$Z, [int]$STRING_COUNT = file_parser -FILE_NAME $FILE_NAME
    ```
* **Return Values & Early Exit:**
  * Always return values implicitly via the **last expression** of the function (separated from the preceding logic by a blank line).
  * Use the `return` keyword **only** for early exits without emitting any output.
* **Streams & Console Output:**
  * Use `Write-Host` (with `-ForegroundColor` where appropriate) for user-facing console output.
  * Use `Write-Debug` for debugging messages.
  * Avoid `Write-Output` inside functions unless explicitly required to push objects into the pipeline (it may still be used in top-level script code outside of functions).
* **Variable Scope:**
  * Avoid `$global:` and `$script:` scopes whenever possible; pass all required data explicitly through function parameters. Reference types in PowerShell (such as `[hashtable]`) can be passed directly to recursive functions and modified without using `[ref]`, unlike value or immutable types such as `[int]` or `[string]`.

---

## 4. Comments, Compatibility, and Language Practices

* **Comments & Documentation:**
  * Comment-based help (`<# .SYNOPSIS ... #>`) is not required.
  * Prefer self-documenting code and avoid unnecessary comments. Add brief `#` comments in English only when needed to clarify non-obvious behavior or caveats:
    ```powershell
    # This code is not meant to be executed in a production environment.
    # Please review every function before using it in your pipelines.
    ```
* **PowerShell Version Compatibility:**
  * Even when developing on the latest PowerShell release, strive to verify compatibility with older PowerShell versions where practical.
  * If a script depends on features specific to a newer or particular PowerShell version, clearly state the required PowerShell version in a comment at the top of the script.
* **Aliases:**
  * Avoid cmdlet and parameter aliases (e.g., use `Sort-Object`, `Select-Object`, full parameter names) for better readability, though their use is not strictly prohibited.
* **Quoting:**
  * Use **double quotes** (`"..."`) when variable interpolation is required, and **single quotes** (`'...'`) for literal strings.
* **Explicit Comparisons:**
  * Prefer explicit comparisons in conditional logic (e.g., explicitly checking against `0`, `1`, or `$null`) rather than relying on implicit truthy/falsy evaluations, as edge cases like `0` vs `$null` can alter program logic.
