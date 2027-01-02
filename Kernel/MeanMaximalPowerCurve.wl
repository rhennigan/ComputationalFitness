(* ::**************************************************************************************************************:: *)
(* ::Section::Closed:: *)
(*Package Header*)
BeginPackage[ "RickHennigan`ComputationalFitness`" ];
Needs[ "RickHennigan`ComputationalFitness`Package`" ];
Begin[ "`Private`" ];

(* ::**************************************************************************************************************:: *)
(* ::Section::Closed:: *)
(*Configuration*)
$returnMMPArray = False;

(* ::**************************************************************************************************************:: *)
(* ::Section::Closed:: *)
(*Messages*)
ComputationalFitness::NotMachineReal    = "Expected real machine precision numbers but encountered `1`.";
ComputationalFitness::IncompatibleUnits = "`1` and `2` are incompatible units";

(* ::**************************************************************************************************************:: *)
(* ::Section::Closed:: *)
(*MeanMaximalPowerCurve*)
MeanMaximalPowerCurve // beginDefinition;
MeanMaximalPowerCurve[ data_ ] := catchMine @ meanMaximalPowerCurve @ data;
MeanMaximalPowerCurve // endExportedDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsection::Closed:: *)
(*meanMaximalPowerCurve*)
meanMaximalPowerCurve // beginDefinition;

meanMaximalPowerCurve[ power_List? machineRealArrayQ          ] := machineRealArrayToMMP @ power;
meanMaximalPowerCurve[ power_List? numberArrayQ               ] := numberArrayToMMP @ power;
meanMaximalPowerCurve[ array_QuantityArray? ArrayQ            ] := quantityArrayToMMP @ array;
meanMaximalPowerCurve[ timeSeries_? temporalDataQ             ] := temporalDataToMMP @ timeSeries;
meanMaximalPowerCurve[ data_FitnessData? FitnessDataQ         ] := fitnessDataToMMP @ data;
meanMaximalPowerCurve[ file: _File | _String? FileExistsQ     ] := fileToMMP @ file;
meanMaximalPowerCurve[ sources: { __ }                        ] := multiSourceToMMP @ sources;

meanMaximalPowerCurve[ other_ ] :=
    throwFailure[ "InvalidArguments", MeanMaximalPowerCurve, HoldForm @ MeanMaximalPowerCurve @ other ];

meanMaximalPowerCurve // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsection::Closed:: *)
(*machineRealArrayToMMP*)
machineRealArrayToMMP // beginDefinition;

machineRealArrayToMMP[ power_List ] := Enclose[
    Module[ { result },
        result = ConfirmBy[ compiledFunction[ "MeanMaximalPowerCurve" ][ N @ power ], machineRealArrayQ, "ArrayCheck" ];
        If[ TrueQ @ $returnMMPArray,
            Throw[ result, $mmpTag ],
            result
        ]
    ],
    throwInternalFailure
];

machineRealArrayToMMP // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsubsection::Closed:: *)
(*machineRealArrayQ*)
machineRealArrayQ // beginDefinition;
machineRealArrayQ[ list_List ] := VectorQ[ list, Developer`MachineRealQ ];
machineRealArrayQ[ ___ ] := False;
machineRealArrayQ // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsubsection::Closed:: *)
(*machineRealArrayOrMissingQ*)
machineRealArrayOrMissingQ // beginDefinition;
machineRealArrayOrMissingQ[ _Missing ] := True;
machineRealArrayOrMissingQ[ other_ ] := machineRealArrayQ @ other;
machineRealArrayOrMissingQ // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsection::Closed:: *)
(*numberArrayToMMP*)
numberArrayToMMP // beginDefinition;

numberArrayToMMP[ power0_List ] := Enclose[
    Module[ { power },
        power = N @ power0;
        If[ machineRealArrayQ @ power,
            ConfirmBy[ machineRealArrayToMMP @ power, machineRealArrayQ, "Result" ],
            ConfirmBy[ throwNumberArrayError @ power0, FailureQ, "Failure" ]
        ]
    ],
    throwInternalFailure
];

numberArrayToMMP // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsubsection::Closed:: *)
(*numberArrayQ*)
numberArrayQ // beginDefinition;
numberArrayQ[ list_List ] := VectorQ[ N @ list, NumberQ ];
numberArrayQ[ ___ ] := False;
numberArrayQ // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsubsection::Closed:: *)
(*throwNumberArrayError*)
throwNumberArrayError // beginDefinition;

throwNumberArrayError[ list_List ] := Enclose[
    throwFailure[
        "NotMachineReal",
        ConfirmMatch[ SelectFirst[ list, Not @* Developer`MachineRealQ @* N, $fail ], Except[ $fail ], "Element" ]
    ],
    throwInternalFailure
];

