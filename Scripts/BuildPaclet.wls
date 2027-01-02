#!/usr/bin/env wolframscript

If[ ! TrueQ @ $loadedDefinitions, Get @ FileNameJoin @ { DirectoryName @ $InputFileName, "Common.wl" } ];
Get @ cFile @ FileNameJoin @ { DirectoryName @ $InputFileName, "BuildMX.wls" };

(* The publisher only matters when submitting (SubmitPaclet.wls), and this check always fails if the cloud is down: *)
AppendTo[
    DefinitionNotebookClient`$DisabledHints,
    <| "MessageTag" -> "PublisherUpdateNotAllowed", "Level" -> All, "ID" -> All |>
];

Quiet[
    checkResult @ cicd`BuildPaclet[
        $defNB,
        "Check"      -> True,
        "ExitOnFail" -> True,
        "Target"     -> "Submit"
    ],
    { WaitAll::nopar }
]