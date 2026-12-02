[CmdletBinding()]
Param(
    [Parameter(ValueFromPipeline)][String]$FILE_NAME
)
# This code does not provide the correct solution to the test problem,
# but demonstrates that the actual input can be handled using a naive
# approach without complex calculations.

begin {
    function file_parser(
        [String]$FILE_NAME
    ) {
        [string]$ABSOLUTE_PATH = Resolve-Path $FILE_NAME
        [array]$FILE_CONTENT = [System.IO.File]::ReadAllLines($ABSOLUTE_PATH)
        [int]$FILE_CONTENT_count = $FILE_CONTENT.count
        [hashtable]$SHAPES = @{}
        [array]$SHAPE_LINE = @()
        for ($a = 0; $a -lt $FILE_CONTENT_count; $a++) {
            [string]$CURRENT_STRING = $FILE_CONTENT[$a]
            if ($CURRENT_STRING -eq '') {
                continue
            }

            if ($CURRENT_STRING -match '^\d+x\d+:') {
                break
            }

            if ($CURRENT_STRING -match '^(\d):$') {
                [int]$HT_NAME = $Matches[1]
                $SHAPES[$HT_NAME] = @()
                continue
            }

            [int]$CURRENT_STRING_length = $CURRENT_STRING.Length
            for ($b = 0; $b -lt $CURRENT_STRING_length; $b++) {
                [char]$String_char = $CURRENT_STRING[$b]
                if ($String_char -eq '#') {
                    $SHAPE_LINE += 1
                    continue
                }

                $SHAPE_LINE += 0
            }

            $SHAPES[$HT_NAME] += , $SHAPE_LINE
            $SHAPE_LINE = @()
        }

        [array]$REGIONS_COORDINATES = @()
        [array]$PRESENTS_QUANTITY = @()
        for ($a = $a; $a -lt $FILE_CONTENT_count; $a++) {
            [array]$COORDINATES = @()
            [array]$PRESENTS_array = @()
            $CURRENT_STRING = $FILE_CONTENT[$a]
            [string]$REGION, [string]$PRESENTS_string = $CURRENT_STRING -split ':'
            $COORDINATES = $REGION -split 'x'
            $REGIONS_COORDINATES += , $COORDINATES
            $PRESENTS_array = $PRESENTS_string.trim() -split ' '
            $PRESENTS_QUANTITY += , $PRESENTS_array
        }

        $SHAPES, $REGIONS_COORDINATES, $PRESENTS_QUANTITY
    }


    function naive_solver(
        [hashtable]$SHAPES,
        [array]$REGIONS_COORDINATES,
        [array]$PRESENTS_QUANTITY
    ) {
        [int]$REGIONS_COUNT = $REGIONS_COORDINATES.Count
        [int]$NAIVE_SUM = 0
        for ($a = 0; $a -lt $REGIONS_COUNT; $a++) {
            [array]$CURRENT_REGION = $REGIONS_COORDINATES[$a]
            [array]$CURRENT_PRESENTS_QUANTITY = $PRESENTS_QUANTITY[$a]
            [int]$CURRENT_PRESENTS_QUANTITY_count = $CURRENT_PRESENTS_QUANTITY.Count
            [int]$REGION_AREA = 1
            foreach ($AXIS in $CURRENT_REGION) {
                $REGION_AREA *= $AXIS
            }

            [int]$REQUIRED_AREA = 0
            for ($b = 0; $b -lt $CURRENT_PRESENTS_QUANTITY_count; $b++) {
                [int]$SHAPE_COUNT = $CURRENT_PRESENTS_QUANTITY[$b]
                if ($SHAPE_COUNT -eq 0) {
                    continue
                }

                [array]$SHAPE = $SHAPES[$b]
                [int]$SHAPE_Y_count = $SHAPE.count
                [int]$SHAPE_X_count = $SHAPE[0].count
                [int]$SHAPE_AREA = $SHAPE_X_count * $SHAPE_Y_count
                $REQUIRED_AREA += $SHAPE_AREA * $SHAPE_COUNT
            }

            if ($REGION_AREA -lt $REQUIRED_AREA) {
                continue
            }

            $NAIVE_SUM++
        }

        $NAIVE_SUM
    }
}


process {
    [hashtable]$SHAPES,
    [array]$REGIONS_COORDINATES,
    [array]$PRESENTS_QUANTITY = file_parser -FILE_NAME $FILE_NAME

    [hashtable]$naive_solver_args = @{
        SHAPES              = $SHAPES
        REGIONS_COORDINATES = $REGIONS_COORDINATES
        PRESENTS_QUANTITY   = $PRESENTS_QUANTITY
    }

    [int]$NAIVE_SUM = naive_solver @naive_solver_args

    Write-Host (
        "In total, there are $NAIVE_SUM regions" +
        " can fit all of the presents "
    ) -ForegroundColor Green
}