throwNumberArrayError // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsection::Closed:: *)
(*quantityArrayToMMP*)
quantityArrayToMMP // beginDefinition;

quantityArrayToMMP[ array_QuantityArray ] := Enclose[
    Module[ { watts, power, result },
        watts = ConfirmMatch[ UnitConvert[ checkPowerArray @ array, "Watts" ], _QuantityArray, "UnitConvert" ];
        power = ConfirmBy[ QuantityMagnitude @ watts, numberArrayQ, "QuantityMagnitude" ];
        result = ConfirmBy[ numberArrayToMMP @ power, machineRealArrayQ, "PowerCurve" ];
        ConfirmMatch[ QuantityArray[ result, "Watts" ], _QuantityArray? ArrayQ, "Result" ]
    ],
    throwInternalFailure
];

quantityArrayToMMP // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsubsection::Closed:: *)
(*checkPowerArray*)
checkPowerArray // beginDefinition;

checkPowerArray[ array_QuantityArray ] := Enclose[
    Module[ { invalid },
        If[ ! compatibleUnitQ[ array, "Watts" ],
            invalid = Confirm[
                SelectFirst[ DeleteDuplicates @ QuantityUnit @ array, ! CompatibleUnitQ[ #, "Watts" ] & ],
                "InvalidUnit"
            ];
            throwFailure[ "IncompatibleUnits", invalid, "Watts" ]
        ];
        array
    ],
    throwInternalFailure
];

checkPowerArray // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsubsection::Closed:: *)
(*compatibleUnitQ*)
compatibleUnitQ // beginDefinition;

compatibleUnitQ[ array_QuantityArray, unit_ ] /; $VersionNumber < 13.3 :=
    AllTrue[ DeleteDuplicates @ QuantityUnit @ array, CompatibleUnitQ[ #, unit ] & ];

compatibleUnitQ[ array_, unit_ ] :=
    CompatibleUnitQ[ array, unit ];

compatibleUnitQ // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsection::Closed:: *)
(*temporalDataToMMP*)
temporalDataToMMP // beginDefinition;

temporalDataToMMP[ timeSeries_? temporalDataQ ] := Enclose[
    Module[ { values, result },
        values = ConfirmMatch[ temporalDataToPowerArray @ timeSeries, _QuantityArray? ArrayQ, "Values" ];
        result = ConfirmMatch[ quantityArrayToMMP @ values, _QuantityArray? ArrayQ, "PowerCurve" ];
        result
    ],
    throwInternalFailure
];

temporalDataToMMP // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsubsection::Closed:: *)
(*temporalDataToPowerArray*)
temporalDataToPowerArray // beginDefinition;

(* Gives power values at one second intervals: *)
temporalDataToPowerArray[ timeSeries_? temporalDataQ ] := Enclose[
    Module[ { resampled },
        resampled = ConfirmBy[ resampleSeconds[ timeSeries, 1 ], temporalDataQ, "Resampled" ];
        ConfirmMatch[ QuantityArray @ Normal @ resampled[ "Values" ], _QuantityArray? ArrayQ, "Values" ]
    ],
    throwInternalFailure
];

temporalDataToPowerArray // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsubsection::Closed:: *)
(*resampleSeconds*)
resampleSeconds // beginDefinition;

(* A plain number is treated as a number of days if the TimeSeries has dates, so units must be given explicitly: *)
resampleSeconds[ timeSeries_TimeSeries, dt_? NumberQ ] /; timeSeries[ "DatesQ" ] :=
    TimeSeriesResample[ timeSeries, Quantity[ dt, "Seconds" ] ];

resampleSeconds[ timeSeries_, dt_? NumberQ ] :=
    TimeSeriesResample[ timeSeries, dt ];

resampleSeconds // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsubsection::Closed:: *)
(*temporalDataQ*)
temporalDataQ // beginDefinition;
temporalDataQ[ data_TimeSeries ] := TimeSeriesQ @ data;
temporalDataQ[ data_TemporalData ] := System`Private`ValidQ @ Unevaluated @ data;
temporalDataQ[ ___ ] := False;
temporalDataQ // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsubsection::Closed:: *)
(*temporalDataOrMissingQ*)
temporalDataOrMissingQ // beginDefinition;
temporalDataOrMissingQ[ _Missing ] := True;
temporalDataOrMissingQ[ other_ ] := temporalDataQ @ other;
temporalDataOrMissingQ // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsection::Closed:: *)
(*fitnessDataToMMP*)
fitnessDataToMMP // beginDefinition;

fitnessDataToMMP[ data_FitnessData ] := Enclose[
    ConfirmMatch[ temporalDataToMMP @ data[ "Power" ], _QuantityArray? ArrayQ, "Power" ],
    throwInternalFailure
];

fitnessDataToMMP // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsection::Closed:: *)
(*fileToMMP*)
fileToMMP // beginDefinition;

(* TODO: support importing power from other formats *)
fileToMMP[ dir_? DirectoryQ ] :=
    directoryToMMP @ dir;

fileToMMP[ file_ ] := Enclose[
    Catch @ Module[ { data },
        data = ConfirmBy[ FITImport[ file, "Power" ], temporalDataOrMissingQ, "Import" ];
        If[ MissingQ @ data, Throw @ Missing[ "NotAvailable" ] ];
        ConfirmMatch[ temporalDataToMMP @ data, _QuantityArray? ArrayQ, "PowerCurve" ]
    ],
    throwInternalFailure
];

fileToMMP // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsection::Closed:: *)
(*directoryToMMP*)
directoryToMMP // beginDefinition;

directoryToMMP[ dir_ ] := Enclose[
    Catch @ Module[ { files, usable },
        files = ConfirmMatch[ FileNames[ All, dir ], { ___String }, "Files" ];
        If[ files === { }, Throw @ Missing[ "NoUsableFiles", dir ] ];
        usable = Select[ files, FITFormatQ[ #, "Activity" ] & ];
        If[ usable === { }, Throw @ Missing[ "NoUsableFiles", dir ] ];
        multiSourceToMMP @ usable
    ],
    throwInternalFailure
];

directoryToMMP // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsection::Closed:: *)
(*multiSourceToMMP*)
multiSourceToMMP // beginDefinition;

multiSourceToMMP[ { first_, rest___ } ] := Enclose[
    Catch @ Module[ { initial, current, total, combined, result },

        initial = ConfirmBy[ importRealArrayMMP @ first, machineRealArrayOrMissingQ, "Initial" ];
        clearCache[ ];

        current = 1;
        total   = Length @ { first, rest };

        combined = ConfirmBy[
            Progress`EvaluateWithProgress[
                Fold[ Function[ current++; takeLargerMMP @ ## ], initial, { rest } ],
                <|
                    "ElapsedTime"   -> Automatic,
                    "RemainingTime" -> Automatic,
                    "ItemTotal"     :> total,
                    "ItemCurrent"   :> current,
                    "Progress"      :> Automatic
                |>
            ],
            machineRealArrayOrMissingQ,
            "Combined"
        ];

        If[ MissingQ @ combined, Throw @ Missing[ "NotAvailable" ] ];

        result = ConfirmMatch[ QuantityArray[ combined, "Watts" ], _QuantityArray? ArrayQ, "Result" ];
        result
    ],
    throwInternalFailure
];

multiSourceToMMP // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsubsection::Closed:: *)
(*importRealArrayMMP*)
importRealArrayMMP // beginDefinition;
importRealArrayMMP[ source_ ] := Block[ { $returnMMPArray = True }, Catch[ meanMaximalPowerCurve @ source, $mmpTag ] ];
importRealArrayMMP // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsubsection::Closed:: *)
(*takeLargerMMP*)
takeLargerMMP // beginDefinition;

takeLargerMMP[ _Missing, source_ ] := Enclose[
    Module[ { new },
        new = ConfirmBy[ importRealArrayMMP @ source, machineRealArrayOrMissingQ, "New" ];
        clearCache[ ];
        new
    ],
    throwInternalFailure
];

takeLargerMMP[ current_List, source_ ] := Enclose[
    Catch @ Module[ { new, res },
        new = ConfirmBy[ importRealArrayMMP @ source, machineRealArrayOrMissingQ, "New" ];
        clearCache[ ];
        If[ MissingQ @ new, Throw @ current ];
        res = ConfirmBy[ compiledFunction[ "PairwiseMax" ][ current, new ], Developer`PackedArrayQ, "Result" ];
        res
    ],
    throwInternalFailure
];

takeLargerMMP // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Section::Closed:: *)
(*MeanMaximalPowerCurvePlot*)
MeanMaximalPowerCurvePlot // beginDefinition;

MeanMaximalPowerCurvePlot[ data_, opts: OptionsPattern[ ListLinePlot ] ] :=
    catchMine @ meanMaximalPowerCurvePlot[ data, opts ];

MeanMaximalPowerCurvePlot // endExportedDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsection::Closed:: *)
(*meanMaximalPowerCurvePlot*)
meanMaximalPowerCurvePlot // beginDefinition;

meanMaximalPowerCurvePlot[ data_, opts: OptionsPattern[ ListLinePlot ] ] := Enclose[
    Catch @ Module[ { mmpCurve, tickValues, ticks },

        mmpCurve = ConfirmMatch[
            If[ MatchQ[ data, _QuantityArray ],
                checkPowerArray @ data,
                (* else *)
                Module[ { rawCurve },
                    rawCurve = MeanMaximalPowerCurve @ data;
                    If[ MissingQ @ rawCurve, Throw @ rawCurve ];
                    (* Convert plain list to QuantityArray assuming Watts *)
                    If[ MatchQ[ rawCurve, _List ],
                        QuantityArray[ rawCurve, "Watts" ],
                        rawCurve
                    ]
                ]
            ],
            _QuantityArray,
            "PowerCurve"
        ];

        tickValues = QuantityMagnitude @ UnitConvert[ $mmpTicks, "Seconds" ];
        ticks = Transpose @ { tickValues, $mmpTicks };

        ListLinePlot[
            mmpCurve,
            opts,
            ScalingFunctions -> { "Log", None },
            Filling          -> Bottom,
            Ticks            -> { ticks, Automatic },
            GridLines        -> { tickValues, None },
            AspectRatio      -> 1 / 5,
            PlotRange        -> { { 1, All }, All }
        ]
    ],
    throwInternalFailure
];

meanMaximalPowerCurvePlot // endDefinition;

(* ::**************************************************************************************************************:: *)
(* ::Subsection::Closed:: *)
(*$mmpTicks*)
$mmpTicks = {
    Quantity[  5, "Seconds" ],
    Quantity[ 20, "Seconds" ],
    Quantity[  1, "Minutes" ],
    Quantity[  5, "Minutes" ],
    Quantity[ 20, "Minutes" ],
    Quantity[  1, "Hours"   ],
    Quantity[  2, "Hours"   ],
    Quantity[  5, "Hours"   ]
};

(* ::**************************************************************************************************************:: *)
(* ::Section::Closed:: *)
(*Compiled Code*)

(* ::**************************************************************************************************************:: *)
(* ::Subsection::Closed:: *)
(*MeanMaximalPowerCurve*)
declareCompiledFunction[
    "MeanMaximalPowerCurve",
    Function[
        { Typed[ wattValues, "PackedArray"[ "Real64", 1 ] ] },
        Block[ { n, prefixSum, powerCurve },

            n = Length @ wattValues;
            prefixSum = Prepend[ Accumulate @ wattValues, 0.0 ];
            powerCurve = ConstantArray[ 0.0, n ];

            Do[
                Block[ { maxAvg = -1.0, sum, avg },

                    Do[
                        sum = prefixSum[[ i + k + 1 ]] - prefixSum[[ i + 1 ]];
                        avg = sum / k;
                        If[ avg > maxAvg, maxAvg = avg ],
                        { i, 0, n - k }
                    ];

                    powerCurve[[ k ]] = maxAvg
                ],
                { k, 1, n }
            ];

            powerCurve
        ]
    ]
];

(* ::**************************************************************************************************************:: *)
(* ::Subsection::Closed:: *)
(*PairwiseMax*)
declareCompiledFunction[
    "PairwiseMax",
    Function[
        {
            Typed[ data1, "PackedArray"[ "Real64", 1 ] ],
            Typed[ data2, "PackedArray"[ "Real64", 1 ] ]
        },
        Block[ { len1, len2, min, max, data },
            len1 = Length @ data1;
            len2 = Length @ data2;
            min  = Min[ len1, len2 ];
            max  = Max[ len1, len2 ];
            data = ConstantArray[ 0.0, max ];
            Do[ data[[ i ]] = Max[ data1[[ i ]], data2[[ i ]] ], { i, min } ];
            If[ len1 > len2, Do[ data[[ i ]] = data1[[ i ]], { i, min + 1, max } ] ];
            If[ len2 > len1, Do[ data[[ i ]] = data2[[ i ]], { i, min + 1, max } ] ];
            data
        ]
    ]
];

(* ::**************************************************************************************************************:: *)
(* ::Section::Closed:: *)
(*Package Footer*)
End[ ];
EndPackage[ ];
