--!strict

-- Donor provenance and selection policy for the World service.
-- This module contains metadata only: it does not load RBXM files, Roblox
-- Instances, or external modules at require time. Raw donor archives remain
-- outside the production source tree.

local Manifest = {
    schemaVersion = 1,
    generatedFor = "World",
    productionGeometry = "Original Roblox-native HouseKit, SchoolKit, ParkKit and B2FallbackFixture",
    productionRetainedDonorPieces = {},
    selectionMeaning = "candidateSelections are permitted reference/input pieces, not imported production geometry",
    liveStudioReadOnly = {
        inspectionDate = "2026-12-01",
        context = "Edit-mode MCP queries only; nothing moved, copied, saved or published",
        houseFramePath = "Workspace.TemplateDonors.SuburbanStudy_Donor.HouseFrame",
        houseFrameSizeXYZ = {64.80001068115235, 37.99999237060547, 80.80001831054688},
        houseFrameCenterXYZ = {81, 23.972461700439454, -52.000003814697269},
        bookPath = "Workspace.TemplateDonors.SuburbanStudy_Donor.Book",
        bookSizeXYZ = {1.2000000476837159, 0.6000000238418579, 1.600000023841858},
        blenderPath = "Workspace.TemplateDonors.SuburbanStudy_Donor.Blender",
        blenderSizeXYZ = {1.245463490486145, 2.299999475479126, 1.4000167846679688},
        schoolPaths = {
            "Workspace.TemplateDonors.SchoolFrontage_Donor.Bldg_A_Cap_7.5_Straight_a",
            "Workspace.TemplateDonors.SchoolFrontage_Donor.Bldg_A_Top_7.5_Window_a",
            "Workspace.TemplateDonors.SchoolFrontage_Donor.Bldg_A_Bot_7.5_Wall_a",
        },
        schoolWindowSizeXYZ = {1.7972054481506348, 45.000022888183597, 7.500117301940918},
        scriptsPerDonor = {0, 0, 0},
        soundsPerDonor = {1, 0, 0},
        packageLinksPerDonor = {1, 1, 1},
        packageLinkNote = "Live package-linked containers differ from package-free raw exports; strip links from any future copied pieces",
        traversalAndMediaPermissions = "UNVERIFIED",
    },
    sourcePolicy = {
        rawArchivesInSource = false,
        sourceFilesAreHandoffInputs = true,
        primitiveFallbackAllowed = true,
        runtimeRequiresDonorArchive = false,
    },
    sourceIds = {
        suburbanStudy = 108421953981709,
        schoolFrontage = 70444907477046,
        schoolUI = 111935698913817,
    },
    donors = {
        suburbanStudy = {
            sourceId = 108421953981709,
            displayName = "Suburban Study",
            sourceFile = "SuburbanStudy.rbxm",
            observedSha256 = "4eec64dbdac353b5ab81f842c9eb76aa3a11fa976e80ce6e060ebf4ddb79b310",
            observedSizeBytes = 41199,
            provenance = {
                source = "local staged export plus supplied Person B handoff",
                localChecks = "file presence, size, SHA-256, and readable name/class markers",
                suppliedInspection = "offline RBXM chunk/class audit and prior Studio inspection described in handoff",
            },
            candidateSelections = {
                { path = "HouseFrame", role = "repeated house shell", sourceSelection = "handoff-approved" },
                { path = "Boulevard with Driveway", role = "roadside and driveway piece", sourceSelection = "handoff-approved" },
                { path = "Book", role = "child prop", sourceSelection = "handoff-approved" },
                { path = "Bookshelf", role = "house prop", sourceSelection = "handoff-approved" },
                { path = "Bench", role = "house or park prop", sourceSelection = "handoff-approved" },
                { path = "Blender", role = "house prop", sourceSelection = "handoff-approved" },
                { path = "BrickMailbox", role = "front-yard prop", sourceSelection = "handoff-approved" },
            },
            rejected = {
                { path = "Sound", reason = "embedded looping Sound; remove from any copied geometry" },
                { path = "ClickDetector and SurfaceGui descendants", reason = "donor interaction/presentation is not a World runtime dependency" },
                { path = "all unselected descendants", reason = "retain only the listed geometry/props; do not copy the source scene wholesale" },
                { path = "raw SuburbanStudy.rbxm archive", reason = "staged input only; never a production source dependency" },
            },
            dependencies = {
                "Selected geometry may reference Roblox mesh or texture content and needs Studio permission at import time.",
                "Copied geometry must be anchored and collision-reviewed by the World implementation.",
                "Primitive house, driveway, prop, and mailbox replacements are the fallback when media cannot resolve.",
            },
            audit = {
                observed = {
                    stagedFilePresent = "PASS",
                    sha256AndSize = "PASS",
                    expectedNameMarkers = "PASS",
                    fullInstanceHierarchy = "UNAVAILABLE",
                    studioScaleAndCollision = "UNAVAILABLE",
                },
                suppliedInspection = {
                    scripts = "PASS",
                    packageLinks = "PASS",
                    remoteInstances = "PASS",
                    embeddedSound = "FAIL",
                    meshAndTextureReferences = "PRESENT",
                    studioImport = "UNAVAILABLE",
                },
            },
        },
        schoolFrontage = {
            sourceId = 70444907477046,
            displayName = "School Frontage",
            sourceFile = "SchoolFrontage.rbxm",
            observedSha256 = "7983ce5c4d47fe75648aab02aa854ee7cec61350ca51adf445ae7b51e7ebfbf6",
            observedSizeBytes = 17552,
            provenance = {
                source = "local staged export plus supplied Person B handoff",
                localChecks = "file presence, size, SHA-256, and readable name/class markers",
                suppliedInspection = "offline RBXM chunk/class audit and prior Studio serialization inspection described in handoff",
            },
            candidateSelections = {
                { path = "wall", role = "school wall module", sourceSelection = "handoff-approved semantic selection", exactHierarchy = "UNAVAILABLE" },
                { path = "window", role = "school window bay", sourceSelection = "handoff-approved semantic selection", exactHierarchy = "UNAVAILABLE" },
                { path = "trim", role = "school trim module", sourceSelection = "handoff-approved semantic selection", exactHierarchy = "UNAVAILABLE" },
                { path = "glass", role = "window glazing", sourceSelection = "handoff-approved semantic selection", exactHierarchy = "UNAVAILABLE" },
                { path = "cornice", role = "roofline/cornice detail", sourceSelection = "handoff-approved semantic selection", exactHierarchy = "UNAVAILABLE" },
            },
            rejected = {
                { path = "unselected frontage descendants", reason = "do not copy the donor frontage wholesale" },
                { path = "unresolved MeshContent, TextureContent, and SurfaceAppearance media", reason = "retain only after Studio permission and visual review; otherwise use primitive wall/window/trim/glass/cornice replacements" },
                { path = "raw SchoolFrontage.rbxm archive", reason = "staged input only; never a production source dependency" },
            },
            dependencies = {
                "Selected frontage pieces use MeshPart/SurfaceAppearance/Texture content references observed in the export.",
                "Exact descendant spelling, scale, materials, and collision require a Studio import pass.",
                "Primitive wall, window, trim, glass, and cornice replacements are explicitly permitted if media access is unavailable.",
            },
            audit = {
                observed = {
                    stagedFilePresent = "PASS",
                    sha256AndSize = "PASS",
                    expectedNameMarkers = "PASS",
                    fullInstanceHierarchy = "UNAVAILABLE",
                    studioScaleAndCollision = "UNAVAILABLE",
                },
                suppliedInspection = {
                    scripts = "PASS",
                    packageLinks = "PASS",
                    remoteInstances = "PASS",
                    soundInstances = "PASS",
                    meshAndTextureReferences = "PRESENT",
                    studioImport = "UNAVAILABLE",
                },
            },
        },
        schoolUI = {
            sourceId = 111935698913817,
            displayName = "School UI",
            sourceFile = "SchoolUI.rbxm",
            observedSha256 = "6308db3450a295212c5899bb896921783f54e540e4b549d8becfbe275d878870",
            observedSizeBytes = 18105,
            provenance = {
                source = "local staged export plus supplied Person B handoff",
                localChecks = "file presence, size, SHA-256, and readable name/class markers",
                suppliedInspection = "offline RBXM chunk/class audit and prior Studio serialization inspection described in handoff",
            },
            candidateSelections = {
                { path = "HUDGui", role = "HUD layout reference for adaptation", sourceSelection = "handoff-approved" },
                { path = "PickABlasterGui", role = "sabotage/shop layout reference for adaptation", sourceSelection = "handoff-approved" },
                { path = "RoundResultsGui", role = "competition result layout reference for adaptation", sourceSelection = "handoff-approved" },
            },
            rejected = {
                { path = "donor ScreenGui runtime behavior", reason = "adapt layout only; gameplay state and remotes belong to the project UI implementation" },
                { path = "ImageContent, HoverImageContent, and PressedImageContent references", reason = "external image dependencies require permission and should not block a native primitive UI fallback" },
                { path = "raw SchoolUI.rbxm archive", reason = "staged input only; never a production source dependency" },
            },
            dependencies = {
                "The export contains Roblox ImageContent references; their availability and permission were not verified here.",
                "Adapted UI must use the frozen GameRemotes payloads and server snapshots, not donor scripts or hidden state.",
                "Native Frames, TextLabels, ImageButtons, and layout constraints are the fallback when donor images cannot resolve.",
            },
            audit = {
                observed = {
                    stagedFilePresent = "PASS",
                    sha256AndSize = "PASS",
                    expectedNameMarkers = "PASS",
                    fullInstanceHierarchy = "UNAVAILABLE",
                    studioScaleAndCollision = "NOT_APPLICABLE",
                },
                suppliedInspection = {
                    scripts = "PASS",
                    packageLinks = "PASS",
                    remoteInstances = "PASS",
                    soundInstances = "PASS",
                    imageReferences = "PRESENT",
                    studioImport = "UNAVAILABLE",
                },
            },
        },
    },
}

return Manifest
