(* ::**************************************************************************************************************:: *)
(* ::Section::Closed:: *)
(*Initialization*)
VerificationTest[
    $pacletDir =
        Module[ { root, build },
            root = DirectoryName[ $TestFileName, 2 ];
            build = FileNameJoin @ { root, "build", "RickHennigan__ComputationalFitness" };
            If[ DirectoryQ @ build,
                PacletDirectoryUnload @ root; build,
                root
            ]
        ],
    _? DirectoryQ,
    SameTest -> MatchQ,
    TestID   -> "Initialize-PacletDirectory"
]

VerificationTest[
    $paclet = PacletObject @ File[ $pacletDir ],
    _? PacletObjectQ,
    SameTest -> MatchQ,
    TestID   -> "Initialize-PacletObject"
]

VerificationTest[
    PacletDirectoryLoad @ $pacletDir,
    { ___, $pacletDir, ___ },
    SameTest -> MatchQ,
    TestID   -> "Initialize-PacletDirectoryLoad"
]

VerificationTest[
    Get[ "RickHennigan`ComputationalFitness`" ],
    Null,
    SameTest -> MatchQ,
    TestID   -> "Initialize-Get-ComputationalFitness"
]


(* ::**************************************************************************************************************:: *)
(* ::Section::Closed:: *)
(*secondsToQuantity*)
VerificationTest[
    RickHennigan`ComputationalFitness`Package`secondsToQuantity /@ { 0, 0.0005, 0.25, 45, 90, 5400, 86400, 2628000, 31536000, -90 },
    {
        Quantity[ 0., "Seconds" ],
        Quantity[ 500., "Microseconds" ],
        Quantity[ 250., "Milliseconds" ],
        Quantity[ 45., "Seconds" ],
        Quantity[ MixedMagnitude @ { 1, 30. }, MixedUnit @ { "Minutes", "Seconds" } ],
        Quantity[ MixedMagnitude @ { 1, 30, 0. }, MixedUnit @ { "Hours", "Minutes", "Seconds" } ],
        Quantity[ MixedMagnitude @ { 1, 0, 0. }, MixedUnit @ { "Days", "Hours", "Minutes" } ],
        Quantity[ MixedMagnitude @ { 1, 0, 0. }, MixedUnit @ { "Months", "Days", "Hours" } ],
        Quantity[ MixedMagnitude @ { 1, 0, 0. }, MixedUnit @ { "Years", "Months", "Days" } ],
        Quantity[ MixedMagnitude @ { -1, -30. }, MixedUnit @ { "Minutes", "Seconds" } ]
    },
    TestID -> "SecondsToQuantity-Numbers"
]

VerificationTest[
    RickHennigan`ComputationalFitness`Package`secondsToQuantity @ Quantity[ 90, "Minutes" ],
    Quantity[ MixedMagnitude @ { 1, 30, 0. }, MixedUnit @ { "Hours", "Minutes", "Seconds" } ],
    TestID -> "SecondsToQuantity-Quantity"
]

(* ::**************************************************************************************************************:: *)
(* ::Section::Closed:: *)
(*bytesToQuantity*)
VerificationTest[
    RickHennigan`ComputationalFitness`Private`bytesToQuantity /@ { 0, 999, 1500, 2500000, 3500000000 },
    {
        Quantity[ 0., "Bytes" ],
        Quantity[ 999., "Bytes" ],
        Quantity[ 1.5, "Kilobytes" ],
        Quantity[ 2.5, "Megabytes" ],
        Quantity[ 3.5, "Gigabytes" ]
    },
    TestID -> "BytesToQuantity"
]

(* ::**************************************************************************************************************:: *)
(* ::Section::Closed:: *)
(*messageFailure*)
VerificationTest[
    MeanMaximalPowerCurve[ "invalid" ],
    Failure[
        "MeanMaximalPowerCurve::InvalidArguments",
        KeyValuePattern @ {
            "MessageTemplate"   :> MeanMaximalPowerCurve::InvalidArguments,
            "MessageParameters" :> { HoldForm @ MeanMaximalPowerCurve, _ }
        }
    ],
    { MeanMaximalPowerCurve::InvalidArguments },
    SameTest -> MatchQ,
    TestID   -> "MessageFailure"
]
