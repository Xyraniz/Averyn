local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer

local OUTPUT_FOLDER = "GameStructureDump"
local SELECTION = {
    Structure = false,
    GUI = false,
    Remotes = false,
    Scripts = false,
    Values = false,
    PlayersTools = false,
    AvatarInspection = false,
    Visuals = false,
    Runtime = false,
    LocalSources = false,
    ModuleSources = false,
    InteractionResearch = false,
    ClosureResearch = false,
    OutgoingHook = false,
    CallbackTrace = false
}
local selectionGui
local selectionStatus
local selectionStartButton
local selectionCaptureFinished
local selectedSnapshotNodes
local dumpRunning = false
local SCHEMA_NAME = "Averyn.GameStructureDump"
local SCHEMA_VERSION = 4.0

local META_FILE = OUTPUT_FOLDER .. "/meta.json"
local TREE_FILE = OUTPUT_FOLDER .. "/structure.txt"
local STRUCTURE_FILE = OUTPUT_FOLDER .. "/structure.json"
local INSTANCES_FILE = OUTPUT_FOLDER .. "/instances.json"
local VISUAL_ASSETS_FILE = OUTPUT_FOLDER .. "/visual_assets.json"
local GUI_FILE = OUTPUT_FOLDER .. "/gui.json"
local RUNTIME_VISUAL_ASSETS_FILE = OUTPUT_FOLDER .. "/runtime_visual_assets.json"
local REMOTES_FILE = OUTPUT_FOLDER .. "/remotes.json"
local SCRIPTS_FILE = OUTPUT_FOLDER .. "/scripts.json"
local SUMMARY_FILE = OUTPUT_FOLDER .. "/summary.txt"
local INVENTORY_FILE = OUTPUT_FOLDER .. "/inventory.json"
local ATTRIBUTES_FILE = OUTPUT_FOLDER .. "/attributes.json"
local TOOLS_FILE = OUTPUT_FOLDER .. "/tools.json"
local VALUES_FILE = OUTPUT_FOLDER .. "/values.json"
local PLAYERS_FILE = OUTPUT_FOLDER .. "/players.json"
local AVATAR_INSPECTION_FILE = OUTPUT_FOLDER .. "/avatar_inspection.json"
local PLAYER_REFERENCES_FILE = OUTPUT_FOLDER .. "/player_references.json"
local STATE_FILE = OUTPUT_FOLDER .. "/state.json"
local RUNTIME_FILES = {
    Events = OUTPUT_FOLDER .. "/runtime_events.json",
    Gui = OUTPUT_FOLDER .. "/runtime_gui.json",
    EventsRemoteEvent = OUTPUT_FOLDER .. "/runtime_events_remote_event.json",
    EventsUnreliableRemoteEvent = OUTPUT_FOLDER .. "/runtime_events_unreliable_remote_event.json",
    EventsRemoteFunction = OUTPUT_FOLDER .. "/runtime_events_remote_function.json",
    EventsOther = OUTPUT_FOLDER .. "/runtime_events_other.json",
    Values = OUTPUT_FOLDER .. "/runtime_values.json",
    Attributes = OUTPUT_FOLDER .. "/runtime_attributes.json",
    Character = OUTPUT_FOLDER .. "/runtime_character.json",
    Logs = OUTPUT_FOLDER .. "/runtime_logs.json",
    Timeline = OUTPUT_FOLDER .. "/runtime_timeline.json",
    Disconnect = OUTPUT_FOLDER .. "/runtime_disconnect.json",
    Hooks = OUTPUT_FOLDER .. "/runtime_hooks.json",
    HookIntegrity = OUTPUT_FOLDER .. "/runtime_hook_integrity.json"
}
local MANIFEST_FILE = OUTPUT_FOLDER .. "/manifest.json"
local ERRORS_FILE = OUTPUT_FOLDER .. "/errors.json"
local WARNINGS_FILE = OUTPUT_FOLDER .. "/warnings.json"
local DIAGNOSTICS_FILE = OUTPUT_FOLDER .. "/diagnostics.json"
local CRASH_FILE = OUTPUT_FOLDER .. "/crash_report.json"
local PREVIOUS_RUN_FILE = OUTPUT_FOLDER .. "/previous_run_interrupted.json"
local RECOVERY_FOLDER = OUTPUT_FOLDER .. "/recovery"
local TAGS_FILE = OUTPUT_FOLDER .. "/tags.json"
local INTERACTIONS_FILE = OUTPUT_FOLDER .. "/interactions.json"
local PHYSICS_FILE = OUTPUT_FOLDER .. "/physics.json"
local REMOTE_USAGE_FILE = OUTPUT_FOLDER .. "/remote_usage.json"
local INTERACTION_RESEARCH_FILE = OUTPUT_FOLDER .. "/interaction_research.json"
local INTERACTION_EVENTS_FILE = OUTPUT_FOLDER .. "/interaction_events.json"
local SOURCE_REFERENCES_FILE = OUTPUT_FOLDER .. "/source_references.json"
local SOURCE_COVERAGE_FILE = OUTPUT_FOLDER .. "/source_coverage.json"
local CONNECTION_RESEARCH_FILE = OUTPUT_FOLDER .. "/connection_research.json"
local MODULE_SOURCES_FOLDER = OUTPUT_FOLDER .. "/modules"
local CLIENT_SOURCES_FOLDER = OUTPUT_FOLDER .. "/localscripts"

local YIELD_EVERY = 128
local lastTraversalYield = os.clock()
local lastSelectionYield = os.clock()
local MAX_SERIALIZE_DEPTH = 32

local CONFIG = {
    RecoveryEnabled = true,
    CleanupRecoveryOnSuccess = true,
    CaptureMaxPendingRecords = 12000,
    CaptureMaxArchivedRecords = 60000,
    CaptureMaxPendingBytes = 24 * 1024 * 1024,
    CaptureMaxArchiveBytes = 64 * 1024 * 1024,
    CaptureMaxRecordBytes = 512 * 1024,
    CaptureMaxObservers = 12000,
    CaptureMaxTerrainChunks = 8,
    CaptureTerrainVoxels = false,
    CaptureAnimationSampleSeconds = 0.5,
    CaptureRigSampleSeconds = 1.0,
    RecoveryFlushSeconds = 3,
    RecoverySnapshotBatch = 2500,
    RecoveryRuntimeBatch = 160,
    SkipEngineInternals = true,
    HeavyGameYieldSeconds = 0,
    HeavyGameYieldAfterNodes = 12000,
    MaxTraversalSliceSeconds = 0.014,
    MaxSelectionSliceSeconds = 0.013,
    ProgressLogEverySeconds = 2,
    ProgressLogEveryNodes = 1250,
    FastSelectiveCapture = true,
    CompactSecondaryIndexes = true,
    RecoveryIssueBatch = 80,
    DiagnosticsIntervalSeconds = 2,
    MaxInteractionRecords = 20000,
    MaxPhysicsRecords = 20000,
    MaxTagRecords = 30000,
    RuntimeTrace = true,
    RuntimeTracePostSeconds = 90,
    VisualCapture = true,
    GuiCapture = true,
    GuiMaxSnapshotEntries = 100000,
    RuntimeTraceGui = true,
    RuntimeMaxObservedGui = 4500,
    RuntimeMaxGuiChanges = 20000,
    VisualMaxSnapshotEntries = 60000,
    VisualMaxDynamicEntries = 24000,
    VisualEssentialOverflowEntries = 6000,
    VisualMaxAnimationPlaybackEntries = 3500,
    VisualAnimatorSampleInterval = 0.6,
    VisualAnimatorKeepaliveInterval = 3,
    VisualMaxTrackedAnimators = 100,
    VisualSecondPassDelay = 0.35,
    RuntimeRingWindowSeconds = 30,
    RuntimeTraceIncomingRemotes = true,
    RuntimeTraceOutgoingRemotes = false,
    InteractionMaxEvents = 14000,
    InteractionMaxSourceReferences = 14000,
    InteractionMaxReferencesPerScript = 110,
    InteractionMaxToolDescendants = 150,
    InteractionMaxObservedTools = 1200,
    InteractionMaxObservedInteractions = 1200,
    InteractionMaxGuiButtonObservers = 200,
    InteractionMaxRemoteCandidates = 6000,
    InteractionMaxConnectionRecords = 800,
    InteractionMaxClosuresPerSignal = 24,
    InteractionMaxUpvalueNodes = 900,
    RuntimeTraceDynamicRemotes = true,
    RuntimeTraceToolAttributes = true,
    RuntimeTraceAllAttributes = true,
    RuntimeTraceAllValues = true,
    RuntimeCaptureCaller = true,
    RuntimeCaptureCallerStack = false,
    RuntimeCallerStackDepth = 10,
    RuntimeCaptureInvokeReturns = true,
    RuntimeCaptureBuffers = true,
    RuntimeMaxBufferBytes = 4096,
    RuntimeMaxSerializedTableItems = 512,
    RuntimeMaxSerializedStringBytes = 16384,
    RuntimeTraceCharacter = true,
    RuntimeCharacterSampleInterval = 0.15,
    RuntimeMaxCharacterRecords = 10000,
    RuntimeCaptureLogs = true,
    RuntimeMaxLogRecords = 5000,
    RuntimeTraceHookDiagnostics = false,
    RuntimeHookIntegrityInterval = 0.20,
    RuntimeMaxHookRecords = 12000,
    RuntimeMaxHookIntegrityRecords = 4000,
    RuntimeFreezeOnDisconnectError = true,
    RuntimeFreezeErrorKeywords = {
        "267",
        "kicked",
        "kick",
        "removed",
        "expelled",
        "expuls",
        "moderation",
        "cheat",
        "desconect",
        "disconnect"
    },
    RuntimeFlushEvery = 1000,
    RuntimeFlushMinSeconds = 5.0,
    RuntimePrimeYieldEvery = 150,
    RuntimePrimeBeforeSnapshot = false,
    RuntimeFlushDuringSnapshot = false,
    RuntimeMaxEvents = 40000,
    RuntimeMaxEventsPerCategory = {
        RemoteEvent = 20000,
        UnreliableRemoteEvent = 10000,
        RemoteFunction = 8000,
        Other = 8000
    },
    RuntimeMaxTimelineRecords = 40000,
    RuntimeMaxValueChanges = 16000,
    RuntimeMaxAttributeChanges = 16000,
    RuntimeMaxObservedRemotes = 5000,
    RuntimeMaxObservedAttributes = 3500,
    RuntimeMaxObservedValues = 5000,
    ProgressCheckpointEvery = 5000,
    StateIndexMaxPerBucket = 1500,
    DecompileModuleScripts = true,
    DecompileLocalScripts = true,
    -- Applies to every Script with RunContext=Client, regardless of the game.
    CaptureClientRunContextScripts = true,
    -- Preserve the existing ByteFall pipeline, but allow local decompile() as fallback.
    UseExecutorDecompilerFallback = true,
    LocalDecompilerMaxScripts = 0, -- 0 means no arbitrary limit for accessible client scripts
    LocalDecompilerWorkers = 3,
    LocalDecompilerTimeout = 10,
    LocalDecompilerAbortAfterTimeouts = 4,
    LocalDecompilerPriority = "HierarchyDepthThenPath",
    ModuleDecompilerEndpoint = "https://decompiler.bytefall.dev/decompile",
    ModuleDecompilerWorkers = 4,
    ModuleDecompilerTimeout = 10,
    ModuleDecompilerIgnore = { "Chat", "CoreGui", "CorePackages" },
    ModuleDecompilerRetryCount = 0,
    ModuleDecompilerRetryDelay = 0.35,
    ModuleDecompilerAbortAfterTimeouts = 3,
    ModuleDecompilerProgressEvery = 10,
    ModuleDecompilerCheckpointEvery = 60,
    V38MaxObserved = 1800,
    V38MaxTags = 100,
    V38MaxDependencyEdges = 6000,
    V38MaxNestedDepth = 4,
    V38MaxNestedItems = 40,
    V38MaxAnimationMarkers = 16,
    V38DiscoverAnimationMarkers = true,
    V38MaxMarkerLookupConcurrent = 2,
    V38EffectGroupWindow = 0.45,
    V38CameraSampleSeconds = 0.2,
    V38PoseTranslationTolerance = 0.12,
    V38PoseRotationTolerance = 0.12,
    V38CaptureCallbackCalls = false
}

local executorRequest =
    (type(syn) == "table" and type(syn.request) == "function" and syn.request)
    or (type(http) == "table" and type(http.request) == "function" and http.request)
    or (type(http_request) == "function" and http_request)
    or (type(fluxus) == "table" and type(fluxus.request) == "function" and fluxus.request)
    or (type(request) == "function" and request)
    or nil

local nativeBase64Encoder =
    (type(base64_encode) == "function" and base64_encode)
    or (type(crypt) == "table" and type(crypt.base64encode) == "function" and crypt.base64encode)
    or (
        type(crypt) == "table"
        and type(crypt.base64) == "table"
        and type(crypt.base64.encode) == "function"
        and crypt.base64.encode
    )
    or nil

local capabilities = {
    writefile = type(writefile) == "function",
    getscriptbytecode = type(getscriptbytecode) == "function",
    getscripts = type(getscripts) == "function",
    getrunningscripts = type(getrunningscripts) == "function",
    getloadedmodules = type(getloadedmodules) == "function",
    getnilinstances = type(getnilinstances) == "function",
    getinstances = type(getinstances) == "function",
    decompile = type(decompile) == "function",
    http_request = type(executorRequest) == "function",
    base64_native = type(nativeBase64Encoder) == "function",
    makefolder = type(makefolder) == "function",
    isfolder = type(isfolder) == "function",
    hookmetamethod = type(hookmetamethod) == "function",
    getnamecallmethod = type(getnamecallmethod) == "function",
    newcclosure = type(newcclosure) == "function",
    checkcaller = type(checkcaller) == "function",
    getcallingscript = type(getcallingscript) == "function",
    getconnections = type(getconnections) == "function",
    getupvalues = type(debug) == "table" and type(debug.getupvalues) == "function",
    getupvalue = type(debug) == "table" and type(debug.getupvalue) == "function",
    debug_info = debug ~= nil and type(debug.info) == "function",
    buffer = type(buffer) == "table",
    buffer_len = type(buffer) == "table" and type(buffer.len) == "function",
    buffer_readu8 = type(buffer) == "table" and type(buffer.readu8) == "function",
    buffer_tostring = type(buffer) == "table" and type(buffer.tostring) == "function",
    getrawmetatable = type(getrawmetatable) == "function",
    isreadonly = type(isreadonly) == "function",
        isexecutorclosure = type(isexecutorclosure) == "function",
    iscclosure = type(iscclosure) == "function"
}

local started = os.clock()
local nodeCount = 0
local nextInstanceId = 0

local classCounts = {}
local errors = {}
local warnings = {}
local attributeIndex = {}
local toolRecords = {}
local valueRecords = {}
local playerReferences = {}
local instanceIds = setmetatable({}, { __mode = "k" })
local instanceMetaById = {}
local traversedInstances = {}
local invalidUtf8Cache = {}
local invalidUtf8StringCount = 0
local invalidClassObjects = setmetatable({}, { __mode = "k" })
local invalidClassWarned = setmetatable({}, { __mode = "k" })
local invalidClassNameCount = 0
local runtimeEventRecords = {}
local runtimeEventCategoryRecords = {
    RemoteEvent = {},
    UnreliableRemoteEvent = {},
    RemoteFunction = {},
    Other = {}
}
local runtimeEventCategoryDropped = {
    RemoteEvent = 0,
    UnreliableRemoteEvent = 0,
    RemoteFunction = 0,
    Other = 0
}
local runtimeValueRecords = {}
local runtimeAttributeRecords = {}
local runtimeCharacterRecords = {}
local runtimeLogRecords = {}
local runtimeTimelineRecords = {}
local runtimeErrorRecords = {}
local runtimeConnections = {}
local runtimeCharacterConnections = {}
local runtimeObservedRemotes = setmetatable({}, { __mode = "k" })
local runtimeObservedAttributes = setmetatable({}, { __mode = "k" })
local runtimeObservedValues = setmetatable({}, { __mode = "k" })
local runtimeObserverCounts = {
    Remotes = 0,
    Attributes = 0,
    Values = 0
}
local runtimeObserverCapWarned = {
    Remotes = false,
    Attributes = false,
    Values = false
}
local runtimeAttributeLastValues = setmetatable({}, { __mode = "k" })
local runtimeValueLastValues = setmetatable({}, { __mode = "k" })
local runtimeTraceActive = false
local runtimeHookState = {
    Active = false,
    Frozen = false,
    FreezeInfo = nil,
    LastFlushAt = 0,
    MutationsSinceFlush = 0,
    LastPruneAt = 0,
    LastGuiErrorMessage = nil,
    HookRecords = {},
    HookIntegrityRecords = {},
    HookIntegrityBaseline = nil,
    HookIntegrityLast = nil,
    HookIntegrityLastCheckAt = 0,
        FlushScheduled = false
}
local runtimeOutgoingHookInstalled = false
local runtimeStartedAt = os.clock()
local snapshotFinalized = false
local guiCapture = {
    Snapshot = {},
    Observed = setmetatable({}, { __mode = "k" }),
    Records = {},
    SnapshotOmitted = 0,
    SnapshotSaved = 0,
    ObservedCount = 0,
    OmittedObservers = 0,
    ObserverCapWarned = false
}
local visualSnapshotRecords = {}
local visualDynamicRecords = {}
local visualDynamicByInstance = setmetatable({}, { __mode = "k" })
local visualPerformanceStats = {}
local visualSnapshotSaved = 0
local visualSnapshotOmitted = 0
local visualDynamicOmitted = 0
local visualEssentialOverflowSaved = 0
local visualAnimationPlaybackRecords = {}
local visualAnimationPlaybackOmitted = 0
local visualAnimatorInstances = setmetatable({}, { __mode = "k" })
local visualAnimatorStates = setmetatable({}, { __mode = "k" })
local visualTrackedAnimatorCount = 0
local visualRuntimeIdentityIds = setmetatable({}, { __mode = "k" })
local nextVisualRuntimeIdentity = 0
local visualCaptureErrors = 0
local snapshotBusy = false
local currentStage = "init"
local currentDumpId = nil
local currentModuleSourcesFolder = nil
local currentClientSourcesFolder = nil
local checkpointStage
local journalRecord
local flushRecovery
local writeDiagnostics
local initRecovery
local recoveryLastPath = "game"
local recoveryLastClass = "DataModel"
local recoveryLastError = nil
local recoveryLastFlush = 0
local recoveryFlushBusy = false
local recoveryLastDiagnostics = 0
local recoveryState = { Folder = nil, Buffers = { Snapshot = {}, Runtime = {}, Issues = {} }, Sequences = { Snapshot = 0, Runtime = 0, Issues = 0 }, Saved = { Snapshot = 0, Runtime = 0, Issues = 0 }, FailedWrites = 0, LastFailure = nil }
local remoteUsageByKey = {}
local remoteUsageRecords = {}
local remoteUsageOverflow = 0
local interactionEvents = {}
local interactionDropped = 0
local interactionSourceReferences = {}
local interactionSourceRefsDropped = 0
local interactionObservedTools = setmetatable({}, { __mode = "k" })
local interactionObservedRemotes = setmetatable({}, { __mode = "k" })
local interactionToolCounts = { Tools = 0, Activations = 0, Equips = 0 }
local interactionRemoteLifecycleCounts = { Added = 0, Removed = 0, Renamed = 0, Reparented = 0 }
local interactionObservedRemoteCount = 0
local interactionConnectionRecords = {}
local interactionConnectionDropped = 0
local REMOTE_USAGE_LIMIT = 6000
local REMOTE_USAGE_SAMPLE_LIMIT = 12
local tagRecords = {}
local tagCounts = {}
local tagOmitted = 0
local interactionRecords = {}
local interactionOmitted = 0
local physicsRecords = {}
local physicsOmitted = 0
local INTERACTION_CLASSES = { ProximityPrompt = true, ClickDetector = true, DragDetector = true, TouchTransmitter = true, Seat = true, VehicleSeat = true, SpawnLocation = true }
local PHYSICS_CLASSES = { Weld = true, ManualWeld = true, Snap = true, Motor6D = true, WeldConstraint = true, BallSocketConstraint = true, HingeConstraint = true, PrismaticConstraint = true, RodConstraint = true, RopeConstraint = true, SpringConstraint = true, CylindricalConstraint = true, AlignPosition = true, AlignOrientation = true, LinearVelocity = true, AngularVelocity = true, VectorForce = true, Torque = true, LineForce = true, PlaneConstraint = true, NoCollisionConstraint = true, Attachment = true, Bone = true, RigidConstraint = true, AnimationConstraint = true, UniversalConstraint = true, TorsionSpringConstraint = true }

local remoteIndex = {
    RemoteEvents = {},
    UnreliableRemoteEvents = {},
    RemoteFunctions = {},
    BindableEvents = {},
    BindableFunctions = {}
}

local scriptIndex = {
    LocalScripts = {},
    ModuleScripts = {},
    Scripts = {},
    CoreScripts = {}
}

local moduleScriptQueue = {}
local clientScriptQueue = {}
local clientDecompileStats = {
    Enabled = CONFIG.DecompileLocalScripts,
    Queued = 0,
    RunContextClientQueued = 0,
    RunContextClientSucceeded = 0,
    RunContextClientFailed = 0,
    RunContextClientSkipped = 0,
    Attempted = 0,
    Succeeded = 0,
    Failed = 0,
    Skipped = 0,
    TimedOut = 0,
    Aborted = 0,
    Written = 0,
    BytecodeBytes = 0,
    SourceBytes = 0,
    ElapsedSeconds = 0,
    OutputFolder = nil
}
local moduleDecompileStats = {
    Enabled = CONFIG.DecompileModuleScripts,
    Endpoint = CONFIG.ModuleDecompilerEndpoint,
    Queued = 0,
    Attempted = 0,
    Succeeded = 0,
    Failed = 0,
    Skipped = 0,
    Ignored = 0,
    TimedOut = 0,
    Aborted = 0,
    Written = 0,
    BytecodeBytes = 0,
    SourceBytes = 0,
    ElapsedSeconds = 0
}

local inventoryToolIds = {
    Backpack = {},
    Character = {},
    StarterGear = {}
}

local F = {}
F.scriptDiscovery = {
    Active = false, Scanning = false, ByObject = setmetatable({}, { __mode = "k" }),
    ActorsByObject = setmetatable({}, { __mode = "k" }),
    ActorContexts = {}, Connections = {}, ProviderStats = {},
    BytecodeInMemory = setmetatable({}, { __mode = "k" }),
    Discovered = 0, Dynamic = 0, Detached = 0, OutsideGame = 0,
    CapturedBytecode = 0,
    BytecodeFolder = nil, CaptureFailures = 0
}
local progressLastLoggedAt = os.clock()
local progressLastCount = 0
local progressLastStage = nil

function F.log(...)
    print("[GameStructureDump]", ...)
end

function F.logProgress(force, stage)
    local now = os.clock()
    local interval = math.max(0.25, tonumber(CONFIG.ProgressLogEverySeconds) or 2)
    if not force and now - progressLastLoggedAt < interval then
        return
    end
    local elapsed = math.max(0.001, now - started)
    local rate = math.floor((nodeCount - progressLastCount) /
        math.max(0.001, now - progressLastLoggedAt) + 0.5)
    F.log(string.format("%s | %d instances | %d/s | %.1fs | %d errors, %d warnings",
        tostring(stage or currentStage), nodeCount, rate, elapsed, #errors, #warnings))
    progressLastLoggedAt = now
    progressLastCount = nodeCount
    if selectionStatus and selectionStatus.Parent then
        selectionStatus.Text = string.format("%s: %d nodes, %d/s", tostring(stage or currentStage), nodeCount, rate)
    end
end

function F.isContinuationByte(value)
    return value ~= nil and value >= 0x80 and value <= 0xBF
end

function F.sanitizeString(value)
    if type(value) ~= "string" then
        value = tostring(value)
    end

    local utf8Ok, utf8Length = pcall(utf8.len, value)
    if utf8Ok and utf8Length ~= nil then
        return value
    end

    local cached = invalidUtf8Cache[value]
    if cached then
        return cached
    end

    local output = {}
    local index = 1
    local length = #value

    while index <= length do
        local b1 = string.byte(value, index)
        local sequenceLength = 0

        if b1 <= 0x7F then
            sequenceLength = 1
        elseif b1 >= 0xC2 and b1 <= 0xDF then
            local b2 = string.byte(value, index + 1)
            if F.isContinuationByte(b2) then
                sequenceLength = 2
            end
        elseif b1 >= 0xE0 and b1 <= 0xEF then
            local b2 = string.byte(value, index + 1)
            local b3 = string.byte(value, index + 2)
            local secondValid = false

            if b1 == 0xE0 then
                secondValid = b2 ~= nil and b2 >= 0xA0 and b2 <= 0xBF
            elseif b1 == 0xED then
                secondValid = b2 ~= nil and b2 >= 0x80 and b2 <= 0x9F
            else
                secondValid = F.isContinuationByte(b2)
            end

            if secondValid and F.isContinuationByte(b3) then
                sequenceLength = 3
            end
        elseif b1 >= 0xF0 and b1 <= 0xF4 then
            local b2 = string.byte(value, index + 1)
            local b3 = string.byte(value, index + 2)
            local b4 = string.byte(value, index + 3)
            local secondValid = false

            if b1 == 0xF0 then
                secondValid = b2 ~= nil and b2 >= 0x90 and b2 <= 0xBF
            elseif b1 == 0xF4 then
                secondValid = b2 ~= nil and b2 >= 0x80 and b2 <= 0x8F
            else
                secondValid = F.isContinuationByte(b2)
            end

            if secondValid and F.isContinuationByte(b3) and F.isContinuationByte(b4) then
                sequenceLength = 4
            end
        end

        if sequenceLength > 0 then
            table.insert(output, string.sub(value, index, index + sequenceLength - 1))
            index = index + sequenceLength
        else
            table.insert(output, string.format("\\x%02X", b1))
            index = index + 1
        end
    end

    local sanitized = table.concat(output)
    invalidUtf8Cache[value] = sanitized
    invalidUtf8StringCount = invalidUtf8StringCount + 1
    return sanitized
end

function F.escapeText(value)
    value = F.sanitizeString(value)
    local output = {}

    for index = 1, #value do
        local byte = string.byte(value, index)

        if byte == 9 then
            table.insert(output, "\\t")
        elseif byte == 10 then
            table.insert(output, "\\n")
        elseif byte == 13 then
            table.insert(output, "\\r")
        elseif byte < 32 or byte == 127 then
            table.insert(output, string.format("\\x%02X", byte))
        else
            table.insert(output, string.char(byte))
        end
    end

    return table.concat(output)
end

function F.safeName(object)
    local ok, value = pcall(function()
        return object.Name
    end)

    if ok then
        return F.sanitizeString(value)
    end

    return "<unknown>"
end

function F.safeClassName(object)
    local ok, value = pcall(function()
        return object.ClassName
    end)

    if ok and type(value) == "string" then
        value = F.sanitizeString(value)
        if value ~= "" then
            return value
        end
    end

    if not invalidClassObjects[object] then
        invalidClassObjects[object] = true
        invalidClassNameCount = invalidClassNameCount + 1
    end

    return "Instance"
end

function F.safeFullName(object)
    local ok, result = pcall(function()
        return object:GetFullName()
    end)

    if ok then
        return F.sanitizeString(result)
    end

    return F.safeName(object)
end

function F.makeIssue(stage, object, message, property)
    local entry = {
        Stage = F.sanitizeString(stage),
        Error = F.sanitizeString(message)
    }

    if object then
        entry.Id = instanceIds[object]
        entry.Name = F.safeName(object)
        entry.ClassName = F.safeClassName(object)
        entry.Path = F.safeFullName(object)
    end

    if property then
        entry.Property = F.sanitizeString(property)
    end

    return entry
end

function F.recordError(stage, object, message, property)
    local entry = F.makeIssue(stage, object, message, property)
    table.insert(errors, entry)
    recoveryLastError = entry
    if journalRecord then journalRecord("Issues", { Severity = "Error", Data = entry }) end
end

function F.recordWarning(stage, object, message, property)
    local entry = F.makeIssue(stage, object, message, property)
    table.insert(warnings, entry)
    if journalRecord then journalRecord("Issues", { Severity = "Warning", Data = entry }) end
end

function F.safeGet(object, property)
    local ok, value = pcall(function()
        return object[property]
    end)

    if ok then
        return value, true, nil
    end

    return nil, false, value
end

function F.safeIsA(object, className)
    local ok, result = pcall(function()
        return object:IsA(className)
    end)

    return ok and result or false
end

-- Class inheritance does not change per instance. Cache the result per Roblox class.
-- If ClassName was unreadable, do not share an unsafe cached result.
local isaByClass = {}
function F.classIsA(object, objectClass, targetClass)
    if objectClass == "Instance" and invalidClassObjects[object] then
        return F.safeIsA(object, targetClass)
    end
    local classCache = isaByClass[objectClass]
    if not classCache then
        classCache = {}
        isaByClass[objectClass] = classCache
    end
    local result = classCache[targetClass]
    if result == nil then
        result = F.safeIsA(object, targetClass)
        classCache[targetClass] = result
    end
    return result
end

function F.safeIsDescendantOf(object, ancestor)
    if not object or not ancestor then
        return false
    end

    local ok, result = pcall(function()
        return object:IsDescendantOf(ancestor)
    end)

    return ok and result or false
end

function F.assignInstanceId(object)
    local existing = instanceIds[object]
    if existing then
        return existing
    end

    nextInstanceId = nextInstanceId + 1
    local id = nextInstanceId
    instanceIds[object] = id

    instanceMetaById[id] = {
        Id = id,
        Name = F.safeName(object),
        ClassName = F.safeClassName(object),
        Path = F.safeFullName(object),
        ReferencedOnly = true
    }

    return id
end

function F.updateInstanceMeta(object, id, parentId, name, className, path)
    local meta = instanceMetaById[id]
    if not meta then
        meta = { Id = id }
        instanceMetaById[id] = meta
    end

    meta.Name = name or F.safeName(object)
    meta.ClassName = className or F.safeClassName(object)
    meta.Path = path or F.safeFullName(object)
    meta.ParentId = parentId
    meta.ReferencedOnly = false
end

function F.makeInstanceReference(object, allowAssign)
    if not object then
        return nil
    end

    if allowAssign == nil then
        allowAssign = true
    end

    local id = instanceIds[object]
    if not id and allowAssign then
        id = F.assignInstanceId(object)
    end

    local reference = {
        Name = F.safeName(object),
        ClassName = F.safeClassName(object),
        Path = F.safeFullName(object)
    }

    if id then
        reference.Id = id
    end

    return reference
end

function F.finiteNumber(value)
    if value ~= value then
        return false
    end

    return value ~= math.huge and value ~= -math.huge
end

function F.serializeComponentNumber(value)
    if F.finiteNumber(value) then
        return value
    end

    return {
        __type = "NonFiniteNumber",
        value = F.sanitizeString(tostring(value))
    }
end

function F.optionalMap(value)
    if next(value) == nil then
        return nil
    end

    return value
end

function F.isArrayTable(value)
    local count = 0
    local highest = 0

    for key in pairs(value) do
        if type(key) ~= "number" or key < 1 or key % 1 ~= 0 then
            return false
        end

        count = count + 1
        if key > highest then
            highest = key
        end
    end

    return highest == count
end

function F.stableKey(value)
    local valueType = typeof(value)

    if valueType == "string" or valueType == "number" or valueType == "boolean" then
        return valueType .. ":" .. tostring(value)
    end

    if valueType == "EnumItem" then
        return valueType .. ":" .. tostring(value)
    end

    return valueType .. ":" .. tostring(value)
end

-- A portable comparison checksum: not cryptographic and not a security identifier.
-- Multiplication remains within the exact integer range of Luau's number type.
function F.comparisonDigest(value)
    if type(value) ~= "string" then return nil end
    local h1, h2 = 0, 1
    for index = 1, #value do
        local byte = string.byte(value, index)
        h1 = (h1 * 131 + byte) % 4294967296
        h2 = (h2 + byte) % 65521
    end
    return string.format("%08x-%04x-%d", h1, h2, #value)
end

function F.normalizeComparisonPath(path)
    return tostring(path or ""):gsub("[^%.]+", function(part)
        if part:match("^[%x]+$") and #part >= 32 and #part <= 128 then
            return "<HEX>"
        end
        if part:match("^%x%x%x%x%x%x%x%x%-[%x]+%-[%x]+%-[%x]+%-[%x]+$")
            and #part == 36 then
            return "<UUID>"
        end
        return part
    end)
end

function F.researchEvent(kind, object, details)
    if not SELECTION.InteractionResearch then return end
    if #interactionEvents >= CONFIG.InteractionMaxEvents then
        interactionDropped = interactionDropped + 1
        return
    end
    local className = object and F.safeClassName(object) or nil
    local path = object and F.safeFullName(object) or nil
    interactionEvents[#interactionEvents + 1] = {
        Time = os.clock() - runtimeStartedAt,
        Kind = kind,
        Name = object and F.safeName(object) or nil,
        ClassName = className,
        Path = path,
        NormalizedPath = path and F.normalizeComparisonPath(path) or nil,
        Details = details
    }
end

function F.scanSourceReferences(source, record, file)
    if not SELECTION.InteractionResearch or type(source) ~= "string" or not record then return end
    local tokens = {
        "require(", "getservice(", "findfirstchild(", "waitforchild(",
        "findfirstancestor(", "getdescendants(", "getchildren(",
        "fireserver(", "invokeserver(", "onclientevent", "onclientinvoke",
        "remoteevent", "remotefunction", "bindableevent", "bindablefunction",
        "getattribute(", "setattribute(", "getpropertychangedsignal(",
        "gettagged(", "getinstanceaddedsignal(", "getinstanceremovedsignal(",
        ":connect(", ":once(", ":fire(", ":invoke(",
        "activated:connect", "triggered:connect", "touched:connect",
        "raycast(", "blockcast(", "spherecast(", "shapecast(", "overlapparts(",
        "getpartsinpart(", "getpartboundsinbox(", "getpartboundsinradius(",
        "findpartonray(", "findpartonraywithignorelist(",
        "fireclient(", "fireallclients(", "invokeclient(",
        "getnetworkowner(", "setnetworkowner(", "getattributes(",
        "getconnections(", "getupvalue(", "getupvalues(", "hookfunction(",
        "hookmetamethod(", "getnamecallmethod(", "task.spawn(", "task.defer("
    }
    local lines = string.split(source, "\n")
    local perScript = 0
    for index, line in ipairs(lines) do
        if #interactionSourceReferences >= CONFIG.InteractionMaxSourceReferences then
            interactionSourceRefsDropped = interactionSourceRefsDropped + 1
            return
        end
        local lower = string.lower(line)
        local matched = {}
        for _, token in ipairs(tokens) do
            if string.find(lower, token, 1, true) then matched[#matched + 1] = token end
        end
        if #matched > 0 then
            interactionSourceReferences[#interactionSourceReferences + 1] = {
                ScriptPath = record.Path,
                ScriptClass = record.ClassName,
                File = file,
                Line = index,
                Matches = matched,
                Text = line:sub(1, 300),
                Previous = index > 1 and lines[index - 1]:sub(1, 200) or nil,
                Next = index < #lines and lines[index + 1]:sub(1, 200) or nil
            }
            perScript = perScript + 1
            if perScript >= CONFIG.InteractionMaxReferencesPerScript then break end
        end
    end
end

function F.bytesToHex(value)
    local output = table.create(math.ceil(#value / 32))

    for index = 1, #value, 32 do
        local stopIndex = math.min(index + 31, #value)
        local chunk = table.create(stopIndex - index + 1)

        for byteIndex = index, stopIndex do
            chunk[#chunk + 1] = string.format("%02X", string.byte(value, byteIndex))
        end

        output[#output + 1] = table.concat(chunk)
    end

    return table.concat(output)
end

function F.readBufferRange(value, offset, length)
    if length <= 0 then
        return ""
    end

    if capabilities.buffer_tostring then
        local ok, raw = pcall(buffer.tostring, value)
        if ok and type(raw) == "string" then
            return string.sub(raw, offset + 1, offset + length)
        end
    end

    if capabilities.buffer_readu8 then
        local bytes = table.create(length)

        for index = 0, length - 1 do
            local ok, byte = pcall(buffer.readu8, value, offset + index)
            if not ok then
                return nil
            end

            bytes[index + 1] = string.char(byte)
        end

        return table.concat(bytes)
    end

    return nil
end

function F.serializeBufferValue(value)
    local result = {
        __type = "buffer"
    }

    if not CONFIG.RuntimeCaptureBuffers then
        result.Captured = false
        result.Value = F.sanitizeString(tostring(value))
        return result
    end

    if not capabilities.buffer_len then
        result.Captured = false
        result.Error = "buffer.len unavailable"
        result.Value = F.sanitizeString(tostring(value))
        return result
    end

    local lengthOk, length = pcall(buffer.len, value)
    if not lengthOk or type(length) ~= "number" then
        result.Captured = false
        result.Error = F.sanitizeString(length)
        result.Value = F.sanitizeString(tostring(value))
        return result
    end

    result.Length = length

    local maxBytes = math.max(0, tonumber(CONFIG.RuntimeMaxBufferBytes) or 0)
    if maxBytes == 0 then
        result.Captured = false
        return result
    end

    if length <= maxBytes then
        local raw = F.readBufferRange(value, 0, length)
        if raw then
            result.Captured = true
            result.CapturedBytes = length
            result.Truncated = false
            result.Hex = F.bytesToHex(raw)
        else
            result.Captured = false
            result.Error = "buffer bytes could not be read"
        end

        return result
    end

    local prefixLength = math.floor(maxBytes / 2)
    local suffixLength = maxBytes - prefixLength
    local prefix = F.readBufferRange(value, 0, prefixLength)
    local suffix = F.readBufferRange(value, math.max(0, length - suffixLength), suffixLength)

    if prefix and suffix then
        result.Captured = true
        result.CapturedBytes = prefixLength + suffixLength
        result.Truncated = true
        result.HexPrefix = F.bytesToHex(prefix)
        result.HexSuffix = F.bytesToHex(suffix)
        result.OmittedBytes = math.max(0, length - prefixLength - suffixLength)
    else
        result.Captured = false
        result.Error = "buffer bytes could not be read"
    end

    return result
end

local serializeValue

serializeValue = function(value, state)
    if value == nil then
        return nil
    end

    state = state or {
        seen = {},
        depth = 0
    }

    if state.depth > MAX_SERIALIZE_DEPTH then
        return {
            __type = "MaxDepth",
            depth = state.depth
        }
    end

    local valueType = typeof(value)

    if valueType == "string" then
        local serializedString = F.sanitizeString(value)
        local maxStringBytes = tonumber(state.maxStringBytes)
        if maxStringBytes and maxStringBytes > 0 and #serializedString > maxStringBytes then
            local omitted = #serializedString - maxStringBytes
            return string.sub(serializedString, 1, maxStringBytes)
                .. string.format("...<truncated %d bytes>", omitted)
        end
        return serializedString
    end

    if valueType == "buffer" then
        return F.serializeBufferValue(value)
    end

    if valueType == "boolean" then
        return value
    end

    if valueType == "number" then
        if F.finiteNumber(value) then
            return value
        end

        return {
            __type = "Number",
            value = F.sanitizeString(tostring(value))
        }
    end

    if valueType == "Vector2int16" or valueType == "Vector3int16" then
        local result = {
            __type = valueType,
            x = value.X,
            y = value.Y
        }
        if valueType == "Vector3int16" then result.z = value.Z end
        return result
    end

    if valueType == "PhysicalProperties" then
        return {
            __type = "PhysicalProperties",
            Density = F.serializeComponentNumber(value.Density),
            Friction = F.serializeComponentNumber(value.Friction),
            Elasticity = F.serializeComponentNumber(value.Elasticity),
            FrictionWeight = F.serializeComponentNumber(value.FrictionWeight),
            ElasticityWeight = F.serializeComponentNumber(value.ElasticityWeight)
        }
    end

    if valueType == "Axes" then
        return { __type = "Axes", X = value.X, Y = value.Y, Z = value.Z }
    end

    if valueType == "Faces" then
        return {
            __type = "Faces", Top = value.Top, Bottom = value.Bottom,
            Left = value.Left, Right = value.Right,
            Front = value.Front, Back = value.Back
        }
    end

    if valueType == "DateTime" then
        return { __type = "DateTime", UnixTimestampMillis = value.UnixTimestampMillis }
    end

    if valueType == "TweenInfo" then
        return {
            __type = "TweenInfo", Time = value.Time,
            EasingStyle = serializeValue(value.EasingStyle),
            EasingDirection = serializeValue(value.EasingDirection),
            RepeatCount = value.RepeatCount,
            Reverses = value.Reverses,
            DelayTime = value.DelayTime
        }
    end

    if valueType == "Region3" then
        return {
            __type = "Region3", CFrame = serializeValue(value.CFrame),
            Size = serializeValue(value.Size)
        }
    end

    if valueType == "Region3int16" then
        return {
            __type = "Region3int16", Min = serializeValue(value.Min),
            Max = serializeValue(value.Max)
        }
    end

    if valueType == "Vector3" then
        return {
            __type = "Vector3",
            x = F.serializeComponentNumber(value.X),
            y = F.serializeComponentNumber(value.Y),
            z = F.serializeComponentNumber(value.Z)
        }
    end

    if valueType == "Vector2" then
        return {
            __type = "Vector2",
            x = F.serializeComponentNumber(value.X),
            y = F.serializeComponentNumber(value.Y)
        }
    end

    if valueType == "Color3" then
        return {
            __type = "Color3",
            r = F.serializeComponentNumber(value.R),
            g = F.serializeComponentNumber(value.G),
            b = F.serializeComponentNumber(value.B)
        }
    end

    if valueType == "CFrame" then
        local rawComponents = { value:GetComponents() }
        local components = {}
        for index, component in ipairs(rawComponents) do
            components[index] = F.serializeComponentNumber(component)
        end

        return {
            __type = "CFrame",
            components = components
        }
    end

    if valueType == "UDim" then
        return {
            __type = "UDim",
            scale = F.serializeComponentNumber(value.Scale),
            offset = F.serializeComponentNumber(value.Offset)
        }
    end

    if valueType == "UDim2" then
        return {
            __type = "UDim2",
            xScale = F.serializeComponentNumber(value.X.Scale),
            xOffset = F.serializeComponentNumber(value.X.Offset),
            yScale = F.serializeComponentNumber(value.Y.Scale),
            yOffset = F.serializeComponentNumber(value.Y.Offset)
        }
    end

    if valueType == "BrickColor" then
        return {
            __type = "BrickColor",
            name = F.sanitizeString(value.Name),
            number = value.Number
        }
    end

    if valueType == "EnumItem" then
        return {
            __type = "EnumItem",
            value = F.sanitizeString(tostring(value))
        }
    end

    if valueType == "Font" then
        return {
            __type = "Font",
            family = F.sanitizeString(value.Family),
            weight = serializeValue(value.Weight),
            style = serializeValue(value.Style)
        }
    end

    if valueType == "NumberRange" then
        return {
            __type = "NumberRange",
            min = F.serializeComponentNumber(value.Min),
            max = F.serializeComponentNumber(value.Max)
        }
    end

    if valueType == "Rect" then
        return {
            __type = "Rect",
            min = serializeValue(value.Min),
            max = serializeValue(value.Max)
        }
    end

    if valueType == "Ray" then
        return {
            __type = "Ray",
            origin = serializeValue(value.Origin),
            direction = serializeValue(value.Direction)
        }
    end

    if valueType == "NumberSequence" then
        local keypoints = {}
        for _, keypoint in ipairs(value.Keypoints) do
            table.insert(keypoints, {
                time = F.serializeComponentNumber(keypoint.Time),
                value = F.serializeComponentNumber(keypoint.Value),
                envelope = F.serializeComponentNumber(keypoint.Envelope)
            })
        end

        return {
            __type = "NumberSequence",
            keypoints = keypoints
        }
    end

    if valueType == "ColorSequence" then
        local keypoints = {}
        for _, keypoint in ipairs(value.Keypoints) do
            table.insert(keypoints, {
                time = F.serializeComponentNumber(keypoint.Time),
                value = serializeValue(keypoint.Value)
            })
        end

        return {
            __type = "ColorSequence",
            keypoints = keypoints
        }
    end

    if valueType == "Instance" then
        local reference = F.makeInstanceReference(value, not state.noAssignInstanceId)
        reference.__type = "Instance"
        return reference
    end

    if valueType == "table" then
        if state.seen[value] then
            return {
                __type = "CircularReference"
            }
        end

        state.seen[value] = true

        local childState = {
            seen = state.seen,
            depth = state.depth + 1,
            noAssignInstanceId = state.noAssignInstanceId,
            maxTableItems = state.maxTableItems,
            maxStringBytes = state.maxStringBytes
        }

        local result

        local maxTableItems = tonumber(state.maxTableItems)
        if maxTableItems and maxTableItems <= 0 then
            maxTableItems = nil
        end

        if F.isArrayTable(value) then
            result = {}
            local total = #value
            local limit = maxTableItems and math.min(total, maxTableItems) or total

            for index = 1, limit do
                result[index] = serializeValue(value[index], childState)
            end

            if limit < total then
                result[limit + 1] = {
                    __type = "TruncatedArray",
                    OmittedItems = total - limit
                }
            end
        else
            local entries = {}
            local totalEntries = 0

            for key, item in pairs(value) do
                totalEntries = totalEntries + 1
                if not maxTableItems or #entries < maxTableItems then
                    table.insert(entries, {
                        _sort = F.stableKey(key),
                        key = serializeValue(key, childState),
                        value = serializeValue(item, childState)
                    })
                end
            end

            table.sort(entries, function(a, b)
                return a._sort < b._sort
            end)

            for _, entry in ipairs(entries) do
                entry._sort = nil
            end

            result = {
                __type = "Table",
                entries = entries
            }

            if totalEntries > #entries then
                result.Truncated = true
                result.OmittedEntries = totalEntries - #entries
            end
        end

        state.seen[value] = nil
        return result
    end

    return {
        __type = F.sanitizeString(valueType),
        value = F.sanitizeString(tostring(value))
    }
end

function F.serializeRuntimeValue(value)
    local ok, result = pcall(serializeValue, value, {
        seen = {},
        depth = 0,
        noAssignInstanceId = true,
        maxTableItems = CONFIG.RuntimeMaxSerializedTableItems,
        maxStringBytes = CONFIG.RuntimeMaxSerializedStringBytes
    })

    if ok then
        return result
    end

    return {
        __type = "SerializationError",
        value = F.sanitizeString(result)
    }
end

function F.serializePackedRuntimeValues(packed)
    local output = {}
    for index = 1, packed.n do
        local value = packed[index]
        if value == nil then
            output[index] = { __type = "Nil" }
        else
            output[index] = F.serializeRuntimeValue(value)
        end
    end
    return output
end

function F.getAttributes(object)
    local ok, attributes = pcall(function()
        return object:GetAttributes()
    end)

    if not ok then
        F.recordError("GetAttributes", object, attributes)
        return {}
    end

    local output = {}

    for name, value in pairs(attributes) do
        local safeAttributeName = F.sanitizeString(name)
        local success, serialized = pcall(serializeValue, value)
        if success then
            output[safeAttributeName] = serialized
        else
            F.recordError("SerializeAttribute", object, serialized, safeAttributeName)
        end
    end

    return output
end

function F.getTags(object)
    local ok, tags = pcall(function()
        return CollectionService:GetTags(object)
    end)

    if not ok then
        F.recordError("GetTags", object, tags)
        return {}
    end

    for index, tag in ipairs(tags) do
        tags[index] = F.sanitizeString(tag)
    end

    table.sort(tags)
    return tags
end

F.PROPERTY_GROUPS = {
    {
        Class = "ValueBase",
        Properties = { "Value" }
    },
    {
        Class = "BasePart",
        Properties = {
            "Position",
            "Size",
            "CFrame",
            "Anchored",
            "CanCollide",
            "CanTouch",
            "CanQuery",
            "Transparency",
            "Material",
            "Color"
        }
    },
    {
        Class = "Animation",
        Properties = { "AnimationId" }
    },
    {
        Class = "Sound",
        Properties = {
            "SoundId",
            "Volume",
            "Looped",
            "PlaybackSpeed"
        }
    },
    {
        Class = "Decal",
        Properties = { "Texture", "Transparency" }
    },
    {
        Class = "Texture",
        Properties = { "Texture", "Transparency" }
    },
    {
        Class = "MeshPart",
        Properties = { "MeshId", "TextureID" }
    },
    {
        Class = "SpecialMesh",
        Properties = {
            "MeshId",
            "TextureId",
            "MeshType",
            "Scale"
        }
    },
    {
        Class = "Humanoid",
        Properties = {
            "Health",
            "MaxHealth",
            "WalkSpeed",
            "JumpPower",
            "RigType"
        }
    },
    {
        Class = "Tool",
        Properties = {
            "ToolTip",
            "CanBeDropped",
            "RequiresHandle",
            "Enabled",
            "Grip",
            "TextureId"
        }
    },
    {
        Class = "BaseScript",
        Properties = { "Disabled", "Enabled", "RunContext" }
    },
    {
        Class = "ProximityPrompt",
        Properties = {
            "ActionText",
            "ObjectText",
            "HoldDuration",
            "MaxActivationDistance",
            "KeyboardKeyCode"
        }
    }
}

-- Optional properties are always read under pcall.  Unsupported, protected and
-- newer engine properties are omitted without treating a version difference as
-- an error.  Existing property maps and output field names stay unchanged.
F.GUI_CLASSES = {
    ScreenGui = true, BillboardGui = true, SurfaceGui = true, Frame = true,
    CanvasGroup = true, ScrollingFrame = true, TextLabel = true,
    TextButton = true, TextBox = true, ImageLabel = true, ImageButton = true,
    VideoFrame = true, ViewportFrame = true, UIListLayout = true,
    UIGridLayout = true, UITableLayout = true, UIPageLayout = true,
    UIAspectRatioConstraint = true, UISizeConstraint = true,
    UITextSizeConstraint = true, UIPadding = true, UIScale = true,
    UICorner = true, UIStroke = true, UIGradient = true, UIFlexItem = true,
    UIGridStyleLayout = true, UIComponent = true, LocalizationTable = true
}

F.TEXT_GUI_CLASSES = {
    TextLabel = true, TextButton = true, TextBox = true
}

F.GUI_PROPERTY_GROUPS = {
    GuiObject = {
        "Visible", "Active", "Interactable", "Selectable", "SelectionOrder",
        "SelectionImageObject", "NextSelectionUp", "NextSelectionDown",
        "NextSelectionLeft", "NextSelectionRight", "Position", "Size",
        "AnchorPoint", "Rotation", "AutomaticSize", "SizeConstraint",
        "BackgroundColor3", "BackgroundTransparency", "BorderColor3",
        "BorderSizePixel", "BorderMode", "ClipsDescendants", "LayoutOrder",
        "ZIndex", "AbsolutePosition", "AbsoluteSize", "AbsoluteRotation",
        "AutoLocalize", "RootLocalizationTable"
    },
    GuiButton = { "AutoButtonColor", "Modal", "Selected", "Style" },
    Text = {
        "Text", "ContentText", "LocalizedText", "RichText", "Font",
        "FontFace", "TextSize", "TextScaled", "TextWrapped", "TextTruncate",
        "TextXAlignment", "TextYAlignment", "TextColor3", "TextTransparency",
        "TextStrokeColor3", "TextStrokeTransparency", "LineHeight",
        "MaxVisibleGraphemes", "TextDirection", "TextBounds", "TextFits"
    },
    Image = {
        "Image", "ImageColor3", "ImageTransparency", "ImageRectOffset",
        "ImageRectSize", "ScaleType", "SliceCenter", "SliceScale", "TileSize",
        "ResampleMode", "IsLoaded", "ContentImageSize"
    }
}

F.EXTRA_CLASS_PROPERTIES = {
    ScreenGui = { "Enabled", "DisplayOrder", "IgnoreGuiInset", "ResetOnSpawn", "ZIndexBehavior", "ScreenInsets", "ClipToDeviceSafeArea", "SafeAreaCompatibility", "OnTopOfCoreBlur" },
    BillboardGui = { "Enabled", "Adornee", "AlwaysOnTop", "Brightness", "LightInfluence", "MaxDistance", "Size", "SizeOffset", "StudsOffset", "StudsOffsetWorldSpace", "ExtentsOffset", "ExtentsOffsetWorldSpace", "PlayerToHideFrom", "ClipsDescendants", "Active", "ZIndexBehavior", "ResetOnSpawn" },
    SurfaceGui = { "Enabled", "Adornee", "AlwaysOnTop", "Brightness", "LightInfluence", "CanvasSize", "Face", "PixelsPerStud", "PixelsPerStuds", "SizingMode", "ZOffset", "ToolPunchThroughDistance", "Active", "ZIndexBehavior", "ResetOnSpawn" },
    Frame = { "Style" },
    CanvasGroup = { "GroupColor3", "GroupTransparency", "ResolutionScale" },
    ScrollingFrame = { "CanvasPosition", "CanvasSize", "AbsoluteCanvasSize", "AutomaticCanvasSize", "ScrollingDirection", "ScrollingEnabled", "ScrollBarThickness", "ScrollBarImageColor3", "ScrollBarImageTransparency", "VerticalScrollBarInset", "HorizontalScrollBarInset", "ElasticBehavior", "TopImage", "MidImage", "BottomImage" },
    TextBox = { "PlaceholderText", "PlaceholderColor3", "ClearTextOnFocus", "MultiLine", "TextEditable", "ShowNativeInput", "CursorPosition", "SelectionStart", "TextInputType", "ReturnKeyType" },
    ImageButton = { "HoverImage", "PressedImage" },
    ViewportFrame = { "CurrentCamera", "Ambient", "LightColor", "LightDirection", "ImageColor3", "ImageTransparency", "IsMirrored" },
    VideoFrame = { "Video", "Looped", "Playing", "Volume", "TimePosition", "TimeLength", "IsLoaded", "ResampleMode" },
    UIListLayout = { "Padding", "FillDirection", "HorizontalAlignment", "VerticalAlignment", "SortOrder", "Wraps", "HorizontalFlex", "VerticalFlex", "ItemLineAlignment", "AbsoluteContentSize" },
    UIGridLayout = { "CellSize", "CellPadding", "FillDirection", "FillDirectionMaxCells", "HorizontalAlignment", "VerticalAlignment", "SortOrder", "StartCorner", "AbsoluteContentSize" },
    UITableLayout = { "FillEmptySpaceColumns", "FillEmptySpaceRows", "MajorAxis", "Padding", "AbsoluteContentSize" },
    UIPageLayout = { "CurrentPage", "EasingDirection", "EasingStyle", "GamepadInputEnabled", "ScrollWheelInputEnabled", "TouchInputEnabled", "TweenTime", "Circular", "Padding", "Animated", "AbsoluteContentSize" },
    UIAspectRatioConstraint = { "AspectRatio", "AspectType", "DominantAxis" },
    UISizeConstraint = { "MinSize", "MaxSize" },
    UITextSizeConstraint = { "MinTextSize", "MaxTextSize" },
    UIPadding = { "PaddingBottom", "PaddingLeft", "PaddingRight", "PaddingTop" },
    UIScale = { "Scale" },
    UICorner = { "CornerRadius" },
    UIStroke = { "ApplyStrokeMode", "Color", "Enabled", "LineJoinMode", "Thickness", "Transparency", "StrokeSizingMode" },
    UIGradient = { "Color", "Transparency", "Rotation", "Offset", "Enabled" },
    UIFlexItem = { "FlexMode", "GrowRatio", "ShrinkRatio", "ItemLineAlignment" },
    UIGridStyleLayout = { "AbsoluteContentSize", "FillDirection", "HorizontalAlignment", "VerticalAlignment", "SortOrder" },
    LocalizationTable = { "SourceLocale", "Root", "DevelopmentLanguage" },
    Player = { "DisplayName", "UserId", "AccountAge", "Character", "CharacterAppearanceId", "Team", "TeamColor", "Neutral", "CameraMode", "CameraMaxZoomDistance", "CameraMinZoomDistance", "AutoJumpEnabled", "DevComputerMovementMode", "DevTouchMovementMode", "MembershipType", "FollowUserId", "HasVerifiedBadge" },
    Team = { "TeamColor", "AutoAssignable" },
    Camera = { "CFrame", "Focus", "CameraSubject", "CameraType", "FieldOfView", "FieldOfViewMode", "DiagonalFieldOfView", "MaxAxisFieldOfView", "ViewportSize", "HeadLocked", "HeadScale", "NearPlaneZ" },
    Lighting = { "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "TimeOfDay", "FogColor", "FogStart", "FogEnd", "GlobalShadows", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ShadowSoftness", "GeographicLatitude", "Technology", "LightingStyle", "PrioritizeLightingQuality", "ColorShift_Top", "ColorShift_Bottom" },
    Workspace = { "CurrentCamera", "Gravity", "FallenPartsDestroyHeight", "StreamingEnabled", "StreamingMinRadius", "StreamingTargetRadius", "StreamingIntegrityMode", "GlobalWind", "DistributedGameTime", "Terrain", "AirDensity", "Retargeting" },
    Terrain = { "WaterColor", "WaterReflectance", "WaterTransparency", "WaterWaveSize", "WaterWaveSpeed", "Decoration", "GrassLength", "MaxExtents", "MaterialColors" },
    Sky = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp", "SunTextureId", "MoonTextureId", "SunAngularSize", "MoonAngularSize", "StarCount", "CelestialBodiesShown" },
    Atmosphere = { "Color", "Decay", "Density", "Glare", "Haze", "Offset" },
    Clouds = { "Color", "Cover", "Density", "Enabled" },
    BloomEffect = { "Enabled", "Intensity", "Size", "Threshold" },
    BlurEffect = { "Enabled", "Size" },
    ColorCorrectionEffect = { "Enabled", "Brightness", "Contrast", "Saturation", "TintColor" },
    DepthOfFieldEffect = { "Enabled", "FarIntensity", "FocusDistance", "InFocusRadius", "NearIntensity" },
    SunRaysEffect = { "Enabled", "Intensity", "Spread" },
    ColorGradingEffect = { "Enabled", "TonemapperPreset" },
    ForceField = { "Visible" },
    Highlight = { "Adornee", "Enabled", "DepthMode", "FillColor", "FillTransparency", "OutlineColor", "OutlineTransparency" },
    ProximityPrompt = { "ActionText", "ObjectText", "Enabled", "Exclusivity", "Style", "HoldDuration", "MaxActivationDistance", "RequiresLineOfSight", "ClickablePrompt", "KeyboardKeyCode", "GamepadKeyCode", "UIOffset" },
    ClickDetector = { "MaxActivationDistance", "CursorIcon" },
    DragDetector = { "ActivatedCursorIcon", "CursorIcon", "DragStyle", "ResponseStyle", "RunLocally", "Enabled", "MaxActivationDistance", "ReferenceInstance" },
    Humanoid = { "DisplayName", "DisplayDistanceType", "HealthDisplayType", "NameDisplayDistance", "HealthDisplayDistance", "HipHeight", "AutoRotate", "PlatformStand", "Sit", "SeatPart", "MoveDirection", "Jump", "JumpHeight", "UseJumpPower", "FloorMaterial", "BreakJointsOnDeath", "RequiresNeck", "MaxSlopeAngle", "WalkToPoint", "WalkToPart" },
    Sound = { "Playing", "IsPlaying", "TimePosition", "TimeLength", "RollOffMode", "RollOffMinDistance", "RollOffMaxDistance", "EmitterSize", "SoundGroup", "PlayOnRemove", "PlaybackRegionsEnabled", "PlaybackRegion", "LoopRegion" },
    AnimationTrack = { "Animation", "IsPlaying", "TimePosition", "Length", "Looped", "Priority", "Speed", "WeightCurrent", "WeightTarget" },
    Tool = { "GripForward", "GripPos", "GripRight", "GripUp", "ManualActivationOnly" },
    Seat = { "Occupant", "Disabled" },
    VehicleSeat = { "Occupant", "Disabled", "Throttle", "Steer", "MaxSpeed", "Torque", "TurnSpeed" },
    SpawnLocation = { "Enabled", "AllowTeamChangeOnTouch", "Neutral", "TeamColor", "Duration" },
    TextChatCommand = { "PrimaryAlias", "SecondaryAlias", "Enabled", "AutocompleteVisible" },
    TextChannel = { "DisplayName", "DirectChatRequester", "ShouldDeliverCallback" },
    TextChatService = { "ChatVersion", "CreateDefaultTextChannels", "CreateDefaultCommands", "BubbleChatConfiguration", "ChatWindowConfiguration", "ChatInputBarConfiguration" },
    Model = { "PrimaryPart", "WorldPivot", "LevelOfDetail", "ModelStreamingMode", "Scale" },
    Accessory = { "AccessoryType", "AttachmentPoint" },
    Shirt = { "ShirtTemplate", "Color3" },
    Pants = { "PantsTemplate", "Color3" },
    ShirtGraphic = { "Graphic", "Color3" },
    CharacterMesh = { "BodyPart", "BaseTextureId", "OverlayTextureId", "MeshId" },
    BodyColors = { "HeadColor3", "LeftArmColor3", "LeftLegColor3", "RightArmColor3", "RightLegColor3", "TorsoColor3" },
    HumanoidDescription = {
        "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg",
        "Face", "Shirt", "Pants", "GraphicTShirt", "HairAccessory",
        "HatAccessory", "FaceAccessory", "NeckAccessory", "ShouldersAccessory",
        "FrontAccessory", "BackAccessory", "WaistAccessory", "EyebrowAccessory",
        "EyelashAccessory", "HeadColor", "TorsoColor", "LeftArmColor",
        "RightArmColor", "LeftLegColor", "RightLegColor", "HeightScale",
        "WidthScale", "DepthScale", "HeadScale", "BodyTypeScale", "ProportionScale",
        "IdleAnimation", "WalkAnimation", "RunAnimation", "JumpAnimation",
        "FallAnimation", "ClimbAnimation", "SwimAnimation", "MoodAnimation"
    },
    SpecialMesh = { "MeshId", "TextureId", "MeshType", "Scale", "Offset", "VertexColor" },
    SurfaceAppearance = { "ColorMap", "MetalnessMap", "NormalMap", "RoughnessMap", "AlphaMode", "AlphaCutoff", "Color" },
    WrapLayer = { "ReferenceMeshId", "CageMeshId", "Order", "Puffiness", "AutoSkin" },
    WrapTarget = { "CageMeshId", "Stiffness" },
    Part = { "Shape", "TopSurface", "BottomSurface", "LeftSurface", "RightSurface", "FrontSurface", "BackSurface" },
    MeshPart = { "MeshId", "TextureID", "DoubleSided", "RenderFidelity", "CollisionFidelity" },
    PathfindingModifier = { "Label", "PassThrough" },
    PathfindingLink = { "Attachment0", "Attachment1", "Label", "IsBidirectional" },
    BodyGyro = { "CFrame", "MaxTorque", "P", "D" },
    BodyPosition = { "Position", "MaxForce", "P", "D" },
    BodyVelocity = { "Velocity", "MaxForce", "P" },
    BodyAngularVelocity = { "AngularVelocity", "MaxTorque", "P" },
    BodyForce = { "Force" },
    BodyThrust = { "Force", "Location" },
    Weld = { "Part0", "Part1", "C0", "C1", "Enabled" },
    ManualWeld = { "Part0", "Part1", "C0", "C1", "Enabled" },
    Motor6D = { "Part0", "Part1", "C0", "C1", "Transform", "CurrentAngle", "DesiredAngle", "MaxVelocity", "Enabled" },
    WeldConstraint = { "Part0", "Part1", "Enabled", "Active" },
    Attachment = { "CFrame", "WorldCFrame", "Position", "WorldPosition", "Orientation", "Axis", "SecondaryAxis", "Visible" },
    Bone = { "CFrame", "WorldCFrame", "Transform", "TransformedWorldCFrame" },
    HingeConstraint = { "Attachment0", "Attachment1", "ActuatorType", "AngularSpeed", "AngularVelocity", "MotorMaxTorque", "LimitsEnabled", "LowerAngle", "UpperAngle", "TargetAngle", "ServoMaxTorque" },
    BallSocketConstraint = { "Attachment0", "Attachment1", "LimitsEnabled", "UpperAngle", "TwistLimitsEnabled", "TwistLowerAngle", "TwistUpperAngle" },
    SpringConstraint = { "Attachment0", "Attachment1", "Stiffness", "Damping", "FreeLength", "MinLength", "MaxLength" },
    RopeConstraint = { "Attachment0", "Attachment1", "Length", "Thickness", "Visible" },
    RodConstraint = { "Attachment0", "Attachment1", "Length", "Thickness", "Visible" },
    PrismaticConstraint = { "Attachment0", "Attachment1", "ActuatorType", "LimitsEnabled", "LowerLimit", "UpperLimit", "Speed", "TargetPosition" },
    AlignPosition = { "Attachment0", "Attachment1", "Mode", "Position", "MaxForce", "MaxVelocity", "Responsiveness", "RigidityEnabled", "ReactionForceEnabled", "ApplyAtCenterOfMass" },
    AlignOrientation = { "Attachment0", "Attachment1", "Mode", "CFrame", "MaxTorque", "MaxAngularVelocity", "Responsiveness", "RigidityEnabled", "ReactionTorqueEnabled" },
    LinearVelocity = { "Attachment0", "RelativeTo", "VelocityConstraintMode", "VectorVelocity", "LineVelocity", "PlaneVelocity", "MaxForce", "ForceLimitsEnabled" },
    AngularVelocity = { "Attachment0", "RelativeTo", "AngularVelocity", "MaxTorque", "TorqueLimitsEnabled" },
    VectorForce = { "Attachment0", "RelativeTo", "Force", "ApplyAtCenterOfMass" },
    LineForce = { "Attachment0", "Attachment1", "Magnitude", "InverseSquareLaw", "MaxForce" },
    Torque = { "Attachment0", "RelativeTo", "Torque" },
    Vector3Value = {},
    StringValue = {},
    IntValue = {},
    NumberValue = {}
}

F.PHYSICS_PROPERTY_GROUPS = {
    JointInstance = { "Part0", "Part1", "C0", "C1", "Enabled", "Active" },
    Constraint = { "Attachment0", "Attachment1", "Enabled", "Active", "Visible", "Color" },
    Motor6D = { "Transform", "CurrentAngle", "DesiredAngle", "MaxVelocity" },
    WeldConstraint = { "Part0", "Part1", "Enabled", "Active" },
    NoCollisionConstraint = { "Part0", "Part1", "Enabled" },
    HingeConstraint = { "ActuatorType", "AngularVelocity", "MotorMaxTorque", "LimitsEnabled", "LowerAngle", "UpperAngle", "CurrentAngle", "AngularSpeed", "ServoMaxTorque", "TargetAngle" },
    BallSocketConstraint = { "LimitsEnabled", "UpperAngle", "TwistLimitsEnabled", "TwistLowerAngle", "TwistUpperAngle" },
    SpringConstraint = { "Stiffness", "Damping", "FreeLength", "MinLength", "MaxLength", "LimitsEnabled", "CurrentLength" },
    RopeConstraint = { "Length", "Restitution", "Thickness", "CurrentDistance" },
    RodConstraint = { "Length", "Thickness", "CurrentDistance" },
    AlignPosition = { "Mode", "Position", "Responsiveness", "MaxForce", "MaxVelocity", "RigidityEnabled" },
    AlignOrientation = { "Mode", "CFrame", "Responsiveness", "MaxTorque", "MaxAngularVelocity", "RigidityEnabled" },
    LinearVelocity = { "VelocityConstraintMode", "VectorVelocity", "LineVelocity", "PlaneVelocity", "MaxForce", "RelativeTo", "ForceLimitsEnabled" },
    AngularVelocity = { "AngularVelocity", "MaxTorque", "RelativeTo" },
    VectorForce = { "Force", "RelativeTo", "ApplyAtCenterOfMass" },
    Torque = { "Torque", "RelativeTo" },
    PlaneConstraint = { "Attachment0", "Attachment1" }
}

F.EXTENDED_BASEPART_PROPERTIES = {
    "AssemblyLinearVelocity", "AssemblyAngularVelocity", "AssemblyMass",
    "AssemblyCenterOfMass", "Massless", "CollisionGroup", "CastShadow",
    "Reflectance", "MaterialVariant", "CustomPhysicalProperties", "RootPriority",
    "PivotOffset", "LocalTransparencyModifier", "Locked", "Shape",
    "TopSurface", "BottomSurface", "Velocity", "RotVelocity"
}

function F.captureExtendedProperties(object, output, className)
    local function capture(properties)
        if not properties then return end
        for _, property in ipairs(properties) do
            F.captureOptionalVisualProperty(object, output, property)
        end
    end

    if F.GUI_CLASSES[className] then
        if F.classIsA(object, className, "GuiObject") then
            capture(F.GUI_PROPERTY_GROUPS.GuiObject)
        end
        if className == "TextButton" or className == "ImageButton" then
            capture(F.GUI_PROPERTY_GROUPS.GuiButton)
        end
        if F.TEXT_GUI_CLASSES[className] then
            capture(F.GUI_PROPERTY_GROUPS.Text)
        end
        if className == "ImageLabel" or className == "ImageButton" then
            capture(F.GUI_PROPERTY_GROUPS.Image)
        end
        if F.classIsA(object, className, "UIListLayout") or F.classIsA(object, className, "UIGridStyleLayout") then
            capture(F.EXTRA_CLASS_PROPERTIES.UIGridStyleLayout)
        end
    end

    if F.classIsA(object, className, "BasePart") then
        capture(F.EXTENDED_BASEPART_PROPERTIES)
    end
    if F.classIsA(object, className, "JointInstance") then
        capture(F.PHYSICS_PROPERTY_GROUPS.JointInstance)
    end
    if F.classIsA(object, className, "Constraint") then
        capture(F.PHYSICS_PROPERTY_GROUPS.Constraint)
    end
    capture(F.PHYSICS_PROPERTY_GROUPS[className])
    capture(F.EXTRA_CLASS_PROPERTIES[className])

    if className == "LocalizationTable" then
        local ok, entries = pcall(function() return object:GetEntries() end)
        if ok and type(entries) == "table" then
            local count = #entries
            -- All entries are preserved; avoid indexing an inaccessible table.
            local success, serialized = pcall(serializeValue, entries)
            if success then
                output.Entries = serialized
                output.EntryCount = count
            end
        end
    end
end

-- Resource catalog based exclusively on Roblox class types. No names, effect
-- folders, asset IDs or game-specific paths are hardcoded.
F.VISUAL_CLASSES = {
    Lighting = true, Workspace = true, Camera = true, Terrain = true,
    Sky = true, Atmosphere = true, Clouds = true,
    BloomEffect = true, BlurEffect = true, ColorCorrectionEffect = true,
    DepthOfFieldEffect = true, SunRaysEffect = true, ColorGradingEffect = true,
    ForceField = true,
    ParticleEmitter = true, Beam = true, Trail = true,
    Fire = true, Smoke = true, Sparkles = true, Explosion = true,
    Attachment = true, Bone = true, WrapLayer = true, WrapTarget = true,
    PointLight = true, SpotLight = true, SurfaceLight = true,
    Highlight = true, SelectionBox = true, BoxHandleAdornment = true,
    SphereHandleAdornment = true, CylinderHandleAdornment = true,
    Decal = true, Texture = true, SurfaceAppearance = true,
    SpecialMesh = true, BlockMesh = true, CylinderMesh = true, FileMesh = true,
    Sound = true, SoundGroup = true, MaterialVariant = true, AudioPlayer = true, AudioEmitter = true, AudioListener = true, Wire = true, EqualizerSoundEffect = true,
    ReverbSoundEffect = true, EchoSoundEffect = true, ChorusSoundEffect = true,
    DistortionSoundEffect = true, FlangeSoundEffect = true,
    CompressorSoundEffect = true, PitchShiftSoundEffect = true,
    TremoloSoundEffect = true,
    Model = true, Folder = true, Tool = true, Accessory = true,
    BillboardGui = true, SurfaceGui = true, ScreenGui = true,
    ImageLabel = true, ImageButton = true, TextLabel = true, TextButton = true,
    TextBox = true, Frame = true, CanvasGroup = true, ScrollingFrame = true,
    VideoFrame = true, ViewportFrame = true, UIListLayout = true,
    UIGridLayout = true, UITableLayout = true, UIPageLayout = true,
    UIAspectRatioConstraint = true, UISizeConstraint = true,
    UITextSizeConstraint = true, UIPadding = true, UIScale = true,
    UIFlexItem = true, UIGradient = true,
    UICorner = true, UIStroke = true,
    Animation = true, Animator = true, AnimationController = true,
    AnimationConstraint = true, KeyframeSequence = true, Keyframe = true,
    KeyframeMarker = true, Pose = true, NumberPose = true,
    CurveAnimation = true, EulerRotationCurve = true,
    RotationCurve = true, Vector3Curve = true, FloatCurve = true,
    Humanoid = true,
    Motor6D = true, Motor = true, Weld = true, ManualWeld = true,
    ManualGlue = true, Glue = true, Snap = true, WeldConstraint = true,
    RigidConstraint = true, NoCollisionConstraint = true,
    BallSocketConstraint = true, HingeConstraint = true,
    PrismaticConstraint = true, CylindricalConstraint = true,
    SpringConstraint = true, RodConstraint = true, RopeConstraint = true,
    AlignPosition = true, AlignOrientation = true,
    UniversalConstraint = true, PlaneConstraint = true,
    TorsionSpringConstraint = true, AngularVelocity = true,
    LinearVelocity = true, VectorForce = true, Torque = true
}

F.VISUAL_ENVIRONMENT_CLASSES = {
    Lighting = true, Workspace = true, Camera = true, Terrain = true,
    Sky = true, Atmosphere = true, Clouds = true,
    BloomEffect = true, BlurEffect = true, ColorCorrectionEffect = true,
    DepthOfFieldEffect = true, SunRaysEffect = true, ColorGradingEffect = true
}

F.VISUAL_RUNTIME_WATCH_CLASSES = {
    Lighting = true, Workspace = true, Camera = true, Terrain = true, VideoFrame = true,
    Sky = true, Atmosphere = true, Clouds = true,
    BloomEffect = true, BlurEffect = true, ColorCorrectionEffect = true,
    DepthOfFieldEffect = true, SunRaysEffect = true, ColorGradingEffect = true,
    ForceField = true, PointLight = true, SpotLight = true, SurfaceLight = true,
    Highlight = true, Fire = true, Smoke = true, Sparkles = true, Explosion = true
}

F.VISUAL_TRANSIENT_EFFECT_CLASSES = {
    ParticleEmitter = true, Beam = true, Trail = true, Fire = true, VideoFrame = true,
    Smoke = true, Sparkles = true, Explosion = true,
    PointLight = true, SpotLight = true, SurfaceLight = true,
    Highlight = true, ForceField = true, Sky = true, Atmosphere = true,
    Clouds = true, BloomEffect = true, BlurEffect = true,
    ColorCorrectionEffect = true, DepthOfFieldEffect = true,
    SunRaysEffect = true, ColorGradingEffect = true,
    Decal = true, Texture = true, SurfaceAppearance = true,
    MaterialVariant = true
}

F.VISUAL_PROPERTIES = {
    MaterialVariant = { "BaseMaterial", "ColorMap", "NormalMap", "MetalnessMap", "RoughnessMap", "StudsPerTile", "Pattern", "MaterialPattern", "OverrideStudsPerTile" },
    AudioPlayer = { "AssetId", "AutoLoad", "IsReady", "Looping", "Playing", "PlaybackSpeed", "TimePosition", "Volume" },
    AudioEmitter = { "AudioInteractionGroup", "DistanceAttenuation", "AngleAttenuation", "AcousticSimulationEnabled" },
    AudioListener = { "AudioInteractionGroup", "AcousticSimulationEnabled" },
    Wire = { "SourceInstance", "TargetInstance", "SourceName", "TargetName" },
    ParticleEmitter = {
        "Texture", "Enabled", "Rate", "Lifetime", "Speed", "Drag", "Acceleration",
        "SpreadAngle", "EmissionDirection", "LockedToPart", "VelocityInheritance",
        "Rotation", "RotSpeed", "Size", "Color", "Transparency", "ZOffset",
        "LightEmission", "LightInfluence", "Brightness", "Orientation", "Squash",
        "TimeScale", "WindAffectsDrag", "Shape", "ShapeInOut", "ShapeStyle",
        "ShapePartial", "FlipbookLayout", "FlipbookMode", "FlipbookFramerate",
        "FlipbookStartRandom", "FlipbookBlendFrames", "FlipbookIncompatible",
        "FlipbookSizeX", "FlipbookSizeY", "LocalTransparencyModifier"
    },
    Lighting = {
        "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "TimeOfDay",
        "FogColor", "FogStart", "FogEnd", "GlobalShadows", "ExposureCompensation",
        "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ShadowSoftness",
        "GeographicLatitude", "Technology", "LightingStyle", "PrioritizeLightingQuality",
        "ColorShift_Top", "ColorShift_Bottom"
    },
    Workspace = {
        "CurrentCamera", "Terrain", "Gravity", "FallenPartsDestroyHeight",
        "StreamingEnabled", "StreamingMinRadius", "StreamingTargetRadius",
        "StreamingIntegrityMode", "GlobalWind", "AirDensity"
    },
    Camera = {
        "CameraType", "FieldOfView", "FieldOfViewMode", "DiagonalFieldOfView",
        "MaxAxisFieldOfView", "ViewportSize", "HeadLocked", "HeadScale", "NearPlaneZ"
    },
    Terrain = {
        "WaterColor", "WaterReflectance", "WaterTransparency", "WaterWaveSize",
        "WaterWaveSpeed", "Decoration", "GrassLength", "MaxExtents", "MaterialColors"
    },
    Sky = {
        "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp",
        "SunTextureId", "MoonTextureId", "SunAngularSize", "MoonAngularSize",
        "StarCount", "CelestialBodiesShown"
    },
    Atmosphere = { "Color", "Decay", "Density", "Glare", "Haze", "Offset" },
    Clouds = { "Color", "Cover", "Density", "Enabled" },
    BloomEffect = { "Enabled", "Intensity", "Size", "Threshold" },
    BlurEffect = { "Enabled", "Size" },
    ColorCorrectionEffect = { "Enabled", "Brightness", "Contrast", "Saturation", "TintColor" },
    DepthOfFieldEffect = { "Enabled", "FarIntensity", "FocusDistance", "InFocusRadius", "NearIntensity" },
    SunRaysEffect = { "Enabled", "Intensity", "Spread" },
    ColorGradingEffect = { "Enabled", "TonemapperPreset" },
    ForceField = { "Visible" },
    VideoFrame = { "Video", "Looped", "Playing", "Volume", "TimePosition", "TimeLength", "IsLoaded", "ResampleMode" },
    Beam = {
        "Attachment0", "Attachment1", "Texture", "TextureLength", "TextureMode",
        "TextureSpeed", "Color", "Transparency", "Width0", "Width1", "CurveSize0",
        "CurveSize1", "Segments", "FaceCamera", "Enabled", "ZOffset",
        "LightEmission", "LightInfluence", "Brightness"
    },
    Trail = {
        "Attachment0", "Attachment1", "Texture", "TextureLength", "TextureMode",
        "Color", "Transparency", "WidthScale", "Lifetime", "MinLength", "MaxLength",
        "FaceCamera", "Enabled", "LightEmission", "LightInfluence", "Brightness"
    },
    Attachment = { "CFrame", "Position", "Orientation", "Axis", "SecondaryAxis", "Visible", "WorldCFrame" },
    Bone = { "CFrame", "Position", "Orientation", "Transform", "TransformedWorldCFrame" },
    Fire = { "Color", "SecondaryColor", "Heat", "Size", "Enabled", "TimeScale" },
    Smoke = { "Color", "Opacity", "RiseVelocity", "Size", "Enabled", "TimeScale" },
    Sparkles = { "SparkleColor", "Enabled", "TimeScale" },
    Explosion = { "Position", "BlastRadius", "BlastPressure", "DestroyJointRadiusPercent", "ExplosionType", "Visible" },
    PointLight = { "Color", "Brightness", "Range", "Shadows", "Enabled" },
    SpotLight = { "Color", "Brightness", "Range", "Shadows", "Enabled", "Angle", "Face" },
    SurfaceLight = { "Color", "Brightness", "Range", "Shadows", "Enabled", "Angle", "Face" },
    Highlight = { "Adornee", "Enabled", "FillColor", "FillTransparency", "OutlineColor", "OutlineTransparency", "DepthMode" },
    SelectionBox = { "Adornee", "Color3", "Transparency", "SurfaceColor3", "SurfaceTransparency", "LineThickness", "Visible" },
    Decal = { "Texture", "Color3", "Transparency", "Face", "ZIndex" },
    Texture = { "Texture", "Color3", "Transparency", "Face", "StudsPerTileU", "StudsPerTileV", "OffsetStudsU", "OffsetStudsV" },
    SurfaceAppearance = { "ColorMap", "MetalnessMap", "NormalMap", "RoughnessMap", "AlphaMode", "AlphaCutoff", "Color" },
    SpecialMesh = { "MeshId", "TextureId", "MeshType", "Scale", "Offset", "VertexColor" },
    BlockMesh = { "Scale", "Offset", "VertexColor" },
    CylinderMesh = { "Scale", "Offset", "VertexColor" },
    Sound = {
        "SoundId", "Volume", "PlaybackSpeed", "Looped", "PlayOnRemove", "TimePosition",
        "RollOffMaxDistance", "RollOffMinDistance", "RollOffMode", "EmitterSize",
        "SoundGroup", "PlaybackRegionsEnabled", "PlaybackRegion", "LoopRegion"
    },
    SoundGroup = { "Volume" },
    EqualizerSoundEffect = { "Enabled", "LowGain", "MidGain", "HighGain", "Priority" },
    ReverbSoundEffect = { "Enabled", "DecayTime", "Density", "Diffusion", "DryLevel", "WetLevel", "Priority" },
    EchoSoundEffect = { "Enabled", "Delay", "DryLevel", "Feedback", "WetLevel", "Priority" },
    ChorusSoundEffect = { "Enabled", "Depth", "Mix", "Rate", "Priority" },
    DistortionSoundEffect = { "Enabled", "Level", "Priority" },
    FlangeSoundEffect = { "Enabled", "Depth", "Mix", "Rate", "Priority" },
    CompressorSoundEffect = { "Enabled", "Attack", "GainMakeup", "Ratio", "Release", "SideChain", "Threshold", "Priority" },
    PitchShiftSoundEffect = { "Enabled", "Octave", "Priority" },
    TremoloSoundEffect = { "Enabled", "Depth", "Duty", "Frequency", "Priority" },
    Animation = { "AnimationId" },
    BillboardGui = { "Adornee", "AlwaysOnTop", "Brightness", "ClipsDescendants", "Enabled", "LightInfluence", "MaxDistance", "Size", "SizeOffset", "StudsOffset", "StudsOffsetWorldSpace" },
    SurfaceGui = { "Adornee", "AlwaysOnTop", "Brightness", "CanvasSize", "Enabled", "Face", "LightInfluence", "PixelsPerStuds", "SizingMode", "ZOffset" },
    ScreenGui = { "Enabled", "DisplayOrder", "IgnoreGuiInset", "ResetOnSpawn", "ZIndexBehavior" },
    ImageLabel = { "Image", "ImageColor3", "ImageTransparency", "ImageRectOffset", "ImageRectSize", "ScaleType", "SliceCenter", "SliceScale", "ResampleMode", "Size", "Position", "Rotation", "BackgroundTransparency" },
    ImageButton = { "Image", "ImageColor3", "ImageTransparency", "ImageRectOffset", "ImageRectSize", "ScaleType", "SliceCenter", "SliceScale", "ResampleMode", "Size", "Position", "Rotation", "BackgroundTransparency" },
    UIGradient = { "Color", "Transparency", "Rotation", "Offset", "Enabled" },
    UICorner = { "CornerRadius" },
    UIStroke = { "Color", "Transparency", "Thickness", "ApplyStrokeMode", "LineJoinMode", "Enabled" },
    Model = { "PrimaryPart", "WorldPivot", "LevelOfDetail", "ModelStreamingMode" },
    Tool = { "Grip", "TextureId", "Enabled" },
    Humanoid = { "RigType", "HipHeight", "Health", "MaxHealth", "AutoRotate", "BreakJointsOnDeath", "RequiresNeck" },
    Motor6D = { "Part0", "Part1", "C0", "C1", "Enabled", "Transform", "CurrentAngle", "DesiredAngle", "MaxVelocity" },
    Motor = { "Part0", "Part1", "C0", "C1", "Enabled", "CurrentAngle", "DesiredAngle", "MaxVelocity" },
    Weld = { "Part0", "Part1", "C0", "C1", "Enabled" },
    ManualWeld = { "Part0", "Part1", "C0", "C1", "Enabled" },
    ManualGlue = { "Part0", "Part1", "C0", "C1", "Enabled" },
    Glue = { "Part0", "Part1", "C0", "C1", "Enabled" },
    Snap = { "Part0", "Part1", "C0", "C1", "Enabled" },
    WeldConstraint = { "Part0", "Part1", "Enabled", "Active" },
    RigidConstraint = { "Attachment0", "Attachment1", "Enabled", "Active" },
    NoCollisionConstraint = { "Part0", "Part1", "Enabled" },
    AnimationConstraint = { "Attachment0", "Attachment1", "Enabled", "Transform", "IsKinematic", "C0", "C1", "Part0", "Part1" },
    BallSocketConstraint = { "Attachment0", "Attachment1", "Enabled", "LimitsEnabled", "UpperAngle", "TwistLimitsEnabled", "TwistLowerAngle", "TwistUpperAngle", "MaxFrictionTorque", "Restitution" },
    HingeConstraint = { "Attachment0", "Attachment1", "Enabled", "ActuatorType", "AngularSpeed", "AngularVelocity", "TargetAngle", "MotorMaxTorque", "ServoMaxTorque", "LimitsEnabled", "LowerAngle", "UpperAngle" },
    PrismaticConstraint = { "Attachment0", "Attachment1", "Enabled", "ActuatorType", "Speed", "Velocity", "TargetPosition", "LowerLimit", "UpperLimit", "LimitsEnabled", "MotorMaxForce", "ServoMaxForce" },
    CylindricalConstraint = { "Attachment0", "Attachment1", "Enabled", "ActuatorType", "AngularActuatorType", "AngularVelocity", "AngularSpeed", "TargetAngle", "TargetPosition", "LimitsEnabled" },
    SpringConstraint = { "Attachment0", "Attachment1", "Enabled", "FreeLength", "Stiffness", "Damping", "MaxLength", "MinLength", "LimitsEnabled" },
    RodConstraint = { "Attachment0", "Attachment1", "Enabled", "Length", "Thickness", "LimitsEnabled", "MinLength", "MaxLength" },
    RopeConstraint = { "Attachment0", "Attachment1", "Enabled", "Length", "Thickness", "Restitution", "WinchEnabled", "WinchTarget" },
    AlignPosition = { "Attachment0", "Attachment1", "Enabled", "Mode", "Position", "MaxForce", "Responsiveness", "RigidityEnabled", "ApplyAtCenterOfMass", "ReactionForceEnabled" },
    AlignOrientation = { "Attachment0", "Attachment1", "Enabled", "Mode", "CFrame", "MaxTorque", "Responsiveness", "RigidityEnabled", "ReactionTorqueEnabled" },
    UniversalConstraint = { "Attachment0", "Attachment1", "Enabled", "LimitsEnabled", "MaxAngle" },
    PlaneConstraint = { "Attachment0", "Attachment1", "Enabled" },
    TorsionSpringConstraint = { "Attachment0", "Attachment1", "Enabled", "Stiffness", "Damping", "MaxAngle", "LimitsEnabled" },
    AngularVelocity = { "Attachment0", "Attachment1", "Enabled", "AngularVelocity", "MaxTorque", "RelativeTo", "ReactionTorqueEnabled" },
    LinearVelocity = { "Attachment0", "Attachment1", "Enabled", "VectorVelocity", "LineVelocity", "PlaneVelocity", "RelativeTo", "MaxForce", "ForceLimitsEnabled" },
    VectorForce = { "Attachment0", "Enabled", "Force", "RelativeTo", "ApplyAtCenterOfMass" },
    Torque = { "Attachment0", "Enabled", "Torque", "RelativeTo" },
    KeyframeSequence = { "Priority", "Loop" },
    Keyframe = { "Time" },
    KeyframeMarker = { "Value" },
    Pose = { "CFrame", "Weight", "EasingStyle", "EasingDirection", "MaskWeight" },
    NumberPose = { "Value", "Weight", "EasingStyle", "EasingDirection" },
    CurveAnimation = { "Priority", "Loop" },
    FloatCurve = { "Length" },
    Vector3Curve = { "Length" },
    RotationCurve = { "Length" },
    EulerRotationCurve = { "Length" }
}

F.VISUAL_PART_PROPERTIES = {
    "CFrame", "Size", "Position", "Color", "Material", "MaterialVariant",
    "Transparency", "Reflectance", "CastShadow", "Anchored", "CanCollide",
    "CanQuery", "CanTouch", "CollisionGroup", "Massless", "Shape", "PivotOffset"
}

F.VISUAL_PART_CLASSES = {
    Part = true, MeshPart = true, UnionOperation = true, WedgePart = true,
    CornerWedgePart = true, TrussPart = true, Seat = true, VehicleSeat = true,
    SpawnLocation = true, NegateOperation = true, IntersectOperation = true
}

F.VISUAL_MESH_PROPERTIES = {
    "MeshId", "TextureID", "DoubleSided", "RenderFidelity", "CollisionFidelity"
}

F.VISUAL_ESSENTIAL_CLASSES = {
    Motor6D = true, Motor = true, Weld = true, ManualWeld = true,
    WeldConstraint = true, AnimationConstraint = true, RigidConstraint = true,
    Animation = true, Animator = true, AnimationController = true,
    ParticleEmitter = true, Beam = true, Trail = true, Sound = true,
    Fire = true, Smoke = true, Sparkles = true, Explosion = true,
    PointLight = true, SpotLight = true, SurfaceLight = true, Highlight = true,
    ForceField = true, VideoFrame = true, Atmosphere = true, Clouds = true,
    BloomEffect = true, BlurEffect = true, ColorCorrectionEffect = true,
    DepthOfFieldEffect = true, SunRaysEffect = true, ColorGradingEffect = true,
    Lighting = true, Terrain = true, Sky = true,
    Attachment = true, MeshPart = true, SpecialMesh = true,
    KeyframeSequence = true, Keyframe = true, Pose = true
}

function F.isVisualAsset(object, className)
    className = className or F.safeClassName(object)
    return F.VISUAL_CLASSES[className] == true or F.VISUAL_PART_CLASSES[className] == true
end

function F.captureOptionalVisualProperty(object, output, property)
    if output[property] ~= nil then return end
    local ok, value = pcall(function() return object[property] end)
    if not ok or value == nil then return end
    local serializedOk, serialized = pcall(serializeValue, value, {
        seen = {}, depth = 0, noAssignInstanceId = true
    })
    if serializedOk then
        output[property] = serialized
    else
        visualCaptureErrors = visualCaptureErrors + 1
    end
end

F.VISUAL_REFERENCE_PROPERTIES = {
    Motor6D = { "Part0", "Part1" }, Motor = { "Part0", "Part1" },
    Weld = { "Part0", "Part1" }, ManualWeld = { "Part0", "Part1" },
    ManualGlue = { "Part0", "Part1" }, Glue = { "Part0", "Part1" },
    Snap = { "Part0", "Part1" }, WeldConstraint = { "Part0", "Part1" },
    NoCollisionConstraint = { "Part0", "Part1" },
    RigidConstraint = { "Attachment0", "Attachment1" },
    AnimationConstraint = { "Attachment0", "Attachment1" },
    BallSocketConstraint = { "Attachment0", "Attachment1" },
    HingeConstraint = { "Attachment0", "Attachment1" },
    PrismaticConstraint = { "Attachment0", "Attachment1" },
    CylindricalConstraint = { "Attachment0", "Attachment1" },
    SpringConstraint = { "Attachment0", "Attachment1" },
    RodConstraint = { "Attachment0", "Attachment1" },
    RopeConstraint = { "Attachment0", "Attachment1" },
    AlignPosition = { "Attachment0", "Attachment1" },
    AlignOrientation = { "Attachment0", "Attachment1" },
    UniversalConstraint = { "Attachment0", "Attachment1" },
    PlaneConstraint = { "Attachment0", "Attachment1" },
    TorsionSpringConstraint = { "Attachment0", "Attachment1" },
    AngularVelocity = { "Attachment0" }, LinearVelocity = { "Attachment0" },
    VectorForce = { "Attachment0" }, Torque = { "Attachment0" },
    Beam = { "Attachment0", "Attachment1" },
    Trail = { "Attachment0", "Attachment1" },
    Workspace = { "CurrentCamera", "Terrain" },
    Camera = { "CameraSubject" }
}

function F.getVisualRuntimeId(object)
    if not object then return nil end
    local id = visualRuntimeIdentityIds[object]
    if not id then
        nextVisualRuntimeIdentity = nextVisualRuntimeIdentity + 1
        id = nextVisualRuntimeIdentity
        visualRuntimeIdentityIds[object] = id
    end
    return id
end

function F.addVisualProperties(object, output, className)
    if not CONFIG.VisualCapture or not F.isVisualAsset(object, className) then return end
    if F.VISUAL_PART_CLASSES[className] then
        for _, property in ipairs(F.VISUAL_PART_PROPERTIES) do
            F.captureOptionalVisualProperty(object, output, property)
        end
    end
    if className == "MeshPart" then
        for _, property in ipairs(F.VISUAL_MESH_PROPERTIES) do
            F.captureOptionalVisualProperty(object, output, property)
        end
    end
    local visualProperties = F.VISUAL_PROPERTIES[className]
    if visualProperties then
        for _, property in ipairs(visualProperties) do
            F.captureOptionalVisualProperty(object, output, property)
        end
    end
    if className == "Animator" then
        output.PlayingAnimationTracks = F.getAnimatorPlaybackTracks(object)
    end
    local links = F.VISUAL_REFERENCE_PROPERTIES[className]
    if links then
        for _, property in ipairs(links) do
            local readOk, target = pcall(function() return object[property] end)
            if readOk and target and typeof(target) == "Instance" then
                local reference = output[property]
                if type(reference) == "table" and reference.__type == "Instance" then
                    if not reference.Id then
                        reference.Id = F.assignInstanceId(target)
                    end
                    reference.VisualRuntimeId = F.getVisualRuntimeId(target)
                end
            end
        end
        local missing = nil
        for _, property in ipairs(links) do
            if output[property] == nil then
                missing = missing or {}
                missing[#missing + 1] = property
            end
        end
        if missing then
            output._MissingVisualLinks = missing
        end
    end
end

function F.getVisualAncestors(object)
    local result = {}
    local cursor, depth = object.Parent, 0
    while cursor and depth < 64 do
        table.insert(result, 1, {
            Name = F.safeName(cursor),
            ClassName = F.safeClassName(cursor),
            Path = F.safeFullName(cursor)
        })
        cursor = cursor.Parent
        depth = depth + 1
    end
    return result
end

function F.getAnimatorPlaybackTracks(animator)
    local ok, tracks = pcall(function()
        return animator:GetPlayingAnimationTracks()
    end)
    if not ok or type(tracks) ~= "table" then
        return nil
    end
    local result = {}
    for _, track in ipairs(tracks) do
        local record = {}
        local properties = {
            "Name", "IsPlaying", "Looped", "Priority", "Speed", "Length",
            "TimePosition", "WeightCurrent", "WeightTarget"
        }
        for _, property in ipairs(properties) do
            F.captureOptionalVisualProperty(track, record, property)
        end
        local animationOk, animation = pcall(function() return track.Animation end)
        if animationOk and animation then
            record.Animation = F.makeInstanceReference(animation, false)
            local idOk, animationId = pcall(function() return animation.AnimationId end)
            if idOk and animationId then
                record.AnimationId = F.sanitizeString(animationId)
            end
        end
        result[#result + 1] = record
    end
    table.sort(result, function(a, b)
        local an = tostring(a.AnimationId or a.Name or "")
        local bn = tostring(b.AnimationId or b.Name or "")
        if an ~= bn then return an < bn end
        return tostring(a.Name or "") < tostring(b.Name or "")
    end)
    return result
end

function F.registerVisualAnimator(animator)
    if not CONFIG.VisualCapture or visualAnimatorInstances[animator] then return end
    if visualTrackedAnimatorCount >= math.max(0, CONFIG.VisualMaxTrackedAnimators) then return end
    visualTrackedAnimatorCount = visualTrackedAnimatorCount + 1
    visualAnimatorInstances[animator] = true
end

function F.captureAnimatorPlayback(animator, pass)
    if not CONFIG.VisualCapture or not visualAnimatorInstances[animator] then return end
    local tracks = F.getAnimatorPlaybackTracks(animator)
    if not tracks then return end
    local current = os.clock() - runtimeStartedAt
    local signatureParts = {}
    for _, track in ipairs(tracks) do
        signatureParts[#signatureParts + 1] = table.concat({
            tostring(track.AnimationId or track.Name or ""),
            tostring(track.Priority and track.Priority.value or ""),
            tostring(track.Speed or ""), tostring(track.Looped or false)
        }, "|")
    end
    local signature = table.concat(signatureParts, ";")
    local state = visualAnimatorStates[animator]
    local keepalive = math.max(0.25, tonumber(CONFIG.VisualAnimatorKeepaliveInterval) or 3)
    if state and state.Signature == signature and current - state.LastSaved < keepalive then
        return
    end
    visualAnimatorStates[animator] = { Signature = signature, LastSaved = current }
    if #visualAnimationPlaybackRecords >= math.max(0, CONFIG.VisualMaxAnimationPlaybackEntries) then
        visualAnimationPlaybackOmitted = visualAnimationPlaybackOmitted + 1
        return
    end
    visualAnimationPlaybackRecords[#visualAnimationPlaybackRecords + 1] = {
        TimeSeconds = current,
        CapturePass = pass,
        Animator = F.makeInstanceReference(animator, false),
        Tracks = tracks
    }
end

function F.newVisualPerformanceSummary()
    return {
        TotalVisualInstances = 0, ClassCounts = {},
        ParticleEmitters = 0, EnabledParticleEmitters = 0,
        ConfiguredParticleRatePerSecond = 0, EstimatedConcurrentParticlesAtConfiguredRate = 0,
        Beams = 0, EnabledBeams = 0, Trails = 0, EnabledTrails = 0,
        LegacyEffects = 0, EnabledLegacyEffects = 0,
        Lights = 0, EnabledLights = 0, ShadowCastingLights = 0,
        PostEffects = 0, EnabledPostEffects = 0, PostEffectsByClass = {},
        Parts = 0, CastShadowParts = 0, UnanchoredParts = 0, MeshParts = 0,
        SurfaceAppearances = 0, DecalsAndTextures = 0,
        Sounds = 0, PlayingSounds = 0, AudioPlayers = 0, PlayingAudioPlayers = 0,
        VideoFrames = 0, PlayingVideoFrames = 0,
        WorldSettings = {}
    }
end

function F.accumulateVisualPerformance(summary, className, properties)
    properties = type(properties) == "table" and properties or {}
    summary.TotalVisualInstances = summary.TotalVisualInstances + 1
    summary.ClassCounts[className] = (summary.ClassCounts[className] or 0) + 1

    if className == "ParticleEmitter" then
        summary.ParticleEmitters = summary.ParticleEmitters + 1
        if properties.Enabled == true then
            summary.EnabledParticleEmitters = summary.EnabledParticleEmitters + 1
            local rate = tonumber(properties.Rate) or 0
            local lifetime = properties.Lifetime
            local maximumLifetime = type(lifetime) == "table" and tonumber(lifetime.max) or 0
            summary.ConfiguredParticleRatePerSecond = summary.ConfiguredParticleRatePerSecond + rate
            summary.EstimatedConcurrentParticlesAtConfiguredRate =
                summary.EstimatedConcurrentParticlesAtConfiguredRate + rate * math.max(0, maximumLifetime or 0)
        end
    elseif className == "Beam" then
        summary.Beams = summary.Beams + 1
        if properties.Enabled == true then summary.EnabledBeams = summary.EnabledBeams + 1 end
    elseif className == "Trail" then
        summary.Trails = summary.Trails + 1
        if properties.Enabled == true then summary.EnabledTrails = summary.EnabledTrails + 1 end
    elseif className == "Fire" or className == "Smoke" or className == "Sparkles" or className == "Explosion" then
        summary.LegacyEffects = summary.LegacyEffects + 1
        if properties.Enabled == true or (className == "Explosion" and properties.Visible ~= false) then
            summary.EnabledLegacyEffects = summary.EnabledLegacyEffects + 1
        end
    elseif className == "PointLight" or className == "SpotLight" or className == "SurfaceLight" then
        summary.Lights = summary.Lights + 1
        if properties.Enabled == true then
            summary.EnabledLights = summary.EnabledLights + 1
            if properties.Shadows == true then summary.ShadowCastingLights = summary.ShadowCastingLights + 1 end
        end
    elseif className == "BloomEffect" or className == "BlurEffect" or className == "ColorCorrectionEffect"
        or className == "DepthOfFieldEffect" or className == "SunRaysEffect" or className == "ColorGradingEffect" then
        summary.PostEffects = summary.PostEffects + 1
        summary.PostEffectsByClass[className] = (summary.PostEffectsByClass[className] or 0) + 1
        if properties.Enabled == true then summary.EnabledPostEffects = summary.EnabledPostEffects + 1 end
    elseif F.VISUAL_PART_CLASSES[className] then
        summary.Parts = summary.Parts + 1
        if properties.CastShadow == true then summary.CastShadowParts = summary.CastShadowParts + 1 end
        if properties.Anchored == false then summary.UnanchoredParts = summary.UnanchoredParts + 1 end
        if className == "MeshPart" then summary.MeshParts = summary.MeshParts + 1 end
    elseif className == "SurfaceAppearance" then
        summary.SurfaceAppearances = summary.SurfaceAppearances + 1
    elseif className == "Decal" or className == "Texture" then
        summary.DecalsAndTextures = summary.DecalsAndTextures + 1
    elseif className == "Sound" then
        summary.Sounds = summary.Sounds + 1
        if properties.Playing == true or properties.IsPlaying == true then
            summary.PlayingSounds = summary.PlayingSounds + 1
        end
    elseif className == "AudioPlayer" then
        summary.AudioPlayers = summary.AudioPlayers + 1
        if properties.Playing == true then summary.PlayingAudioPlayers = summary.PlayingAudioPlayers + 1 end
    elseif className == "VideoFrame" then
        summary.VideoFrames = summary.VideoFrames + 1
        if properties.Playing == true then summary.PlayingVideoFrames = summary.PlayingVideoFrames + 1 end
    end

    if className == "Lighting" then
        summary.WorldSettings.Lighting = {
            GlobalShadows = properties.GlobalShadows,
            LightingStyle = properties.LightingStyle,
            Technology = properties.Technology,
            Brightness = properties.Brightness,
            ClockTime = properties.ClockTime,
            FogStart = properties.FogStart,
            FogEnd = properties.FogEnd
        }
    elseif className == "Workspace" then
        summary.WorldSettings.Workspace = {
            Gravity = properties.Gravity,
            GlobalWind = properties.GlobalWind,
            StreamingEnabled = properties.StreamingEnabled
        }
    elseif className == "Terrain" then
        summary.WorldSettings.Terrain = {
            Decoration = properties.Decoration,
            GrassLength = properties.GrassLength,
            WaterTransparency = properties.WaterTransparency,
            WaterWaveSize = properties.WaterWaveSize,
            WaterWaveSpeed = properties.WaterWaveSpeed
        }
    elseif className == "Camera" then
        summary.WorldSettings.Camera = {
            FieldOfView = properties.FieldOfView,
            FieldOfViewMode = properties.FieldOfViewMode
        }
    end
end

function F.buildVisualPerformanceSummary(records)
    local summary = F.newVisualPerformanceSummary()
    for _, record in ipairs(records or {}) do
        F.accumulateVisualPerformance(summary, record.ClassName, record.Properties)
    end
    return summary
end

function F.makeVisualRecord(object, id, parentId, name, className, path, attributes, tags, properties, withAncestors)
    F.V38.trackAssets(object, properties, withAncestors and "RuntimeVisual" or "SnapshotVisual")
    if not withAncestors then
        F.accumulateVisualPerformance(visualPerformanceStats, className, properties)
    end
    local parent = object.Parent
    local compact = CONFIG.CompactSecondaryIndexes and SELECTION.Structure and not withAncestors
    local preserveProperties = F.VISUAL_ENVIRONMENT_CLASSES[className] == true
        or (F.VISUAL_PROPERTIES[className] ~= nil and not F.VISUAL_PART_CLASSES[className])
    return {
        Id = id,
        Name = name,
        ClassName = className,
        Path = path,
        ParentId = parentId,
        ParentPath = (not compact and parent) and F.safeFullName(parent) or nil,
        VisualRuntimeId = withAncestors and F.getVisualRuntimeId(object) or nil,
        ParentVisualRuntimeId = withAncestors and F.getVisualRuntimeId(parent) or nil,
        Ancestors = withAncestors and F.getVisualAncestors(object) or nil,
        Attributes = not compact and F.optionalMap(attributes) or nil,
        Tags = not compact and tags or nil,
        Properties = (not compact or preserveProperties) and F.optionalMap(properties) or nil
    }
end

function F.captureDynamicVisual(object, pass)
    if not runtimeTraceActive or not CONFIG.VisualCapture then return end
    local className = F.safeClassName(object)
    if not F.isVisualAsset(object, className) then return end

    local existing = visualDynamicByInstance[object]
    if not existing and #visualDynamicRecords >= math.max(0, CONFIG.VisualMaxDynamicEntries) then
        if not F.VISUAL_ESSENTIAL_CLASSES[className]
            or visualEssentialOverflowSaved >= math.max(0, CONFIG.VisualEssentialOverflowEntries)
        then
            visualDynamicOmitted = visualDynamicOmitted + 1
            return
        end
        visualEssentialOverflowSaved = visualEssentialOverflowSaved + 1
    end

    if className == "Animator" then
        F.registerVisualAnimator(object)
        F.captureAnimatorPlayback(object, pass)
    end
    local name = F.safeName(object)
    local path = F.safeFullName(object)
    local properties = F.getUsefulProperties(object, className)
    local attributes = F.getAttributes(object)
    local tags = F.getTags(object)
    local record = F.makeVisualRecord(
        object, instanceIds[object],
        object.Parent and instanceIds[object.Parent] or nil,
        name, className, path, attributes, tags, properties, true
    )
    record.DynamicId = existing and existing.DynamicId or (#visualDynamicRecords + 1)
    record.FirstObservedSeconds = existing and existing.FirstObservedSeconds or (os.clock() - runtimeStartedAt)
    record.LastObservedSeconds = os.clock() - runtimeStartedAt
    record.CapturePass = pass
    record.Observations = (existing and existing.Observations or 0) + 1
    if existing then
        for key, value in pairs(record) do existing[key] = value end
    else
        visualDynamicByInstance[object] = record
        visualDynamicRecords[#visualDynamicRecords + 1] = record
    end
end

function F.buildVisualDocument(records, dynamic)
    return {
        DumpId = currentDumpId,
        Scope = dynamic and "ObservedWhileRunning" or "Snapshot",
        CaptureAllNames = true,
        ClassBasedSelection = true,
        IndexedPropertiesSource = not dynamic and SELECTION.Structure and CONFIG.CompactSecondaryIndexes and "structure.json" or nil,
        Description = "Visual instances visible to this client. No access to server-only/unreplicated assets.",
        Total = #records,
        OmittedByCap = dynamic and visualDynamicOmitted or visualSnapshotOmitted,
        SerializationErrors = visualCaptureErrors,
        EssentialOverflowSaved = dynamic and visualEssentialOverflowSaved or nil,
        AnimationPlaybackOmitted = dynamic and visualAnimationPlaybackOmitted or nil,
        AnimationPlayback = dynamic and visualAnimationPlaybackRecords or nil,
        VisualRuntimeIdScope = dynamic and "SnapshotAndRuntimeLocal" or nil,
        PerformanceSummary = dynamic and F.buildVisualPerformanceSummary(records) or visualPerformanceStats,
        PerformanceSummaryCaveat = "Structural estimates from client-visible properties; not measured GPU frame cost or guaranteed FPS impact.",
        Assets = records
    }
end

local REMOTE_BUCKETS = {
    RemoteEvent = "RemoteEvents",
    UnreliableRemoteEvent = "UnreliableRemoteEvents",
    RemoteFunction = "RemoteFunctions",
    BindableEvent = "BindableEvents",
    BindableFunction = "BindableFunctions"
}

local SCRIPT_BUCKETS = {
    LocalScript = "LocalScripts",
    ModuleScript = "ModuleScripts",
    Script = "Scripts",
    CoreScript = "CoreScripts"
}

function F.captureProperty(object, output, property)
    local value, readable, readError = F.safeGet(object, property)

    if not readable then
        F.recordError("ReadProperty", object, readError, property)
        return
    end

    if value == nil then
        return
    end

    local ok, serialized = pcall(serializeValue, value)
    if ok then
        output[property] = serialized
    else
        F.recordError("SerializeProperty", object, serialized, property)
    end
end

function F.getUsefulProperties(object, className)
    local data = {}
    className = className or F.safeClassName(object)

    for _, group in ipairs(F.PROPERTY_GROUPS) do
        if F.classIsA(object, className, group.Class) then
            for _, property in ipairs(group.Properties) do
                F.captureProperty(object, data, property)
            end
        end
    end

    F.captureExtendedProperties(object, data, className)
    F.addVisualProperties(object, data, className)

    if REMOTE_BUCKETS[className] then
        data.RemoteType = className
    end

    if SCRIPT_BUCKETS[className] then
        data.ScriptType = className
    end

    return data
end

function F.makeGuiRecord(object, id, parentId, name, className, path, properties)
    return {
        Id = id,
        ParentId = parentId,
        Name = name,
        ClassName = className,
        Path = path,
        Properties = (not CONFIG.CompactSecondaryIndexes or not SELECTION.Structure) and F.optionalMap(properties) or nil
    }
end

function F.captureSnapshotGui(object, id, parentId, name, className, path, properties)
    if not CONFIG.GuiCapture or not F.GUI_CLASSES[className] then return end
    if #guiCapture.Snapshot >= CONFIG.GuiMaxSnapshotEntries then
        guiCapture.SnapshotOmitted = guiCapture.SnapshotOmitted + 1
        return
    end
    guiCapture.Snapshot[#guiCapture.Snapshot + 1] = F.makeGuiRecord(
        object, id, parentId, name, className, path, properties
    )
    guiCapture.SnapshotSaved = guiCapture.SnapshotSaved + 1
end

local LIVE_GUI_FIELDS = {
    Text = true, ContentText = true, PlaceholderText = true,
    Visible = true, Enabled = true, Image = true, Video = true,
    DisplayName = true, Adornee = true
}

function F.appendGuiRuntimeRecord(object, eventName, property)
    if not runtimeTraceActive or not CONFIG.RuntimeTraceGui then return end
    local record = {
        Time = os.clock() - runtimeStartedAt,
        Event = eventName,
        Id = F.assignInstanceId(object),
        Name = F.safeName(object),
        ClassName = F.safeClassName(object),
        Path = F.safeFullName(object)
    }
    if property then
        local value, readable = F.safeGet(object, property)
        if not readable then return end
        record.Property = property
        record.IsNil = value == nil
        if value ~= nil then record.Value = F.serializeRuntimeValue(value) end
    else
        record.Properties = F.getUsefulProperties(object, record.ClassName)
    end
    guiCapture.Records[#guiCapture.Records + 1] = record
    if journalRecord then journalRecord("Runtime", { Kind = "Gui", Data = record }) end
    F.maybeFlushRuntimeTrace()
end

local runtimeCoreGui = nil
if CONFIG.SkipEngineInternals then
    local ok, service = pcall(game.GetService, game, "CoreGui")
    if ok then runtimeCoreGui = service end
end

function F.watchRuntimeGui(object, eventName)
    if selectionGui and (object == selectionGui or F.safeIsDescendantOf(object, selectionGui)) then return end
    if not CONFIG.RuntimeTraceGui or not runtimeTraceActive then return end
    if runtimeCoreGui and F.safeIsDescendantOf(object, runtimeCoreGui) then return end
    local className = F.safeClassName(object)
    if not F.GUI_CLASSES[className] then return end

    local tracked = guiCapture.Observed[object]
    if not tracked then
        if guiCapture.ObservedCount >= CONFIG.RuntimeMaxObservedGui then
            guiCapture.OmittedObservers = guiCapture.OmittedObservers + 1
            if not guiCapture.ObserverCapWarned then
                guiCapture.ObserverCapWarned = true
                F.recordWarning("RuntimeGuiObserverCap", object, "GUI observer cap reached")
            end
            return
        end
        guiCapture.Observed[object] = true
        guiCapture.ObservedCount = guiCapture.ObservedCount + 1
        local ok, connection = pcall(function()
            return object.Changed:Connect(function(property)
                if runtimeTraceActive and LIVE_GUI_FIELDS[property] then
                    F.appendGuiRuntimeRecord(object, "Changed", property)
                end
            end)
        end)
        if ok and connection then
            table.insert(runtimeConnections, connection)
        else
            guiCapture.Observed[object] = nil
            guiCapture.ObservedCount = guiCapture.ObservedCount - 1
        end
    end
    if eventName then
        F.appendGuiRuntimeRecord(object, eventName)
    end
end

function F.registerAttributes(id, name, className, path, attributes)
    if next(attributes) == nil then
        return
    end

    table.insert(attributeIndex, {
        Id = id,
        Name = name,
        ClassName = className,
        Path = path,
        Attributes = attributes
    })
end

function F.getRemoteClientMetadata(object, className)
    local metadata = {}

    if (className == "RemoteEvent" or className == "UnreliableRemoteEvent") and capabilities.getconnections then
        local signalOk, signal = pcall(function()
            return object.OnClientEvent
        end)

        if signalOk and signal then
            local connectionsOk, connections = pcall(getconnections, signal)
            if connectionsOk and type(connections) == "table" then
                metadata.ClientConnectionCount = #connections
            end
        end
    elseif className == "RemoteFunction" then
        local callbackOk, callback = pcall(function()
            return object.OnClientInvoke
        end)

        if callbackOk then
            metadata.HasOnClientInvoke = type(callback) == "function"

            if type(callback) == "function" and debug and type(debug.info) == "function" then
                local infoOk, source, line, name = pcall(debug.info, callback, "sln")
                if infoOk then
                    metadata.OnClientInvokeDebug = {
                        Source = source and F.sanitizeString(source) or nil,
                        Line = line,
                        Name = name and F.sanitizeString(name) or nil
                    }
                end
            end
        end
    end

    return F.optionalMap(metadata)
end

function F.registerRemote(object, id, name, className, parentId, path, attributes, tags)
    local bucket = REMOTE_BUCKETS[className]
    if not bucket then
        return
    end

    local record = {
        Id = id,
        Name = name,
        ClassName = className,
        Path = path,
        ParentId = parentId,
        Attributes = F.optionalMap(attributes),
        Tags = tags
    }

    local clientMetadata = F.getRemoteClientMetadata(object, className)
    if clientMetadata then
        record.Client = clientMetadata
    end

    table.insert(remoteIndex[bucket], record)
end

function F.moduleDecompileIgnoreReason(path)
    local cleanPath = tostring(path or "")
    for _, ignoredRoot in ipairs(CONFIG.ModuleDecompilerIgnore or {}) do
        local rootName = tostring(ignoredRoot)
        if cleanPath == rootName or cleanPath:sub(1, #rootName + 1) == rootName .. "." then
            return "ignored by DecompileIgnore: " .. rootName
        end
    end
    return nil
end

function F.addScriptDiscoverySource(record, source)
    source = source or "Hierarchy"
    record.DiscoverySources = record.DiscoverySources or {}
    for _, existing in ipairs(record.DiscoverySources) do
        if existing == source then return end
    end
    record.DiscoverySources[#record.DiscoverySources + 1] = source
end

function F.registerScriptActor(object, record)
    local ancestor = F.safeGet(object, "Parent")
    local steps = 0
    while ancestor and steps < 128 do
        if F.safeClassName(ancestor) == "Actor" then
            local context = F.scriptDiscovery.ActorsByObject[ancestor]
            if not context then
                local actorId = F.assignInstanceId(ancestor)
                context = {
                    Id = actorId, Name = F.safeName(ancestor),
                    Path = F.safeFullName(ancestor), ScriptIds = {}
                }
                F.scriptDiscovery.ActorsByObject[ancestor] = context
                F.scriptDiscovery.ActorContexts[#F.scriptDiscovery.ActorContexts + 1] = context
            end
            context._seen = context._seen or {}
            if not context._seen[record.Id] then
                context._seen[record.Id] = true
                context.ScriptIds[#context.ScriptIds + 1] = record.Id
            end
            record.ActorContext = { Id = context.Id, Path = context.Path }
            return
        end
        ancestor = F.safeGet(ancestor, "Parent")
        steps = steps + 1
    end
end

function F.registerScript(object, id, name, className, parentId, path, properties, discoverySource)
    local bucket = SCRIPT_BUCKETS[className]
    if not bucket then return nil end
    properties = properties or {}
    local existing = F.scriptDiscovery.ByObject[object]
    if existing then
        -- An enumerator can see an object before the tree traversal reaches it.
        -- Refresh metadata but never add the same script or queue entry twice.
        existing.Name = name
        existing.Path = path
        existing.ParentId = parentId
        existing.Detached = F.safeGet(object, "Parent") == nil
        existing.OutsideGame = not F.safeIsDescendantOf(object, game)
        if properties.Disabled ~= nil then existing.Disabled = properties.Disabled end
        if properties.Enabled ~= nil then existing.Enabled = properties.Enabled end
        F.addScriptDiscoverySource(existing, discoverySource)
        F.registerScriptActor(object, existing)
        return existing
    end

    local record = {
        Id = id, Name = name, ClassName = className, Path = path,
        ParentId = parentId, Detached = F.safeGet(object, "Parent") == nil,
        OutsideGame = not F.safeIsDescendantOf(object, game)
    }
    F.addScriptDiscoverySource(record, discoverySource)
    if properties.Disabled ~= nil then record.Disabled = properties.Disabled end
    if properties.Enabled ~= nil then record.Enabled = properties.Enabled end

    if className == "Script" then
        local runContext, readable = F.safeGet(object, "RunContext")
        if readable and runContext ~= nil then
            record.RunContext = F.sanitizeString(tostring(runContext))
        elseif type(properties.RunContext) == "table" then
            record.RunContext = properties.RunContext.value
        end
    elseif type(properties.RunContext) == "table" then
        record.RunContext = properties.RunContext.value
    end

    record.ClientExecutable = className == "LocalScript"
        or (className == "Script" and
            (record.RunContext == "Enum.RunContext.Client" or record.RunContext == "Client"))

    F.scriptDiscovery.ByObject[object] = record
    F.scriptDiscovery.Discovered = F.scriptDiscovery.Discovered + 1
    if record.Detached then F.scriptDiscovery.Detached = F.scriptDiscovery.Detached + 1 end
    if record.OutsideGame then
        F.scriptDiscovery.OutsideGame = F.scriptDiscovery.OutsideGame + 1
    end
    if discoverySource and discoverySource ~= "Hierarchy" then
        F.scriptDiscovery.Dynamic = F.scriptDiscovery.Dynamic + 1
    end
    F.registerScriptActor(object, record)
    table.insert(scriptIndex[bucket], record)

    if record.ClientExecutable and CONFIG.DecompileLocalScripts
        and (className == "LocalScript" or CONFIG.CaptureClientRunContextScripts) then
        table.insert(clientScriptQueue, { Object = object, Record = record })
        clientDecompileStats.Queued = clientDecompileStats.Queued + 1
        if className == "Script" then
            clientDecompileStats.RunContextClientQueued = clientDecompileStats.RunContextClientQueued + 1
        end
    end

    if className == "ModuleScript" and CONFIG.DecompileModuleScripts then
        local ignoreReason = F.moduleDecompileIgnoreReason(path)
        if ignoreReason then
            record.Decompile = { Status = "Skipped", Reason = ignoreReason }
            moduleDecompileStats.Skipped = moduleDecompileStats.Skipped + 1
            moduleDecompileStats.Ignored = moduleDecompileStats.Ignored + 1
        else
            table.insert(moduleScriptQueue, { Object = object, Record = record })
            moduleDecompileStats.Queued = moduleDecompileStats.Queued + 1
        end
    end
    return record
end

function F.registerValue(object, id, name, className, parentId, path, attributes, tags)
    if not F.safeIsA(object, "ValueBase") then
        return
    end

    local rawValue, readable, readError = F.safeGet(object, "Value")
    local record = {
        Id = id,
        Name = name,
        ClassName = className,
        Path = path,
        ParentId = parentId,
        Attributes = F.optionalMap(attributes),
        Tags = tags,
        Readable = readable
    }

    if readable then
        if rawValue == nil then
            record.IsNil = true
        else
            record.Value = serializeValue(rawValue)
        end
    else
        record.ReadError = F.sanitizeString(readError)
    end

    table.insert(valueRecords, record)
end

local backpack = LocalPlayer and LocalPlayer:FindFirstChildOfClass("Backpack") or nil
local character = LocalPlayer and LocalPlayer.Character or nil
local starterGear = LocalPlayer and LocalPlayer:FindFirstChild("StarterGear") or nil

local playerDescriptors = {}
local playerReferenceKeys = {}

function F.preparePlayerDescriptors()
    playerDescriptors = {}

    for _, player in ipairs(Players:GetPlayers()) do
        local descriptor = {
            Player = player,
            Name = player.Name,
            DisplayName = player.DisplayName,
            UserId = player.UserId,
            Character = player.Character,
            Backpack = player:FindFirstChildOfClass("Backpack"),
            PlayerGui = player:FindFirstChildOfClass("PlayerGui"),
            StarterGear = player:FindFirstChild("StarterGear")
        }

        table.insert(playerDescriptors, descriptor)
    end

    table.sort(playerDescriptors, function(a, b)
        if a.UserId ~= b.UserId then
            return a.UserId < b.UserId
        end

        return a.Name < b.Name
    end)
end

function F.addPlayerReference(descriptor, objectId, field, matchKind, value)
    local key = table.concat({
        tostring(descriptor.UserId),
        tostring(objectId),
        tostring(field),
        tostring(matchKind)
    }, "|")

    if playerReferenceKeys[key] then
        return
    end

    playerReferenceKeys[key] = true
    table.insert(playerReferences, {
        PlayerName = F.sanitizeString(descriptor.Name),
        DisplayName = F.sanitizeString(descriptor.DisplayName),
        UserId = descriptor.UserId,
        ObjectId = objectId,
        Field = F.sanitizeString(field),
        MatchKind = F.sanitizeString(matchKind),
        Value = serializeValue(value)
    })
end

function F.scanValueForPlayerReferences(objectId, field, value)
    local valueType = typeof(value)

    for _, descriptor in ipairs(playerDescriptors) do
        if valueType == "string" then
            local lowered = string.lower(value)
            local username = string.lower(descriptor.Name)
            local displayName = string.lower(descriptor.DisplayName)
            local userIdString = tostring(descriptor.UserId)
            if value == descriptor.Name then
                F.addPlayerReference(descriptor, objectId, field, "Username", value)
            elseif #username > 0 and string.find(lowered, username, 1, true) then
                F.addPlayerReference(descriptor, objectId, field, "UsernameContained", value)
            end
            if descriptor.DisplayName ~= descriptor.Name and #displayName >= 3 then
                if value == descriptor.DisplayName then
                    F.addPlayerReference(descriptor, objectId, field, "DisplayName", value)
                elseif string.find(lowered, displayName, 1, true) then
                    F.addPlayerReference(descriptor, objectId, field, "DisplayNameContained", value)
                end
            end
            if value == userIdString then
                F.addPlayerReference(descriptor, objectId, field, "UserIdString", value)
            elseif #userIdString >= 6 and string.find(value, userIdString, 1, true)
                and not string.find(string.lower(field), "image", 1, true)
                and not string.find(string.lower(field), "texture", 1, true)
            then
                F.addPlayerReference(descriptor, objectId, field, "UserIdContained", value)
            end
        elseif valueType == "number" and value == descriptor.UserId then
            F.addPlayerReference(descriptor, objectId, field, "UserIdNumber", value)
        elseif valueType == "Instance" then
            if value == descriptor.Player then
                F.addPlayerReference(descriptor, objectId, field, "PlayerInstance", value)
            elseif descriptor.Character and value == descriptor.Character then
                F.addPlayerReference(descriptor, objectId, field, "CharacterInstance", value)
            elseif descriptor.Backpack and value == descriptor.Backpack then
                F.addPlayerReference(descriptor, objectId, field, "BackpackInstance", value)
            elseif descriptor.PlayerGui and value == descriptor.PlayerGui then
                F.addPlayerReference(descriptor, objectId, field, "PlayerGuiInstance", value)
            end
        end
    end
end

function F.scanAttributesForPlayerReferences(objectId, attributes)
    for name, value in pairs(attributes) do
        F.scanValueForPlayerReferences(objectId, "Attribute:" .. F.sanitizeString(name), value)
    end
end

function F.findTopServiceName(object)
    local current = object
    local previous = object

    while current do
        previous = current
        local parent, readable = F.safeGet(current, "Parent")
        if not readable or parent == nil then
            break
        end

        if parent == game then
            return F.safeName(current)
        end

        current = parent
    end

    return F.safeName(previous)
end

function F.describeToolLocation(object, source)
    local result = {
        Location = source or F.findTopServiceName(object)
    }

    for _, descriptor in ipairs(playerDescriptors) do
        local ownerLocation

        if descriptor.Backpack and F.safeIsDescendantOf(object, descriptor.Backpack) then
            ownerLocation = "PlayerBackpack"
        elseif descriptor.Character and F.safeIsDescendantOf(object, descriptor.Character) then
            ownerLocation = "PlayerCharacter"
        elseif descriptor.StarterGear and F.safeIsDescendantOf(object, descriptor.StarterGear) then
            ownerLocation = "PlayerStarterGear"
        end

        if ownerLocation then
            result.Location = ownerLocation
            result.OwnerName = F.sanitizeString(descriptor.Name)
            result.OwnerUserId = descriptor.UserId
            result.IsLocalPlayer = descriptor.Player == LocalPlayer
            break
        end
    end

    return result
end

function F.resolveInventorySource(object, inheritedSource)
    if object == backpack then
        return "Backpack"
    end

    if object == character then
        return "Character"
    end

    if object == starterGear then
        return "StarterGear"
    end

    return inheritedSource
end

function F.createToolRecord(object, id, name, className, path, source, attributes, properties)
    local location = F.describeToolLocation(object, source)
    local record = {
        Id = id,
        Name = name,
        ClassName = className,
        Path = path,
        Source = source,
        Location = location.Location,
        OwnerName = location.OwnerName,
        OwnerUserId = location.OwnerUserId,
        IsLocalPlayer = location.IsLocalPlayer,
        Attributes = F.optionalMap(attributes),
        Properties = F.optionalMap(properties),
        HandleId = nil,
        AnimationIds = {},
        SoundIds = {},
        ValueIds = {},
        DescendantIds = {},
        DescendantCount = 0
    }

    table.insert(toolRecords, record)

    if source and inventoryToolIds[source] then
        table.insert(inventoryToolIds[source], id)
    end

    return {
        Instance = object,
        Record = record
    }
end

function F.registerToolDescendant(toolState, object, id, className, name)
    if not toolState then
        return
    end

    local record = toolState.Record
    table.insert(record.DescendantIds, id)
    record.DescendantCount = record.DescendantCount + 1

    if className == "Animation" then
        table.insert(record.AnimationIds, id)
    end

    if className == "Sound" then
        table.insert(record.SoundIds, id)
    end

    if F.safeIsA(object, "ValueBase") then
        table.insert(record.ValueIds, id)
    end

    local parent, parentReadable = F.safeGet(object, "Parent")
    if parentReadable and parent == toolState.Instance and name == "Handle" and record.HandleId == nil then
        record.HandleId = id
    end
end

local flushRuntimeTrace
local freezeRuntimeTrace

function F.shouldPrimeRuntimeAttributes(object)
    if not CONFIG.RuntimeTraceAllAttributes and not CONFIG.RuntimeTraceToolAttributes then
        return false
    end
    local maxObservers = tonumber(CONFIG.RuntimeMaxObservedAttributes) or 0
    if maxObservers > 0 and (runtimeObserverCounts.Attributes or 0) >= maxObservers then
        return false
    end
    return true
end

function F.trimRuntimeArray(records, maxCount, cutoffTime)
    local firstKeep = 1
    local total = #records

    if cutoffTime ~= nil then
        while firstKeep <= total do
            local record = records[firstKeep]
            local recordTime = record and record.Time

            if type(recordTime) ~= "number" or recordTime >= cutoffTime then
                break
            end

            firstKeep = firstKeep + 1
        end
    end

    local expired = firstKeep - 1
    local remaining = total - expired
    local overflow = 0

    if maxCount and maxCount >= 0 and remaining > maxCount then
        overflow = remaining - maxCount
        firstKeep = firstKeep + overflow
    end

    local removeCount = firstKeep - 1
    if removeCount > 0 then
        local kept = total - firstKeep + 1

        if kept > 0 and type(table.move) == "function" then
            table.move(records, firstKeep, total, 1, records)
        elseif kept > 0 then
            for source = firstKeep, total do
                records[source - firstKeep + 1] = records[source]
            end
        end

        for index = kept + 1, total do
            records[index] = nil
        end
    end

    return expired, overflow
end

function F.pruneRuntimeCaches(force)
    local now = os.clock()

    if not force and now - runtimeHookState.LastPruneAt < 1 then
        return
    end

    runtimeHookState.LastPruneAt = now

    local elapsed = now - runtimeStartedAt
    local window = math.max(0, tonumber(CONFIG.RuntimeRingWindowSeconds) or 0)
    local cutoff = window > 0 and math.max(0, elapsed - window) or nil

    F.trimRuntimeArray(runtimeEventRecords, CONFIG.RuntimeMaxEvents, cutoff)
    F.trimRuntimeArray(runtimeValueRecords, CONFIG.RuntimeMaxValueChanges, cutoff)
    F.trimRuntimeArray(runtimeAttributeRecords, CONFIG.RuntimeMaxAttributeChanges, cutoff)
    F.trimRuntimeArray(runtimeCharacterRecords, CONFIG.RuntimeMaxCharacterRecords, cutoff)
    F.trimRuntimeArray(runtimeLogRecords, CONFIG.RuntimeMaxLogRecords, cutoff)
    F.trimRuntimeArray(guiCapture.Records, CONFIG.RuntimeMaxGuiChanges, cutoff)
    F.trimRuntimeArray(runtimeTimelineRecords, CONFIG.RuntimeMaxTimelineRecords, cutoff)
    F.trimRuntimeArray(runtimeErrorRecords, 256, cutoff)
    F.trimRuntimeArray(
        runtimeHookState.HookRecords,
        CONFIG.RuntimeMaxHookRecords,
        cutoff
    )
    F.trimRuntimeArray(
        runtimeHookState.HookIntegrityRecords,
        CONFIG.RuntimeMaxHookIntegrityRecords,
        cutoff
    )

    for category, records in pairs(runtimeEventCategoryRecords) do
        local maxCount = CONFIG.RuntimeMaxEventsPerCategory
            and CONFIG.RuntimeMaxEventsPerCategory[category]
            or CONFIG.RuntimeMaxEvents

        local _, overflow = F.trimRuntimeArray(records, maxCount, cutoff)
        if overflow > 0 then
            runtimeEventCategoryDropped[category] =
                (runtimeEventCategoryDropped[category] or 0) + overflow
        end
    end
end

function F.scheduleRuntimeFlush()
    if not flushRuntimeTrace or runtimeHookState.FlushScheduled then
        return
    end

    runtimeHookState.FlushScheduled = true
    task.defer(function()
        runtimeHookState.FlushScheduled = false

        if not flushRuntimeTrace then
            return
        end

        local ok, flushError = pcall(flushRuntimeTrace)
        if not ok then
            F.recordError("RuntimeFlush", nil, flushError)
        end
    end)
end

function F.maybeFlushRuntimeTrace()
    runtimeHookState.MutationsSinceFlush = runtimeHookState.MutationsSinceFlush + 1
    F.pruneRuntimeCaches(false)

    if not flushRuntimeTrace then
        return
    end

    if snapshotBusy
        and not CONFIG.RuntimeFlushDuringSnapshot
        and not runtimeHookState.Frozen
    then
        return
    end

    local every = math.max(1, tonumber(CONFIG.RuntimeFlushEvery) or 1000)
    local minSeconds = math.max(0, tonumber(CONFIG.RuntimeFlushMinSeconds) or 0)
    local now = os.clock()

    if runtimeHookState.MutationsSinceFlush >= every
        and now - runtimeHookState.LastFlushAt >= minSeconds
    then
        runtimeHookState.MutationsSinceFlush = 0
        runtimeHookState.LastFlushAt = now
        F.scheduleRuntimeFlush()
    end
end

function F.appendRuntimeTimeline(record)
    if type(record) ~= "table" then
        return
    end

    if record.Time == nil then
        record.Time = os.clock() - runtimeStartedAt
    end

    table.insert(runtimeTimelineRecords, record)
end

function F.classifyRuntimeRemote(remote, path)
    local className = F.safeClassName(remote)
    if className == "RemoteEvent" or className == "UnreliableRemoteEvent"
        or className == "RemoteFunction" then
        return className
    end
    return "Other"
end

function F.captureRuntimeCallerStack()
    if not CONFIG.RuntimeCaptureCaller
        or not CONFIG.RuntimeCaptureCallerStack
        or not capabilities.debug_info
    then
        return nil
    end

    local frames = {}
    local maxDepth = math.max(1, tonumber(CONFIG.RuntimeCallerStackDepth) or 10)

    for level = 4, 3 + maxDepth do
        local ok, source, line, name = pcall(debug.info, level, "sln")
        if not ok or source == nil then
            break
        end

        table.insert(frames, {
            Level = level,
            Source = F.sanitizeString(source),
            Line = line,
            Name = name and F.sanitizeString(name) or nil
        })
    end

    return #frames > 0 and frames or nil
end

function F.getRuntimeCallerInfo()
    local callerInfo = nil
    local callerScript = nil

    if CONFIG.RuntimeCaptureCaller and capabilities.getcallingscript then
        local ok, result = pcall(getcallingscript)
        if ok and typeof(result) == "Instance" then
            callerScript = result
            callerInfo = F.makeInstanceReference(result, false)

            if callerInfo then
                if not callerInfo.Name or callerInfo.Name == "" then
                    callerInfo.Name = F.safeName(result)
                end
                if not callerInfo.Path or callerInfo.Path == "" then
                    callerInfo.Path = F.safeFullName(result)
                end
            end
        end
    end

    local isExecutor = nil
    if capabilities.checkcaller then
        local ok, result = pcall(checkcaller)
        if ok then
            isExecutor = result and true or false
        end
    end

    local stack = F.captureRuntimeCallerStack()
    if callerInfo and stack and stack[1] then
        callerInfo.DebugSource = stack[1].Source
        callerInfo.DebugLine = stack[1].Line
        callerInfo.DebugName = stack[1].Name
    end

    return callerInfo, callerScript, isExecutor, stack
end

function F.describeRuntimeHookValue(value)
    local description = {
        Type = typeof(value),
        Text = F.sanitizeString(tostring(value))
    }

    local fingerprintParts = {
        description.Type,
        description.Text
    }

    if type(value) == "function" and capabilities.debug_info then
        local ok, source, line, name = pcall(debug.info, value, "sln")
        if ok then
            description.Source = source and F.sanitizeString(source) or nil
            description.Line = line
            description.Name = name and F.sanitizeString(name) or nil

            table.insert(fingerprintParts, description.Source or "")
            table.insert(fingerprintParts, tostring(description.Line or ""))
            table.insert(fingerprintParts, description.Name or "")
        end
    end

    if type(value) == "function" and capabilities.isexecutorclosure then
        local ok, result = pcall(isexecutorclosure, value)
        if ok then
            description.IsExecutorClosure = result and true or false
            table.insert(
                fingerprintParts,
                "executor=" .. tostring(description.IsExecutorClosure)
            )
        end
    end

    if type(value) == "function" and capabilities.iscclosure then
        local ok, result = pcall(iscclosure, value)
        if ok then
            description.IsCClosure = result and true or false
            table.insert(
                fingerprintParts,
                "cclosure=" .. tostring(description.IsCClosure)
            )
        end
    end

    description.Fingerprint = table.concat(fingerprintParts, "|")
    return description
end

function F.getRuntimeHookSnapshot(source)
    local snapshot = {
        Time = os.clock() - runtimeStartedAt,
        Source = source
    }

    local function describeMetatable(object)
        if not object or not capabilities.getrawmetatable then
            return nil
        end

        local ok, metatableValue = pcall(getrawmetatable, object)
        if not ok or type(metatableValue) ~= "table" then
            return {
                Available = false,
                Error = not ok and F.sanitizeString(metatableValue) or "not a table"
            }
        end

        local result = {
            Available = true,
            Index = F.describeRuntimeHookValue(rawget(metatableValue, "__index")),
            Namecall = F.describeRuntimeHookValue(rawget(metatableValue, "__namecall")),
            NewIndex = F.describeRuntimeHookValue(rawget(metatableValue, "__newindex"))
        }

        if capabilities.isreadonly then
            local readonlyOk, readonlyValue = pcall(isreadonly, metatableValue)
            if readonlyOk then
                result.ReadOnly = readonlyValue and true or false
            end
        end

        return result
    end

    snapshot.Game = describeMetatable(game)

    if LocalPlayer then
        local mouseOk, mouseObject = pcall(function()
            return LocalPlayer:GetMouse()
        end)

        if mouseOk and mouseObject then
            snapshot.Mouse = describeMetatable(mouseObject)
        else
            snapshot.Mouse = {
                Available = false,
                Error = F.sanitizeString(mouseObject)
            }
        end
    end


    return snapshot
end

function F.appendRuntimeHookRecord(record)
    if not runtimeTraceActive
        or not CONFIG.RuntimeTraceHookDiagnostics
        or type(record) ~= "table"
    then
        return nil
    end

    if record.Time == nil then
        record.Time = os.clock() - runtimeStartedAt
    end

    table.insert(runtimeHookState.HookRecords, record)

    F.appendRuntimeTimeline({
        Time = record.Time,
        Kind = "HookObservation",
        HookKind = record.HookKind,
        Metamethod = record.Metamethod,
        Method = record.Method,
        CallerIsExecutor = record.CallerIsExecutor,
        CallerPath = record.Caller and record.Caller.Path or nil,

    })

    F.maybeFlushRuntimeTrace()
    return record
end

function F.checkRuntimeHookIntegrity(force, source)
    if not CONFIG.RuntimeTraceHookDiagnostics or not runtimeTraceActive then
        return
    end

    local now = os.clock()
    local interval =
        math.max(0.03, tonumber(CONFIG.RuntimeHookIntegrityInterval) or 0.20)

    if not force
        and now - (runtimeHookState.HookIntegrityLastCheckAt or 0) < interval
    then
        return
    end

    runtimeHookState.HookIntegrityLastCheckAt = now

    local current = F.getRuntimeHookSnapshot(source)
    local previous = runtimeHookState.HookIntegrityLast
    local changes = {}

    local function compareDescription(label, previousValue, currentValue)
        local previousFingerprint =
            previousValue and previousValue.Fingerprint or "<nil>"
        local currentFingerprint =
            currentValue and currentValue.Fingerprint or "<nil>"

        if previousFingerprint ~= currentFingerprint then
            table.insert(changes, {
                Field = label,
                Previous = previousValue,
                Current = currentValue
            })
        end
    end

    if previous then
        compareDescription(
            "Game.__namecall",
            previous.Game and previous.Game.Namecall or nil,
            current.Game and current.Game.Namecall or nil
        )
        compareDescription(
            "Game.__index",
            previous.Game and previous.Game.Index or nil,
            current.Game and current.Game.Index or nil
        )
        compareDescription(
            "Mouse.__namecall",
            previous.Mouse and previous.Mouse.Namecall or nil,
            current.Mouse and current.Mouse.Namecall or nil
        )
        compareDescription(
            "Mouse.__index",
            previous.Mouse and previous.Mouse.Index or nil,
            current.Mouse and current.Mouse.Index or nil
        )

    end

    local shouldRecord = previous == nil or #changes > 0 or force
    if shouldRecord then
        local record = {
            Time = current.Time,
            Source = source,
            Event = previous == nil
                and "Baseline"
                or (#changes > 0 and "Changed" or "Snapshot"),
            Changes = #changes > 0 and changes or nil,
            Snapshot = current
        }

        table.insert(runtimeHookState.HookIntegrityRecords, record)

        local fields = {}
        for _, change in ipairs(changes) do
            table.insert(fields, change.Field)
        end

        F.appendRuntimeTimeline({
            Time = current.Time,
            Kind = "HookIntegrity",
            Source = source,
            Event = record.Event,
            ChangedFields = #fields > 0 and fields or nil
        })

        F.maybeFlushRuntimeTrace()
    end

    if runtimeHookState.HookIntegrityBaseline == nil then
        runtimeHookState.HookIntegrityBaseline = current
    end

    runtimeHookState.HookIntegrityLast = current
end

function F.recordRemoteUsage(record)
    local key = tostring(record.RemoteId or "") .. "|" .. record.ClassName .. "|" .. record.Path
    local summary = remoteUsageByKey[key]
    if not summary then
        if #remoteUsageRecords >= REMOTE_USAGE_LIMIT then
            remoteUsageOverflow = remoteUsageOverflow + 1
            return
        end
        summary = {
            RemoteId = record.RemoteId,
            Name = record.Name,
            ClassName = record.ClassName,
            Path = record.Path,
            Category = record.Category,
            FirstSeenSeconds = record.Time,
            LastSeenSeconds = record.Time,
            TotalCalls = 0,
            ByDirection = {},
            ByMethod = {},
            CallerCounts = {},
            ArgumentShapeCounts = {},
            NormalizedPath = F.normalizeComparisonPath(record.Path),
            Samples = {}
        }
        remoteUsageByKey[key] = summary
        remoteUsageRecords[#remoteUsageRecords + 1] = summary
    end
    summary.TotalCalls = summary.TotalCalls + 1
    summary.LastSeenSeconds = record.Time
    local dir = record.Direction or "Unknown"
    local method = record.Method or "Unknown"
    summary.ByDirection[dir] = (summary.ByDirection[dir] or 0) + 1
    summary.ByMethod[method] = (summary.ByMethod[method] or 0) + 1
    local shape = record.ArgumentShape or "<unknown>"
    if summary.ArgumentShapeCounts[shape] then
        summary.ArgumentShapeCounts[shape] = summary.ArgumentShapeCounts[shape] + 1
    else
        local distinct = 0
        for _ in pairs(summary.ArgumentShapeCounts) do distinct = distinct + 1 end
        if distinct < 24 then summary.ArgumentShapeCounts[shape] = 1 end
    end
    local caller = record.Caller and record.Caller.Path
    if caller and (summary.CallerCounts[caller] or 0) > 0 then
        summary.CallerCounts[caller] = summary.CallerCounts[caller] + 1
    elseif caller then
        local count = 0
        for _ in pairs(summary.CallerCounts) do count = count + 1 end
        if count < 12 then summary.CallerCounts[caller] = 1 end
    end
    local sample = {
        Time = record.Time, Direction = dir, Method = method,
        ArgumentCount = record.ArgumentCount, Arguments = record.Arguments,
        ArgumentShape = record.ArgumentShape,
        ReturnCount = record.ReturnCount, Returns = record.Returns,
        CallerPath = caller
    }
    if #summary.Samples < REMOTE_USAGE_SAMPLE_LIMIT then
        summary.Samples[#summary.Samples + 1] = sample
    else
        -- The final slot is a rolling latest sample; other slots preserve the first calls.
        summary.Samples[REMOTE_USAGE_SAMPLE_LIMIT] = sample
    end
end

function F.appendRuntimeRemoteRecord(remote, direction, method, packedArguments, extra)
    if not runtimeTraceActive then
        return nil
    end

    extra = extra or {}
    local className = F.safeClassName(remote)
    local path = F.safeFullName(remote)
    local category = extra.Category or F.classifyRuntimeRemote(remote, path)
    local callerInfo = extra.Caller

    local argumentTypes = {}
    for index = 1, packedArguments.n do
        argumentTypes[index] = typeof(packedArguments[index])
    end
    local record = {
        Time = os.clock() - runtimeStartedAt,
        Direction = direction,
        Method = method,
        Category = category,
        Phase = extra.Phase,
        RemoteId = instanceIds[remote],
        Name = F.safeName(remote),
        ClassName = className,
        Path = path,
        NormalizedPath = F.normalizeComparisonPath(path),
        SnapshotPath = extra.SnapshotPath,
        ArgumentCount = packedArguments.n,
        ArgumentShape = packedArguments.n == 0 and "(empty)" or table.concat(argumentTypes, ","),
        Arguments = F.serializePackedRuntimeValues(packedArguments),
        NestedArgumentShapes = F.V38.inferPacked(packedArguments),
        Caller = callerInfo,
        CallerIsExecutor = direction == "ClientToServer" and extra.CallerIsExecutor or nil,
        CallerStack = extra.CallerStack,
        ObservedByExecutor = extra.ObservedByExecutor,
        Observer = extra.Observer,
        DurationSeconds = extra.DurationSeconds
    }

    if extra.Returns then
        record.ReturnCount = extra.Returns.n
        record.Returns = F.serializePackedRuntimeValues(extra.Returns)
    end

    table.insert(runtimeEventRecords, record)

    local categoryRecords = runtimeEventCategoryRecords[category]
    if not categoryRecords then
        category = "Other"
        record.Category = category
        categoryRecords = runtimeEventCategoryRecords.Other
    end

    table.insert(categoryRecords, record)
    F.recordRemoteUsage(record)
    F.V38.onRemoteRecord(record)
    if journalRecord then journalRecord("Runtime", { Kind = "Remote", Data = record }) end

    F.appendRuntimeTimeline({
        Time = record.Time,
        Kind = "Remote",
        Category = category,
        Direction = direction,
        Method = method,
        Name = record.Name,
        Path = record.Path,
        ArgumentCount = record.ArgumentCount,
        CallerIsExecutor = record.CallerIsExecutor,
        CallerPath = callerInfo and callerInfo.Path or nil
    })

    F.maybeFlushRuntimeTrace()
    return record
end

function F.claimRuntimeObserver(kind, object, limit, warningStage)
    limit = tonumber(limit)
    if not limit or limit <= 0 then
        return true
    end

    local count = runtimeObserverCounts[kind] or 0
    if count >= limit then
        if not runtimeObserverCapWarned[kind] then
            runtimeObserverCapWarned[kind] = true
            F.recordWarning(
                warningStage,
                object,
                string.format(
                    "Runtime %s observer cap reached (%d); static dump continues, extra runtime observers are skipped",
                    string.lower(kind),
                    limit
                )
            )
        end
        return false
    end

    runtimeObserverCounts[kind] = count + 1
    return true
end

local function researchToolDetails(tool)
    local details = { Attributes = F.optionalMap(F.getAttributes(tool)), Children = {} }
    local ok, descendants = pcall(function() return tool:GetDescendants() end)
    if not ok then
        details.Error = F.sanitizeString(descendants)
        return details
    end
    for _, child in ipairs(descendants) do
        local className = F.safeClassName(child)
        local isValue = F.safeIsA(child, "ValueBase")
        if isValue or SCRIPT_BUCKETS[className] or REMOTE_BUCKETS[className]
            or className == "Animation" or className == "Sound"
            or className == "ParticleEmitter" or className == "Beam"
            or className == "Trail" or className == "ProximityPrompt"
            or className == "ClickDetector" or className == "Attachment"
            or className == "Motor6D" or className == "WeldConstraint"
        then
            local entry = { Name = F.safeName(child), ClassName = className,
                Path = F.safeFullName(child) }
            if isValue then
                local value, readable = F.safeGet(child, "Value")
                if readable then entry.Value = F.serializeRuntimeValue(value) end
            end
            local attributes = F.getAttributes(child)
            if next(attributes) ~= nil then entry.Attributes = attributes end
            details.Children[#details.Children + 1] = entry
            if #details.Children >= CONFIG.InteractionMaxToolDescendants then
                details.Truncated = true
                break
            end
        end
    end
    return details
end

-- Optional research-only closure inspection. Nothing is hooked, called, or mutated.
-- Connections are inspected without invoking or replacing game callbacks.
function F.captureResearchConnections(object, signalName, phase)
    if not SELECTION.InteractionResearch or not SELECTION.ClosureResearch then return end
    if #interactionConnectionRecords >= CONFIG.InteractionMaxConnectionRecords then
        interactionConnectionDropped = interactionConnectionDropped + 1
        return
    end
    local record = {
        Time = os.clock() - runtimeStartedAt,
        ObjectPath = F.safeFullName(object), ClassName = F.safeClassName(object),
        Signal = signalName, Phase = phase,
        Available = capabilities.getconnections,
        Connections = {}, RemoteReferences = {},
        VisitedNodes = 0
    }
    if not capabilities.getconnections then
        record.Status = "getconnections unavailable"
        interactionConnectionRecords[#interactionConnectionRecords + 1] = record
        return
    end
    local okConnections, connections = pcall(function()
        return getconnections(object[signalName])
    end)
    if not okConnections or type(connections) ~= "table" then
        record.Status = "getconnections failed: " .. F.sanitizeString(connections)
        interactionConnectionRecords[#interactionConnectionRecords + 1] = record
        return
    end
    record.Status = "Inspected"
    record.TotalConnections = #connections
    local seen = {}
    local function inspect(value, route, depth)
        if depth > 5 or record.VisitedNodes >= CONFIG.InteractionMaxUpvalueNodes then return end
        record.VisitedNodes = record.VisitedNodes + 1
        local kind = typeof(value)
        if kind == "Instance" then
            local className = F.safeClassName(value)
            if REMOTE_BUCKETS[className] then
                if #record.RemoteReferences < 100 then
                    record.RemoteReferences[#record.RemoteReferences + 1] = {
                        Path = F.safeFullName(value), ClassName = className,
                        Via = route,
                        NormalizedPath = F.normalizeComparisonPath(F.safeFullName(value))
                    }
                end
            end
        elseif kind == "table" then
            if seen[value] then return end
            seen[value] = true
            local count = 0
            for key, item in pairs(value) do
                if count >= 100 then break end
                count = count + 1
                inspect(item, route .. "." .. F.sanitizeString(tostring(key)):sub(1, 70), depth + 1)
                if record.VisitedNodes >= CONFIG.InteractionMaxUpvalueNodes then break end
            end
        elseif kind == "function" then
            if seen[value] then return end
            seen[value] = true
            if capabilities.getupvalues then
                local ok, upvalues = pcall(debug.getupvalues, value)
                if ok and type(upvalues) == "table" then
                    local n = 0
                    for key, item in pairs(upvalues) do
                        if n >= 40 then break end
                        n = n + 1
                        inspect(item, route .. ".upvalue[" .. tostring(key) .. "]", depth + 1)
                        if record.VisitedNodes >= CONFIG.InteractionMaxUpvalueNodes then break end
                    end
                end
            elseif capabilities.getupvalue then
                for index = 1, 30 do
                    local ok, a, b = pcall(debug.getupvalue, value, index)
                    if not ok then break end
                    local resolved = b ~= nil and b or a
                    if resolved ~= nil then
                        inspect(resolved, route .. ".upvalue[" .. tostring(index) .. "]", depth + 1)
                    end
                    if record.VisitedNodes >= CONFIG.InteractionMaxUpvalueNodes then break end
                end
            end
        end
    end
    for index, connection in ipairs(connections) do
        if index > CONFIG.InteractionMaxClosuresPerSignal then break end
        local info = { Index = index }
        local ok, callback = pcall(function() return connection.Function end)
        if ok and type(callback) == "function" then
            info.HasCallback = true
            if capabilities.debug_info then
                local debugOk, source, line, name = pcall(debug.info, callback, "sln")
                if debugOk then
                    info.Source = source and F.sanitizeString(source) or nil
                    info.Line = line
                    info.Name = name and F.sanitizeString(name) or nil
                end
            end
            inspect(callback, "connection[" .. index .. "]", 0)
        else
            info.HasCallback = false
        end
        local statusOk, enabled = pcall(function() return connection.Enabled end)
        if statusOk and type(enabled) == "boolean" then info.Enabled = enabled end
        record.Connections[#record.Connections + 1] = info
    end
    record.Truncated = #connections > CONFIG.InteractionMaxClosuresPerSignal
        or record.VisitedNodes >= CONFIG.InteractionMaxUpvalueNodes
    interactionConnectionRecords[#interactionConnectionRecords + 1] = record
end

function F.watchResearchTool(tool)
    if not SELECTION.InteractionResearch or not runtimeTraceActive
        or not F.safeIsA(tool, "Tool") or interactionObservedTools[tool] then return end
    if interactionToolCounts.Tools >= CONFIG.InteractionMaxObservedTools then return end
    interactionObservedTools[tool] = true
    interactionToolCounts.Tools = interactionToolCounts.Tools + 1
    F.researchEvent("ToolObserved", tool, researchToolDetails(tool))
    F.captureResearchConnections(tool, "Activated", "Observed")
    local function listen(signalName, callback)
        local connected, connection = pcall(function()
            return tool[signalName]:Connect(callback)
        end)
        if connected and connection then
            runtimeConnections[#runtimeConnections + 1] = connection
        end
    end
    listen("Equipped", function()
        if not runtimeTraceActive then return end
        interactionToolCounts.Equips = interactionToolCounts.Equips + 1
        F.researchEvent("ToolEquipped", tool, researchToolDetails(tool))
        if SELECTION.ClosureResearch then
            task.defer(function()
                if runtimeTraceActive and tool.Parent then
                    F.captureResearchConnections(tool, "Activated", "Equipped")
                end
            end)
        end
    end)
    listen("Unequipped", function()
        if runtimeTraceActive then F.researchEvent("ToolUnequipped", tool) end
    end)
    listen("Activated", function()
        if not runtimeTraceActive then return end
        interactionToolCounts.Activations = interactionToolCounts.Activations + 1
        F.researchEvent("ToolActivated", tool, {
            Enabled = select(1, F.safeGet(tool, "Enabled")),
            Attributes = F.optionalMap(F.getAttributes(tool))
        })
    end)
    listen("Deactivated", function()
        if runtimeTraceActive then F.researchEvent("ToolDeactivated", tool) end
    end)
end

local RESEARCH_INTERACTION_SIGNALS = {
    ProximityPrompt = { "Triggered", "TriggerEnded", "PromptButtonHoldBegan", "PromptButtonHoldEnded" },
    ClickDetector = { "MouseClick", "RightMouseClick", "MouseHoverEnter", "MouseHoverLeave" },
    DragDetector = { "DragStart", "DragEnd", "DragContinue" },
    TextButton = { "Activated" }, ImageButton = { "Activated" }
}
local researchObservedInteractions = setmetatable({}, { __mode = "k" })
local researchInteractionCount = 0
local researchGuiButtonCount = 0

function F.watchResearchInteraction(object, className)
    if not SELECTION.InteractionResearch or not runtimeTraceActive
        or researchObservedInteractions[object] then return end
    className = className or F.safeClassName(object)
    local signals = RESEARCH_INTERACTION_SIGNALS[className]
    if not signals or researchInteractionCount >= CONFIG.InteractionMaxObservedInteractions then return end
    local isGuiButton = className == "TextButton" or className == "ImageButton"
    if isGuiButton and researchGuiButtonCount >= CONFIG.InteractionMaxGuiButtonObservers then return end
    researchObservedInteractions[object] = true
    researchInteractionCount = researchInteractionCount + 1
    if isGuiButton then researchGuiButtonCount = researchGuiButtonCount + 1 end
    F.researchEvent("InteractionObserved", object, { Signals = signals })
    for _, signalName in ipairs(signals) do
        local okSignal, signal = pcall(function() return object[signalName] end)
        if okSignal and signal then
            if SELECTION.ClosureResearch then
                F.captureResearchConnections(object, signalName, "Observed")
            end
            local okConnect, connection = pcall(function()
                return signal:Connect(function(...)
                    if not runtimeTraceActive then return end
                    local packed = table.pack(...)
                    F.researchEvent("InteractionSignal", object, {
                        Signal = signalName, ArgumentCount = packed.n,
                        Arguments = F.serializePackedRuntimeValues(packed)
                    })
                end)
            end)
            if okConnect and connection then
                runtimeConnections[#runtimeConnections + 1] = connection
            end
        end
    end
end

function F.watchResearchRemote(remote)
    if not SELECTION.InteractionResearch or not runtimeTraceActive
        or interactionObservedRemotes[remote] then return end
    local className = F.safeClassName(remote)
    if not REMOTE_BUCKETS[className] then return end
    if interactionObservedRemoteCount >= CONFIG.InteractionMaxRemoteCandidates then return end
    interactionObservedRemotes[remote] = true
    interactionObservedRemoteCount = interactionObservedRemoteCount + 1
    local lastName = F.safeName(remote)
    local lastParent = remote.Parent
    interactionRemoteLifecycleCounts.Added = interactionRemoteLifecycleCounts.Added + 1
    F.researchEvent("RemoteObserved", remote, {
        Attributes = F.optionalMap(F.getAttributes(remote)),
        Tags = F.getTags(remote),
        ParentPath = lastParent and F.safeFullName(lastParent) or nil
    })
    local okName, nameConnection = pcall(function()
        return remote:GetPropertyChangedSignal("Name"):Connect(function()
            if not runtimeTraceActive then return end
            local newName = F.safeName(remote)
            if newName == lastName then return end
            interactionRemoteLifecycleCounts.Renamed = interactionRemoteLifecycleCounts.Renamed + 1
            F.researchEvent("RemoteRenamed", remote, { From = lastName, To = newName })
            lastName = newName
        end)
    end)
    if okName and nameConnection then runtimeConnections[#runtimeConnections + 1] = nameConnection end
    local okAncestry, ancestryConnection = pcall(function()
        return remote.AncestryChanged:Connect(function(_, newParent)
            if not runtimeTraceActive then return end
            if newParent == lastParent then return end
            if newParent == nil then
                interactionRemoteLifecycleCounts.Removed = interactionRemoteLifecycleCounts.Removed + 1
                F.researchEvent("RemoteRemoved", remote, {
                    PreviousParentPath = lastParent and F.safeFullName(lastParent) or nil
                })
            else
                interactionRemoteLifecycleCounts.Reparented = interactionRemoteLifecycleCounts.Reparented + 1
                F.researchEvent("RemoteReparented", remote, {
                    PreviousParentPath = lastParent and F.safeFullName(lastParent) or nil,
                    NewParentPath = F.safeFullName(newParent)
                })
            end
            lastParent = newParent
        end)
    end)
    if okAncestry and ancestryConnection then runtimeConnections[#runtimeConnections + 1] = ancestryConnection end
end

function F.watchRuntimeRemote(object, id, name, className, path)
    F.watchResearchRemote(object)
    if not CONFIG.RuntimeTrace or not runtimeTraceActive or not CONFIG.RuntimeTraceIncomingRemotes then
        return
    end

    if className ~= "RemoteEvent" and className ~= "UnreliableRemoteEvent" then
        return
    end

    if runtimeObservedRemotes[object] then
        return
    end

    if not F.claimRuntimeObserver(
        "Remotes",
        object,
        CONFIG.RuntimeMaxObservedRemotes,
        "RuntimeRemoteObserverCap"
    ) then
        return
    end

    runtimeObservedRemotes[object] = true

    local ok, signal = pcall(function()
        return object.OnClientEvent
    end)

    if not ok or not signal then
        return
    end

    local connectionOk, connection = pcall(function()
        return signal:Connect(function(...)
            if not runtimeTraceActive then
                return
            end

            F.appendRuntimeRemoteRecord(
                object,
                "ServerToClient",
                "OnClientEvent",
                table.pack(...),
                {
                    SnapshotPath = path,
                    ObservedByExecutor = true,
                    Observer = "DumperOnClientEventConnection"
                }
            )
        end)
    end)

    if connectionOk and connection then
        table.insert(runtimeConnections, connection)
    else
        F.recordWarning("RuntimeRemoteTrace", object, connection)
    end
end

function F.installOutgoingRemoteHook()
    if not CONFIG.RuntimeTrace or not CONFIG.RuntimeTraceOutgoingRemotes then
        return false
    end

    if runtimeOutgoingHookInstalled then
        runtimeHookState.Active = true
        return true
    end

    if not capabilities.hookmetamethod or not capabilities.getnamecallmethod then
        F.recordWarning(
            "RuntimeOutgoingRemoteTrace",
            nil,
            "hookmetamethod/getnamecallmethod unavailable; outgoing FireServer/InvokeServer calls cannot be observed"
        )
        return false
    end

    local oldNamecall

    local function handler(self, ...)
        local methodOk, method = pcall(getnamecallmethod)
        if not methodOk then
            return oldNamecall(self, ...)
        end

        local traceActive = runtimeHookState.Active
        local observeRemote = traceActive
            and (method == "FireServer" or method == "InvokeServer")

        if not observeRemote then
            return oldNamecall(self, ...)
        end

        local className = typeof(self) == "Instance" and F.safeClassName(self) or nil
        local isFireServer = method == "FireServer"
            and (className == "RemoteEvent" or className == "UnreliableRemoteEvent")
        local isInvokeServer = method == "InvokeServer" and className == "RemoteFunction"
        if not isFireServer and not isInvokeServer then
            return oldNamecall(self, ...)
        end

        local packedArguments = table.pack(...)
        local callStarted = os.clock()
        local returns = table.pack(oldNamecall(self, ...))
        local duration = os.clock() - callStarted

        if observeRemote then
            if isFireServer or isInvokeServer then
                local callerInfo, _, callerIsExecutor, callerStack = F.getRuntimeCallerInfo()
                local snapshotPath = F.safeFullName(self)
                local record = F.appendRuntimeRemoteRecord(
                    self,
                    "ClientToServer",
                    isInvokeServer and "InvokeServer" or "FireServer",
                    packedArguments,
                    {
                        SnapshotPath = snapshotPath,
                        Caller = callerInfo,
                        CallerIsExecutor = callerIsExecutor,
                        CallerStack = callerStack,
                        Phase = "PostCall",
                        DurationSeconds = duration,
                        Returns = isInvokeServer
                            and CONFIG.RuntimeCaptureInvokeReturns
                            and returns
                            or nil
                    }
                )

                if isInvokeServer and record then
                    F.appendRuntimeTimeline({
                        Time = os.clock() - runtimeStartedAt,
                        Kind = "RemoteReturn",
                        Category = record.Category,
                        Direction = "ServerToClient",
                        Method = "InvokeServerReturn",
                        Name = record.Name,
                        Path = record.Path,
                        ReturnCount = returns.n,
                        DurationSeconds = duration
                    })
                    F.maybeFlushRuntimeTrace()
                end
            end
        end

        return table.unpack(returns, 1, returns.n)
    end

    local wrappedHandler = capabilities.newcclosure and newcclosure(handler) or handler
    local hookOk, hookResult = pcall(function()
        oldNamecall = hookmetamethod(game, "__namecall", wrappedHandler)
    end)

    if not hookOk or type(oldNamecall) ~= "function" then
        F.recordWarning("RuntimeOutgoingRemoteTrace", nil, hookResult or "failed to install __namecall hook")
        return false
    end

    runtimeOutgoingHookInstalled = true
    runtimeHookState.Active = true
    return true
end

function F.shouldWatchRuntimeAttributes(object, name, path, attributes)
    if not runtimeTraceActive then return false end
    if CONFIG.RuntimeTraceToolAttributes and F.safeIsA(object, "Tool") then
        return true
    end
    if not CONFIG.RuntimeTraceAllAttributes then return false end
    if next(attributes or {}) ~= nil then return true end
    return F.safeIsA(object, "Player") or F.safeIsA(object, "Humanoid")
end

function F.watchRuntimeAttributes(object, id, name, className, path, attributes)
    if not CONFIG.RuntimeTrace or not runtimeTraceActive then
        return
    end

    if runtimeObservedAttributes[object] then
        return
    end

    if not F.shouldWatchRuntimeAttributes(object, name, path, attributes) then
        return
    end

    if not F.claimRuntimeObserver(
        "Attributes",
        object,
        CONFIG.RuntimeMaxObservedAttributes,
        "RuntimeAttributeObserverCap"
    ) then
        return
    end

    runtimeObservedAttributes[object] = true
    local initialValues = {}
    local initialOk, initialAttributes = pcall(function()
        return object:GetAttributes()
    end)

    if initialOk and type(initialAttributes) == "table" then
        for attributeName, value in pairs(initialAttributes) do
            initialValues[attributeName] = value
        end
    end

    runtimeAttributeLastValues[object] = initialValues

    local signalOk, signal = pcall(function()
        return object.AttributeChanged
    end)
    if not signalOk or not signal then
        return
    end

    local connectionOk, connection = pcall(function()
        return signal:Connect(function(attributeName)
            if not runtimeTraceActive then
                return
            end

            local oldValue = runtimeAttributeLastValues[object]
                and runtimeAttributeLastValues[object][attributeName]
                or nil

            local newOk, newValue = pcall(function()
                return object:GetAttribute(attributeName)
            end)

            if not newOk then
                newValue = nil
            end

            if runtimeAttributeLastValues[object] then
                runtimeAttributeLastValues[object][attributeName] = newValue
            end

            local previousSerialized = nil
            if oldValue ~= nil then
                previousSerialized = F.serializeRuntimeValue(oldValue)
            end

            local newSerialized = nil
            if newValue ~= nil then
                newSerialized = F.serializeRuntimeValue(newValue)
            end

            local record = {
                Time = os.clock() - runtimeStartedAt,
                Id = instanceIds[object] or id,
                Name = F.safeName(object),
                ClassName = F.safeClassName(object),
                Path = F.safeFullName(object),
                SnapshotPath = path,
                Attribute = F.sanitizeString(attributeName),
                PreviousIsNil = oldValue == nil,
                PreviousValue = previousSerialized,
                ValueIsNil = newValue == nil,
                Value = newSerialized
            }

            table.insert(runtimeAttributeRecords, record)
            if journalRecord then journalRecord("Runtime", { Kind = "Attribute", Data = record }) end

            F.appendRuntimeTimeline({
                Time = record.Time,
                Kind = "Attribute",
                Name = record.Name,
                Path = record.Path,
                Field = record.Attribute
            })

            F.maybeFlushRuntimeTrace()
        end)
    end)

    if connectionOk and connection then
        table.insert(runtimeConnections, connection)
    else
        F.recordWarning("RuntimeAttributeTrace", object, connection)
    end
end

function F.watchRuntimeValue(object, id, name, className, path)
    if not CONFIG.RuntimeTrace or not runtimeTraceActive or not F.safeIsA(object, "ValueBase") then
        return
    end

    if not CONFIG.RuntimeTraceAllValues then
        return
    end

    if runtimeObservedValues[object] then
        return
    end

    if not F.claimRuntimeObserver(
        "Values",
        object,
        CONFIG.RuntimeMaxObservedValues,
        "RuntimeValueObserverCap"
    ) then
        return
    end

    runtimeObservedValues[object] = true

    if runtimeValueLastValues[object] == nil then
        local initialValue, initialReadable = F.safeGet(object, "Value")
        if initialReadable then
            runtimeValueLastValues[object] = {
                HasValue = initialValue ~= nil,
                Value = initialValue
            }
        else
            runtimeValueLastValues[object] = {
                HasValue = false,
                Value = nil
            }
        end
    end

    local signalOk, signal = pcall(function()
        return object:GetPropertyChangedSignal("Value")
    end)

    if not signalOk or not signal then
        return
    end

    local connectionOk, connection = pcall(function()
        return signal:Connect(function()
            if not runtimeTraceActive then
                return
            end

            local previousState = runtimeValueLastValues[object]
                or { HasValue = false, Value = nil }
            local value, readable, readError = F.safeGet(object, "Value")
            local serialized
            local previousSerialized = previousState.HasValue
                and F.serializeRuntimeValue(previousState.Value)
                or nil

            if readable then
                serialized = value == nil
                    and { __type = "Nil" }
                    or F.serializeRuntimeValue(value)

                runtimeValueLastValues[object] = {
                    HasValue = value ~= nil,
                    Value = value
                }
            else
                serialized = {
                    __type = "ReadError",
                    value = F.sanitizeString(readError)
                }
            end

            local record = {
                Time = os.clock() - runtimeStartedAt,
                Id = instanceIds[object] or id,
                Name = name,
                ClassName = className,
                Path = F.safeFullName(object),
                SnapshotPath = path,
                PreviousIsNil = not previousState.HasValue,
                PreviousValue = previousSerialized,
                ValueIsNil = readable and value == nil or nil,
                Value = serialized
            }

            table.insert(runtimeValueRecords, record)
            if journalRecord then journalRecord("Runtime", { Kind = "Value", Data = record }) end

            F.appendRuntimeTimeline({
                Time = record.Time,
                Kind = "Value",
                Name = record.Name,
                Path = record.Path
            })

            F.maybeFlushRuntimeTrace()
        end)
    end)

    if connectionOk and connection then
        table.insert(runtimeConnections, connection)
    else
        F.recordWarning("RuntimeValueTrace", object, connection)
    end
end

function F.disconnectConnections(connections)
    for _, connection in ipairs(connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end

    table.clear(connections)
end

function F.appendRuntimeCharacterRecord(eventName, object, details)
    if not runtimeTraceActive then
        return nil
    end

    local record = {
        Time = os.clock() - runtimeStartedAt,
        Event = eventName,
        Object = object and F.makeInstanceReference(object, false) or nil,
        Details = details
    }

    table.insert(runtimeCharacterRecords, record)
    if journalRecord then journalRecord("Runtime", { Kind = "Character", Data = record }) end

    F.appendRuntimeTimeline({
        Time = record.Time,
        Kind = "Character",
        Event = eventName,
        Name = record.Object and record.Object.Name or nil,
        Path = record.Object and record.Object.Path or nil
    })

    F.maybeFlushRuntimeTrace()
    return record
end

function F.readRuntimeProperty(object, property)
    local value, readable, readError = F.safeGet(object, property)

    if not readable then
        return {
            __type = "ReadError",
            value = F.sanitizeString(readError)
        }
    end

    if value == nil then
        return {
            __type = "Nil"
        }
    end

    return F.serializeRuntimeValue(value)
end

function F.watchCharacterObject(object)
    if not object or not runtimeTraceActive then
        return
    end

    if F.safeIsA(object, "Humanoid") then
        local humanoidProperties = {
            "Health",
            "MaxHealth",
            "WalkSpeed",
            "JumpPower",
            "JumpHeight",
            "HipHeight",
            "UseJumpPower",
            "AutoRotate",
            "PlatformStand",
            "Sit"
        }

        for _, property in ipairs(humanoidProperties) do
            local ok, signal = pcall(function()
                return object:GetPropertyChangedSignal(property)
            end)

            if ok and signal then
                local connected, connection = pcall(function()
                    return signal:Connect(function()
                        if not runtimeTraceActive then
                            return
                        end

                        F.appendRuntimeCharacterRecord(
                            "HumanoidPropertyChanged",
                            object,
                            {
                                Property = property,
                                Value = F.readRuntimeProperty(object, property)
                            }
                        )
                    end)
                end)

                if connected and connection then
                    table.insert(runtimeCharacterConnections, connection)
                end
            end
        end

        local stateOk, stateConnection = pcall(function()
            return object.StateChanged:Connect(function(oldState, newState)
                if not runtimeTraceActive then
                    return
                end

                F.appendRuntimeCharacterRecord(
                    "HumanoidStateChanged",
                    object,
                    {
                        OldState = F.serializeRuntimeValue(oldState),
                        NewState = F.serializeRuntimeValue(newState)
                    }
                )
            end)
        end)

        if stateOk and stateConnection then
            table.insert(runtimeCharacterConnections, stateConnection)
        end
    elseif F.safeIsA(object, "BasePart") and F.safeName(object) == "HumanoidRootPart" then
        for _, property in ipairs({ "Anchored", "CanCollide", "Massless" }) do
            local ok, signal = pcall(function()
                return object:GetPropertyChangedSignal(property)
            end)

            if ok and signal then
                local connected, connection = pcall(function()
                    return signal:Connect(function()
                        if not runtimeTraceActive then
                            return
                        end

                        F.appendRuntimeCharacterRecord(
                            "RootPropertyChanged",
                            object,
                            {
                                Property = property,
                                Value = F.readRuntimeProperty(object, property)
                            }
                        )
                    end)
                end)

                if connected and connection then
                    table.insert(runtimeCharacterConnections, connection)
                end
            end
        end
    end
end

function F.watchLocalCharacter(character)
    if not CONFIG.RuntimeTraceCharacter then
        return
    end

    F.disconnectConnections(runtimeCharacterConnections)

    if not character then
        F.appendRuntimeCharacterRecord("CharacterMissing", nil, nil)
        return
    end

    F.appendRuntimeCharacterRecord(
        "CharacterAttached",
        character,
        {
            CharacterId = instanceIds[character]
        }
    )

    for _, descendant in ipairs(character:GetDescendants()) do
        if F.safeIsA(descendant, "Humanoid")
            or (F.safeIsA(descendant, "BasePart") and F.safeName(descendant) == "HumanoidRootPart")
        then
            F.watchCharacterObject(descendant)
        end
    end

    local addedOk, addedConnection = pcall(function()
        return character.DescendantAdded:Connect(function(object)
            if not runtimeTraceActive then
                return
            end

            F.appendRuntimeCharacterRecord(
                "DescendantAdded",
                object,
                {
                    Parent = F.makeInstanceReference(object.Parent, false)
                }
            )

            if F.safeIsA(object, "Humanoid")
                or (F.safeIsA(object, "BasePart") and F.safeName(object) == "HumanoidRootPart")
            then
                F.watchCharacterObject(object)
            end
        end)
    end)

    if addedOk and addedConnection then
        table.insert(runtimeCharacterConnections, addedConnection)
    end

    local removingOk, removingConnection = pcall(function()
        return character.DescendantRemoving:Connect(function(object)
            if not runtimeTraceActive then
                return
            end

            F.appendRuntimeCharacterRecord(
                "DescendantRemoving",
                object,
                {
                    Parent = F.makeInstanceReference(object.Parent, false)
                }
            )
        end)
    end)

    if removingOk and removingConnection then
        table.insert(runtimeCharacterConnections, removingConnection)
    end
end

function F.sampleLocalCharacter()
    if not CONFIG.RuntimeTraceCharacter or not runtimeTraceActive or not LocalPlayer then
        return
    end

    local character = LocalPlayer.Character
    if not character then
        return
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")

    local record = {
        Time = os.clock() - runtimeStartedAt,
        Event = "Sample",
        Character = F.makeInstanceReference(character, false)
    }

    if humanoid then
        local stateOk, humanoidState = pcall(function()
            return humanoid:GetState()
        end)

        record.Humanoid = {
            Id = instanceIds[humanoid],
            Path = F.safeFullName(humanoid),
            Health = F.readRuntimeProperty(humanoid, "Health"),
            MaxHealth = F.readRuntimeProperty(humanoid, "MaxHealth"),
            WalkSpeed = F.readRuntimeProperty(humanoid, "WalkSpeed"),
            JumpPower = F.readRuntimeProperty(humanoid, "JumpPower"),
            JumpHeight = F.readRuntimeProperty(humanoid, "JumpHeight"),
            HipHeight = F.readRuntimeProperty(humanoid, "HipHeight"),
            MoveDirection = F.readRuntimeProperty(humanoid, "MoveDirection"),
            FloorMaterial = F.readRuntimeProperty(humanoid, "FloorMaterial"),
            State = stateOk and F.serializeRuntimeValue(humanoidState) or nil
        }
    end

    if root and F.safeIsA(root, "BasePart") then
        record.Root = {
            Id = instanceIds[root],
            Path = F.safeFullName(root),
            CFrame = F.readRuntimeProperty(root, "CFrame"),
            Position = F.readRuntimeProperty(root, "Position"),
            AssemblyLinearVelocity = F.readRuntimeProperty(root, "AssemblyLinearVelocity"),
            AssemblyAngularVelocity = F.readRuntimeProperty(root, "AssemblyAngularVelocity"),
            Anchored = F.readRuntimeProperty(root, "Anchored"),
            CanCollide = F.readRuntimeProperty(root, "CanCollide")
        }
    end

    table.insert(runtimeCharacterRecords, record)
    if journalRecord then journalRecord("Runtime", { Kind = "Character", Data = record }) end

    F.appendRuntimeTimeline({
        Time = record.Time,
        Kind = "CharacterSample",
        Path = record.Character and record.Character.Path or nil
    })

    F.maybeFlushRuntimeTrace()
end

function F.appendRuntimeLog(message, messageType)
    if not runtimeTraceActive or not CONFIG.RuntimeCaptureLogs then
        return
    end

    local record = {
        Time = os.clock() - runtimeStartedAt,
        Message = F.sanitizeString(message),
        MessageType = F.serializeRuntimeValue(messageType)
    }

    table.insert(runtimeLogRecords, record)
    if journalRecord then journalRecord("Runtime", { Kind = "Log", Data = record }) end

    local severity = tostring(messageType)
    if severity == "Enum.MessageType.MessageError"
        or severity == "Enum.MessageType.MessageWarning" then
        F.appendRuntimeTimeline({
            Time = record.Time,
            Kind = "Log",
            Message = record.Message,
            MessageType = record.MessageType
        })
    end

    F.maybeFlushRuntimeTrace()
end

function F.getCurrentGuiErrorMessage()
    local ok, message = pcall(function()
        return game:GetService("GuiService"):GetErrorMessage()
    end)

    if ok and type(message) == "string" then
        return F.sanitizeString(message)
    end

    return nil
end

function F.shouldFreezeForErrorMessage(message)
    if not CONFIG.RuntimeFreezeOnDisconnectError or type(message) ~= "string" then
        return false
    end

    local lowered = string.lower(message)

    for _, keyword in ipairs(CONFIG.RuntimeFreezeErrorKeywords or {}) do
        if string.find(lowered, string.lower(keyword), 1, true) then
            return true
        end
    end

    return false
end

function F.handleGuiErrorMessage(message, source)
    if type(message) ~= "string" or message == "" then
        return
    end

    message = F.sanitizeString(message)

    if message == runtimeHookState.LastGuiErrorMessage then
        return
    end

    runtimeHookState.LastGuiErrorMessage = message

    local code = string.match(message, "[Ee]rror%s*[Cc]ode[^%d]*(%d+)")
        or string.match(message, "Código%s+de%s+error[^%d]*(%d+)")
        or string.match(message, "codigo%s+de%s+error[^%d]*(%d+)")
        or string.match(message, "%f[%d]267%f[%D]")

    local record = {
        Time = os.clock() - runtimeStartedAt,
        Source = source,
        Message = message,
        ErrorCode = code
    }

    table.insert(runtimeErrorRecords, record)
    if journalRecord then journalRecord("Runtime", { Kind = "GuiError", Data = record }) end

    F.appendRuntimeTimeline({
        Time = record.Time,
        Kind = "GuiError",
        Source = source,
        Message = message,
        ErrorCode = code
    })

    F.maybeFlushRuntimeTrace()

    if F.shouldFreezeForErrorMessage(message) and freezeRuntimeTrace then
        freezeRuntimeTrace(
            "DisconnectError",
            {
                Source = source,
                Message = message,
                ErrorCode = code
            }
        )
    end
end

freezeRuntimeTrace = function(reason, details)
    if runtimeHookState.Frozen then
        return false
    end

    if CONFIG.RuntimeTraceHookDiagnostics then
        pcall(F.checkRuntimeHookIntegrity, true, "BeforeFreeze")
    end

    local freezeTime = os.clock() - runtimeStartedAt

    runtimeHookState.Frozen = true
    runtimeTraceActive = false
    runtimeHookState.Active = false
    runtimeHookState.FreezeInfo = {
        Time = freezeTime,
        Reason = F.sanitizeString(reason or "Unknown"),
        Details = details
    }

    F.appendRuntimeTimeline({
        Time = freezeTime,
        Kind = "TraceFrozen",
        Reason = runtimeHookState.FreezeInfo.Reason
    })

    F.pruneRuntimeCaches(true)
    if journalRecord then journalRecord("Runtime", { Kind = "TraceFrozen", Data = runtimeHookState.FreezeInfo }) end
    if flushRecovery then pcall(flushRecovery, true) end
    if writeDiagnostics then pcall(writeDiagnostics, "Disconnected", runtimeHookState.FreezeInfo) end

    for _, record in ipairs(runtimeTimelineRecords) do
        if type(record.Time) == "number" then
            record.SecondsBeforeFreeze = freezeTime - record.Time
        end
    end

    for _, record in ipairs(runtimeHookState.HookRecords) do
        if type(record.Time) == "number" then
            record.SecondsBeforeFreeze = freezeTime - record.Time
        end
    end

    for _, record in ipairs(runtimeHookState.HookIntegrityRecords) do
        if type(record.Time) == "number" then
            record.SecondsBeforeFreeze = freezeTime - record.Time
        end
    end

    if flushRuntimeTrace then
        pcall(flushRuntimeTrace)
    end

    task.defer(function()
        F.disconnectConnections(runtimeCharacterConnections)
        F.disconnectConnections(runtimeConnections)
    end)

    return true
end

function F.primeRuntimeObservers()
    if not CONFIG.RuntimeTrace or not runtimeTraceActive then
        return
    end

    local candidates = F.Capture39 and F.Capture39.runtimeCandidates or {}
    local processed = 0
    local slice = os.clock()
    for _, object in ipairs(candidates) do
        if not runtimeTraceActive or os.clock() >= (F.Capture39.deadline or math.huge) then break end
        if object.Parent then
            local cl = F.safeClassName(object)
            local name, path = F.safeName(object), F.safeFullName(object)
            local oid = instanceIds[object]
            if cl == "RemoteEvent" or cl == "UnreliableRemoteEvent" then
                F.watchRuntimeRemote(object, oid, name, cl, path)
            end
            if F.shouldPrimeRuntimeAttributes(object) then
                F.watchRuntimeAttributes(object, oid, name, cl, path, F.getAttributes(object))
            end
            if F.safeIsA(object, "ValueBase") then F.watchRuntimeValue(object, oid, name, cl, path) end
            F.watchResearchTool(object)
            F.watchResearchInteraction(object, cl)
            F.watchResearchRemote(object)
            F.watchRuntimeGui(object)
            F.V38.observeInstance(object, cl)
            for _, tag in ipairs(F.getTags(object)) do F.V38.watchTags(tag) end
        end
        processed += 1
        if os.clock() - slice >= 0.006 then task.wait(); slice = os.clock() end
    end
    F.Capture39.legacyPrimed = processed
end

function F.startRuntimeTrace()
    if not CONFIG.RuntimeTrace then
        return
    end

    runtimeTraceActive = true
    F.V38.startRuntime()
    if not runtimeTraceActive or (F.Capture39.deadline and os.clock()>=F.Capture39.deadline) then return end
    runtimeHookState.Frozen = false
    runtimeHookState.Active = true
    runtimeHookState.LastFlushAt = os.clock()
    runtimeHookState.MutationsSinceFlush = 0
    runtimeHookState.LastPruneAt = 0
    runtimeHookState.HookIntegrityLastCheckAt = 0
    runtimeHookState.HookIntegrityBaseline = nil
    runtimeHookState.HookIntegrityLast = nil
    runtimeHookState.FlushScheduled = false

    if CONFIG.RuntimeTraceHookDiagnostics then
        F.checkRuntimeHookIntegrity(true, "BeforeDumperNamecallHook")
    end

    F.installOutgoingRemoteHook()

    if CONFIG.RuntimeTraceHookDiagnostics then
        F.checkRuntimeHookIntegrity(true, "AfterDumperNamecallHook")
    end

    if CONFIG.RuntimeTraceDynamicRemotes or CONFIG.RuntimeTraceGui then
        local ok, connection = pcall(function()
            return game.DescendantAdded:Connect(function(object)
                if not runtimeTraceActive then
                    return
                end

                -- Snapshot short-lived notifications before they are removed.
                if CONFIG.RuntimeTraceGui and F.GUI_CLASSES[F.safeClassName(object)] then
                    F.watchRuntimeGui(object, "Added")
                end

                task.defer(function()
                    if not runtimeTraceActive or not object or not object.Parent then
                        return
                    end

                    local className = F.safeClassName(object)
                    local name = F.safeName(object)
                    local path = F.safeFullName(object)
                    F.V38.observeInstance(object, className)
                    if SELECTION.InteractionResearch then
                        F.watchResearchTool(object)
                        F.watchResearchInteraction(object, className)
                        F.watchResearchRemote(object)
                    end

                    if CONFIG.RuntimeTraceDynamicRemotes
                        and (className == "RemoteEvent" or className == "UnreliableRemoteEvent")
                    then
                        F.watchRuntimeRemote(object, instanceIds[object], name, className, path)
                    end

                    if CONFIG.RuntimeTraceToolAttributes
                        or CONFIG.RuntimeTraceAllAttributes
                    then
                        F.watchRuntimeAttributes(
                            object,
                            instanceIds[object],
                            name,
                            className,
                            path,
                            F.getAttributes(object)
                        )
                    end

                    if F.safeIsA(object, "ValueBase") then
                        F.watchRuntimeValue(object, instanceIds[object], name, className, path)
                    end
                end)
            end)
        end)

        if ok and connection then
            table.insert(runtimeConnections, connection)
        else
            F.recordWarning("RuntimeDynamicTrace", nil, connection)
        end
    end

    if CONFIG.RuntimeTraceGui then
        local ok, connection = pcall(function()
            return game.DescendantRemoving:Connect(function(object)
                if guiCapture.Observed[object] and runtimeTraceActive then
                    F.appendGuiRuntimeRecord(object, "Removing")
                end
            end)
        end)
        if ok and connection then
            table.insert(runtimeConnections, connection)
        end
    end

    if CONFIG.VisualCapture then
        local visualOk, visualConnection = pcall(function()
            return game.DescendantAdded:Connect(function(object)
                if not runtimeTraceActive or not F.isVisualAsset(object) then return end
                -- Capture immediately: short-lived effects may be destroyed next frame.
                F.captureDynamicVisual(object, "OnAdded")
                local delaySeconds = math.max(0, tonumber(CONFIG.VisualSecondPassDelay) or 0)
                if delaySeconds > 0 then
                    task.delay(delaySeconds, function()
                        if runtimeTraceActive and object.Parent then
                            F.captureDynamicVisual(object, "AfterInitialization")
                        end
                    end)
                end
            end)
        end)
        if visualOk and visualConnection then
            table.insert(runtimeConnections, visualConnection)
        else
            F.recordWarning("RuntimeVisualCapture", nil, visualConnection)
        end
        local removingOk, removingConnection = pcall(function()
            return game.DescendantRemoving:Connect(function(object)
                if runtimeTraceActive and visualDynamicByInstance[object] then
                    F.captureDynamicVisual(object, "BeforeRemoval")
                end
            end)
        end)
        if removingOk and removingConnection then
            table.insert(runtimeConnections, removingConnection)
        else
            F.recordWarning("RuntimeVisualRemoval", nil, removingConnection)
        end
        task.spawn(function()
            local sampleDelay = math.max(2, tonumber(CONFIG.VisualAnimatorSampleInterval) or 2)
            while runtimeTraceActive do
                for animator in pairs(visualAnimatorInstances) do
                    if not runtimeTraceActive then break end
                    if animator.Parent then
                        F.captureAnimatorPlayback(animator, "RuntimeSample")
                    end
                end
                task.wait(sampleDelay)
            end
        end)
    end

    -- The snapshot has already finished. Registration is bounded by the live deadline.
    task.spawn(F.primeRuntimeObservers)

    if LocalPlayer then
        if SELECTION.InteractionResearch then
            for _, parent in ipairs({
                LocalPlayer:FindFirstChildOfClass("Backpack"),
                LocalPlayer.Character,
                LocalPlayer:FindFirstChildOfClass("StarterGear")
            }) do
                if parent then
                    for _, child in ipairs(parent:GetChildren()) do
                        F.watchResearchTool(child)
                    end
                end
            end
        end
        F.watchLocalCharacter(LocalPlayer.Character)

        local addedOk, addedConnection = pcall(function()
            return LocalPlayer.CharacterAdded:Connect(function(newCharacter)
                if not runtimeTraceActive then
                    return
                end

                F.watchLocalCharacter(newCharacter)
                if SELECTION.InteractionResearch then
                    for _, child in ipairs(newCharacter:GetChildren()) do
                        F.watchResearchTool(child)
                    end
                end
            end)
        end)

        if addedOk and addedConnection then
            table.insert(runtimeConnections, addedConnection)
        end

        local removingOk, removingConnection = pcall(function()
            return LocalPlayer.CharacterRemoving:Connect(function(oldCharacter)
                if not runtimeTraceActive then
                    return
                end

                F.appendRuntimeCharacterRecord(
                    "CharacterRemoving",
                    oldCharacter,
                    nil
                )
            end)
        end)

        if removingOk and removingConnection then
            table.insert(runtimeConnections, removingConnection)
        end
    end

    if CONFIG.RuntimeCaptureLogs then
        local logOk, logConnection = pcall(function()
            return game:GetService("LogService").MessageOut:Connect(function(message, messageType)
                if not runtimeTraceActive then
                    return
                end

                F.appendRuntimeLog(message, messageType)
            end)
        end)

        if logOk and logConnection then
            table.insert(runtimeConnections, logConnection)
        else
            F.recordWarning("RuntimeLogTrace", nil, logConnection)
        end
    end

    local errorSignalOk, errorSignal = pcall(function()
        return game:GetService("GuiService").ErrorMessageChanged
    end)

    if errorSignalOk and errorSignal then
        local connectionOk, connection = pcall(function()
            return errorSignal:Connect(function(message)
                if runtimeHookState.Frozen then
                    return
                end

                local current = F.getCurrentGuiErrorMessage()
                if (not current or current == "") and type(message) == "string" then
                    current = message
                end

                F.handleGuiErrorMessage(current, "GuiService.ErrorMessageChanged")
            end)
        end)

        if connectionOk and connection then
            table.insert(runtimeConnections, connection)
        else
            F.recordWarning("RuntimeDisconnectTrace", nil, connection)
        end
    else
        F.recordWarning(
            "RuntimeDisconnectTrace",
            nil,
            "GuiService.ErrorMessageChanged unavailable; polling fallback will be used"
        )
    end

    local sampleAccumulator = 0
    local errorAccumulator = 0
    local hookIntegrityAccumulator = 0
    local recoveryAccumulator = 0

    local heartbeatOk, heartbeatConnection = pcall(function()
        return game:GetService("RunService").Heartbeat:Connect(function(deltaTime)
            recoveryAccumulator = recoveryAccumulator + deltaTime
            if recoveryAccumulator >= CONFIG.RecoveryFlushSeconds then
                recoveryAccumulator = 0
                if flushRecovery then pcall(flushRecovery, false) end
                if writeDiagnostics and currentStage ~= "complete" then
                    pcall(writeDiagnostics, runtimeHookState.Frozen and "Disconnected" or "InProgress")
                end
            end
            if not runtimeTraceActive then
                return
            end

            sampleAccumulator = sampleAccumulator + deltaTime
            errorAccumulator = errorAccumulator + deltaTime
            hookIntegrityAccumulator = hookIntegrityAccumulator + deltaTime

            local sampleInterval = math.max(
                0.03,
                tonumber(CONFIG.RuntimeCharacterSampleInterval) or 0.15
            )

            if CONFIG.RuntimeTraceCharacter and sampleAccumulator >= sampleInterval then
                sampleAccumulator = 0
                F.sampleLocalCharacter()
            end

            if errorAccumulator >= 0.25 then
                errorAccumulator = 0
                local message = F.getCurrentGuiErrorMessage()
                if message and message ~= "" then
                    F.handleGuiErrorMessage(message, "GuiServicePoll")
                end
            end

            local hookInterval =
                math.max(0.03, tonumber(CONFIG.RuntimeHookIntegrityInterval) or 0.20)
            if CONFIG.RuntimeTraceHookDiagnostics
                and hookIntegrityAccumulator >= hookInterval
            then
                hookIntegrityAccumulator = 0
                F.checkRuntimeHookIntegrity(false, "Heartbeat")
            end
        end)
    end)

    if heartbeatOk and heartbeatConnection then
        table.insert(runtimeConnections, heartbeatConnection)
    else
        F.recordWarning("RuntimeHeartbeatTrace", nil, heartbeatConnection)
    end
end

function F.getSortedChildren(object)
    local ok, children = pcall(function()
        return object:GetChildren()
    end)
    if not ok then
        F.recordError("GetChildren", object, children)
        return {}
    end
    if selectedSnapshotNodes then
        local filtered = {}
        for index = 1, #children do
            local child = children[index]
            if selectedSnapshotNodes[child] then
                filtered[#filtered + 1] = child
            end
        end
        children = filtered
    end
    if #children <= 1 then return children end
    local keys = {}
    for _, child in ipairs(children) do
        keys[child] = { Class = F.safeClassName(child):lower(), Name = F.safeName(child):lower() }
    end
    table.sort(children, function(a, b)
        local left, right = keys[a], keys[b]
        if left.Class ~= right.Class then return left.Class < right.Class end
        return left.Name < right.Name
    end)
    return children
end

function F.makeFailedNode(object, parentId, dumpError)
    local id = F.assignInstanceId(object)
    local name = F.safeName(object)
    local className = F.safeClassName(object)
    local path = F.safeFullName(object)
    F.updateInstanceMeta(object, id, parentId, name, className, path)

    return {
        Id = id,
        Name = name,
        ClassName = className,
        Path = path,
        ParentId = parentId,
        DumpError = F.sanitizeString(dumpError),
        Tags = {},
        Children = {}
    }
end

local dumpNode

dumpNode = function(object, parentId, context)
    if (selectedSnapshotNodes and not selectedSnapshotNodes[object])
        or object == selectionGui then
        return nil, "filtered"
    end
    local previousVisitId = traversedInstances[object]
    if previousVisitId then
        local previousMeta = instanceMetaById[previousVisitId]
        F.recordWarning(
            "RevisitedInstance",
            object,
            string.format(
                "Instance #%d was already traversed at %s and was skipped on a later encounter",
                previousVisitId,
                previousMeta and previousMeta.Path or "<unknown>"
            )
        )
        return nil, "revisited"
    end

    local id = F.assignInstanceId(object)
    local expectedParent = context and context.ParentObject or nil
    if expectedParent then
        local actualParent, parentReadable = F.safeGet(object, "Parent")
        if parentReadable and actualParent ~= expectedParent then
            F.recordWarning(
                "ParentChangedBeforeVisit",
                object,
                "Instance changed parent after GetChildren() and was skipped from the stale parent snapshot"
            )
            return nil, "parent_changed"
        end
    end

    local name = F.safeName(object)
    local className = F.safeClassName(object)
    local path = F.safeFullName(object)
    recoveryLastPath = path
    recoveryLastClass = className

    if invalidClassObjects[object] and not invalidClassWarned[object] then
        invalidClassWarned[object] = true
        F.recordWarning(
            "InvalidClassName",
            object,
            "ClassName was empty or unreadable and was replaced with Instance"
        )
    end

    traversedInstances[object] = id
    F.updateInstanceMeta(object, id, parentId, name, className, path)

    nodeCount = nodeCount + 1

    local checkpointEvery = math.max(0, tonumber(CONFIG.ProgressCheckpointEvery) or 0)
    if checkpointEvery > 0
        and nodeCount % checkpointEvery == 0
        and checkpointStage
    then
        checkpointStage("snapshot_traversal")
    end

    if nodeCount % YIELD_EVERY == 0 then
        F.logProgress(false, "snapshot")
        local now = os.clock()
        if now - lastTraversalYield >= (CONFIG.MaxTraversalSliceSeconds or 0.014) then
            local heavy = CONFIG.HeavyGameYieldAfterNodes or 12000
            task.wait(nodeCount >= heavy and (CONFIG.HeavyGameYieldSeconds or 0) or 0)
            lastTraversalYield = os.clock()
        end
    end
    local source = F.resolveInventorySource(object, context and context.InventorySource or nil)
    local parentToolState = context and context.ToolState or nil

    classCounts[className] = (classCounts[className] or 0) + 1

    -- A filtered export needs full data for selected classes, but its
    -- ancestor-only nodes do not need expensive visual/physics property reads.
    local isValue = SELECTION.Values and F.classIsA(object, className, "ValueBase")
    local isVisual = SELECTION.Visuals and F.isVisualAsset(object, className)
    local isRemote = REMOTE_BUCKETS[className] ~= nil
    local isScript = SCRIPT_BUCKETS[className] ~= nil
    local needsAttributes = not CONFIG.FastSelectiveCapture or SELECTION.Structure
        or SELECTION.Values or SELECTION.PlayersTools or SELECTION.Runtime
        or (SELECTION.InteractionResearch and (isRemote or className == "Tool"))
        or (SELECTION.Remotes and isRemote) or isVisual
    local needsTags = not CONFIG.FastSelectiveCapture or SELECTION.Structure
        or ((SELECTION.Remotes or SELECTION.InteractionResearch) and isRemote)
        or isValue or isVisual
    local needsProperties = not CONFIG.FastSelectiveCapture or SELECTION.Structure
        or SELECTION.PlayersTools or (SELECTION.InteractionResearch and className == "Tool")
        or isVisual or isValue
        or (SELECTION.GUI and F.GUI_CLASSES[className])
        or ((SELECTION.Scripts or SELECTION.LocalSources or SELECTION.ModuleSources) and isScript)
    local attributes = needsAttributes and F.getAttributes(object) or {}
    local tags = needsTags and F.getTags(object) or {}
    if runtimeTraceActive then
        for _, tag in ipairs(tags) do F.V38.watchTags(tag) end
    end
    local properties = needsProperties and F.getUsefulProperties(object, className) or {}
    local metaRecord = instanceMetaById[id]
    if metaRecord then
        metaRecord.HasAttributes = next(attributes) ~= nil
        metaRecord.IsValueBase = F.classIsA(object, className, "ValueBase")
    end
    if SELECTION.Visuals then F.V38.trackAssets(object, properties, "Snapshot") end
    if F.Capture39 and F.Capture39.registerBaseline then
        F.Capture39.registerBaseline(object, id, className, properties, attributes)
    end

    if SELECTION.Structure and #tags > 0 then
        for _, tag in ipairs(tags) do tagCounts[tag] = (tagCounts[tag] or 0) + 1 end
        if #tagRecords < CONFIG.MaxTagRecords then
            tagRecords[#tagRecords + 1] = { Id = id, Path = path, ClassName = className, Tags = tags }
        else
            tagOmitted = tagOmitted + 1
        end
    end
    if SELECTION.Structure and INTERACTION_CLASSES[className] then
        if #interactionRecords < CONFIG.MaxInteractionRecords then
            interactionRecords[#interactionRecords + 1] = {
                Id = id, ParentId = parentId, Name = name, Path = path,
                ClassName = className,
                Properties = not CONFIG.CompactSecondaryIndexes and properties or nil,
                Attributes = not CONFIG.CompactSecondaryIndexes and F.optionalMap(attributes) or nil,
                Tags = tags
            }
        else interactionOmitted = interactionOmitted + 1 end
    end
    if SELECTION.Structure and PHYSICS_CLASSES[className] then
        if #physicsRecords < CONFIG.MaxPhysicsRecords then
            physicsRecords[#physicsRecords + 1] = {
                Id = id, ParentId = parentId, Name = name, Path = path,
                ClassName = className,
                Properties = not CONFIG.CompactSecondaryIndexes and properties or nil,
                Attributes = not CONFIG.CompactSecondaryIndexes and F.optionalMap(attributes) or nil
            }
        else physicsOmitted = physicsOmitted + 1 end
    end
    if journalRecord then
        journalRecord("Snapshot", {
            Id = id, ParentId = parentId, Name = name, ClassName = className,
            Path = path, Attributes = F.optionalMap(attributes), Tags = tags,
            Properties = F.optionalMap(properties)
        })
    end
    if flushRecovery and nodeCount % math.max(1, CONFIG.RecoverySnapshotBatch) == 0 then
        flushRecovery(true)
    end

    if className == "Animator" and CONFIG.VisualCapture then
        F.registerVisualAnimator(object)
        F.captureAnimatorPlayback(object, "Snapshot")
    end

    if CONFIG.VisualCapture and isVisual then
        if #visualSnapshotRecords < math.max(0, CONFIG.VisualMaxSnapshotEntries) then
            visualSnapshotSaved = visualSnapshotSaved + 1
            visualSnapshotRecords[#visualSnapshotRecords + 1] = F.makeVisualRecord(
                object, id, parentId, name, className, path, attributes, tags, properties
            )
        else
            visualSnapshotOmitted = visualSnapshotOmitted + 1
        end
    end

    if SELECTION.Values then F.registerAttributes(id, name, className, path, attributes) end
    if SELECTION.GUI then F.captureSnapshotGui(object, id, parentId, name, className, path, properties) end
    if SELECTION.Remotes or SELECTION.InteractionResearch then
        F.registerRemote(object, id, name, className, parentId, path, attributes, tags)
    end
    if SELECTION.Scripts or SELECTION.LocalSources or SELECTION.ModuleSources
        or SELECTION.InteractionResearch then
        F.registerScript(object, id, name, className, parentId, path, properties)
    end
    if SELECTION.Values then F.registerValue(object, id, name, className, parentId, path, attributes, tags) end
    if SELECTION.PlayersTools or SELECTION.InteractionResearch then
        F.registerToolDescendant(parentToolState, object, id, className, name)
    end

    if SELECTION.PlayersTools then
        F.scanAttributesForPlayerReferences(id, attributes)
        F.scanValueForPlayerReferences(id, "Name", name)
        for property, value in pairs(properties) do
            if type(value) == "string" then
                F.scanValueForPlayerReferences(id, "Property:" .. property, value)
            end
        end
        if F.safeIsA(object, "ValueBase") then
            local rawValue, readable = F.safeGet(object, "Value")
            if readable then F.scanValueForPlayerReferences(id, "Value", rawValue) end
        end
    end

    F.watchRuntimeRemote(object, id, name, className, path)
    F.watchResearchTool(object)
    F.watchResearchInteraction(object, className)
    F.watchRuntimeAttributes(object, id, name, className, path, attributes)
    F.watchRuntimeValue(object, id, name, className, path)
    F.watchRuntimeGui(object)
    F.V38.observeInstance(object, className)

    local currentToolState = parentToolState
    if (SELECTION.PlayersTools or SELECTION.InteractionResearch)
        and (className == "Tool" or F.safeIsA(object, "Tool")) then
        currentToolState = F.createToolRecord(
            object,
            id,
            name,
            className,
            path,
            source,
            attributes,
            properties
        )
    end

    local node = {
        Id = id,
        Name = name,
        ClassName = className,
        Path = path,
        ParentId = parentId,
        Attributes = F.optionalMap(attributes),
        Tags = tags,
        Properties = F.optionalMap(properties),
        Children = {}
    }

    for _, child in ipairs(F.getSortedChildren(object)) do
        local ok, childData, childStatus = pcall(
            dumpNode,
            child,
            id,
            {
                InventorySource = source,
                ToolState = currentToolState,
                ParentObject = object
            }
        )

        if ok then
            if childData then
                table.insert(node.Children, childData)
            elseif childStatus == nil then
                F.recordError("DumpNode", child, "dumpNode returned no data")
            end
        else
            F.recordError("DumpNode", child, childData)
            table.insert(node.Children, F.makeFailedNode(child, id, childData))
        end
    end

    if expectedParent then
        local finalParent, parentReadable = F.safeGet(object, "Parent")
        if parentReadable and finalParent ~= expectedParent then
            F.recordWarning(
                "ParentChangedDuringVisit",
                object,
                "Instance changed parent while it was being dumped; the node keeps its first-seen snapshot location"
            )
        end
    end

    return node
end

function F.makeTree(node)
    local output = {}
    local nodeStack = { node }
    local depthStack = { 0 }
    local processed = 0

    while #nodeStack > 0 do
        local stackIndex = #nodeStack
        local current = nodeStack[stackIndex]
        local depth = depthStack[stackIndex]
        nodeStack[stackIndex] = nil
        depthStack[stackIndex] = nil

        local prefix = string.rep("    ", depth)
        local suffix = current.DumpError and " [dump error]" or ""

        output[#output + 1] = string.format(
            "%s%s [%s] (#%s)%s",
            prefix,
            F.escapeText(current.Name),
            F.escapeText(current.ClassName),
            tostring(current.Id),
            suffix
        )

        for index = #current.Children, 1, -1 do
            nodeStack[#nodeStack + 1] = current.Children[index]
            depthStack[#depthStack + 1] = depth + 1
        end

        processed = processed + 1
        if processed % 2000 == 0 then
            task.wait()
        end
    end

    return output
end

function F.sortRecordsByPath(records)
    table.sort(records, function(a, b)
        if a.Path ~= b.Path then
            return a.Path < b.Path
        end

        return a.Id < b.Id
    end)
end

function F.tokenizeText(value)
    local text = F.sanitizeString(value or "")
    text = string.gsub(text, "([a-z0-9])([A-Z])", "%1 %2")
    text = string.gsub(text, "[^%w]+", " ")

    local tokens = {}
    local seen = {}

    for token in string.gmatch(text, "%w+") do
        local lowered = string.lower(token)
        if not seen[lowered] then
            seen[lowered] = true
            table.insert(tokens, token)
        end
    end

    return tokens
end

function F.buildAncestorNames(parentId)
    local reverse = {}
    local currentId = parentId
    local guard = 0

    while currentId and guard < 128 do
        guard = guard + 1
        local meta = instanceMetaById[currentId]
        if not meta then
            break
        end

        table.insert(reverse, meta.Name)
        currentId = meta.ParentId
    end

    local result = {}
    for index = #reverse, 1, -1 do
        table.insert(result, reverse[index])
    end

    return result
end

function F.enrichRemoteRecords()
    for _, bucket in pairs(remoteIndex) do
        for _, record in ipairs(bucket) do
            record.Ancestors = F.buildAncestorNames(record.ParentId)

            local tokenMap = {}
            local tokens = {}

            local function addTokens(value)
                for _, token in ipairs(F.tokenizeText(value)) do
                    local lowered = string.lower(token)
                    if not tokenMap[lowered] then
                        tokenMap[lowered] = true
                        table.insert(tokens, token)
                    end
                end
            end

            addTokens(record.Name)
            for _, ancestorName in ipairs(record.Ancestors) do
                addTokens(ancestorName)
            end

            table.sort(tokens, function(a, b)
                return string.lower(a) < string.lower(b)
            end)

            record.Tokens = tokens
        end
    end
end

function F.buildPathStats(instanceIndex)
    local counts = {}

    for _, meta in ipairs(instanceIndex) do
        counts[meta.Path] = (counts[meta.Path] or 0) + 1
    end

    local collisions = {}
    local groups = 0
    local affected = 0

    for path, count in pairs(counts) do
        if count > 1 then
            groups = groups + 1
            affected = affected + count
            table.insert(collisions, {
                Path = path,
                Count = count
            })
        end
    end

    table.sort(collisions, function(a, b)
        if a.Count ~= b.Count then
            return a.Count > b.Count
        end

        return a.Path < b.Path
    end)

    local top = {}
    for index = 1, math.min(50, #collisions) do
        top[index] = collisions[index]
    end

    return {
        DuplicatePathGroups = groups,
        InstancesInDuplicatePaths = affected,
        TopCollisions = top
    }
end

function F.buildPlayerIndex()
    local referenceCounts = {}
    for _, reference in ipairs(playerReferences) do
        referenceCounts[reference.UserId] = (referenceCounts[reference.UserId] or 0) + 1
    end

    local records = {}

    for _, descriptor in ipairs(playerDescriptors) do
        local player = descriptor.Player
        local team, teamReadable = F.safeGet(player, "Team")
        local teamColor, teamColorReadable = F.safeGet(player, "TeamColor")
        local neutral, neutralReadable = F.safeGet(player, "Neutral")

        local record = {
            Name = F.sanitizeString(descriptor.Name),
            DisplayName = F.sanitizeString(descriptor.DisplayName),
            UserId = descriptor.UserId,
            PlayerId = instanceIds[player],
            CharacterId = descriptor.Character and instanceIds[descriptor.Character] or nil,
            BackpackId = descriptor.Backpack and instanceIds[descriptor.Backpack] or nil,
            PlayerGuiId = descriptor.PlayerGui and instanceIds[descriptor.PlayerGui] or nil,
            StarterGearId = descriptor.StarterGear and instanceIds[descriptor.StarterGear] or nil,
            ReferenceCount = referenceCounts[descriptor.UserId] or 0
        }

        if teamReadable and team then
            record.NativeTeam = F.makeInstanceReference(team)
        end

        if teamColorReadable and teamColor ~= nil then
            record.TeamColor = serializeValue(teamColor)
        end

        if neutralReadable and neutral ~= nil then
            record.Neutral = neutral
        end

        table.insert(records, record)
    end

    return {
        Total = #records,
        Players = records
    }
end

local STATE_BUCKETS = {
    Players = function(meta) return meta.ClassName == "Player" end,
    Values = function(meta) return meta.IsValueBase == true end,
    Attributes = function(meta) return meta.HasAttributes == true end,
    Tools = function(meta) return meta.ClassName == "Tool" end,
    Remotes = function(meta) return REMOTE_BUCKETS[meta.ClassName] ~= nil end,
    Interfaces = function(meta) return F.GUI_CLASSES[meta.ClassName] == true end,
    Humanoids = function(meta) return meta.ClassName == "Humanoid" end
}

function F.stateRecordFromMeta(meta, valueById)
    local record = {
        Id = meta.Id, Name = meta.Name, ClassName = meta.ClassName,
        Path = meta.Path, ParentId = meta.ParentId
    }
    local valueRecord = valueById[meta.Id]
    if valueRecord then record.Value = valueRecord.Value end
    return record
end

function F.buildStateIndex(instanceIndex)
    local buckets, counts, valueById, attributeIds = {}, {}, {}, {}
    for _, valueRecord in ipairs(valueRecords) do valueById[valueRecord.Id] = valueRecord end
    for _, row in ipairs(attributeIndex) do attributeIds[row.Id] = true end
    for bucketName in pairs(STATE_BUCKETS) do
        buckets[bucketName] = {}
        counts[bucketName] = 0
    end
    for _, meta in ipairs(instanceIndex) do
        local className = meta.ClassName
        for bucketName, predicate in pairs(STATE_BUCKETS) do
            local matched
            if bucketName == "Values" then
                matched = predicate(meta) or valueById[meta.Id] ~= nil
            elseif bucketName == "Attributes" then
                matched = predicate(meta) or attributeIds[meta.Id] == true
            else
                matched = predicate(meta)
            end
            if matched then
                counts[bucketName] = counts[bucketName] + 1
                if #buckets[bucketName] < CONFIG.StateIndexMaxPerBucket then
                    buckets[bucketName][#buckets[bucketName] + 1] =
                        F.stateRecordFromMeta(meta, valueById)
                end
            end
        end
    end
    return { Counts = counts, Buckets = buckets }
end

function F.finalizeIndexes()
    F.sortRecordsByPath(attributeIndex)
    F.sortRecordsByPath(toolRecords)
    F.sortRecordsByPath(valueRecords)

    table.sort(playerReferences, function(a, b)
        if a.UserId ~= b.UserId then
            return a.UserId < b.UserId
        end

        if a.ObjectId ~= b.ObjectId then
            return a.ObjectId < b.ObjectId
        end

        if a.Field ~= b.Field then
            return a.Field < b.Field
        end

        return a.MatchKind < b.MatchKind
    end)

    for _, bucket in pairs(remoteIndex) do
        F.sortRecordsByPath(bucket)
    end

    for _, bucket in pairs(scriptIndex) do
        F.sortRecordsByPath(bucket)
    end

    for _, record in ipairs(toolRecords) do
        table.sort(record.AnimationIds)
        table.sort(record.SoundIds)
        table.sort(record.ValueIds)
        table.sort(record.DescendantIds)
    end

    for _, ids in pairs(inventoryToolIds) do
        table.sort(ids)
    end

    F.enrichRemoteRecords()
end

function F.buildInstanceIndex()
    local list = {}

    for id = 1, nextInstanceId do
        local meta = instanceMetaById[id]
        if meta then
            table.insert(list, meta)
        end
    end

    return list
end

function F.buildInventory()
    return {
        Player = LocalPlayer and F.makeInstanceReference(LocalPlayer) or nil,
        Backpack = F.makeInstanceReference(backpack),
        Character = F.makeInstanceReference(character),
        StarterGear = F.makeInstanceReference(starterGear),
        ToolIds = inventoryToolIds
    }
end

function F.totalBucketCount(index)
    local total = 0
    for _, bucket in pairs(index) do
        total = total + #bucket
    end
    return total
end

function F.totalRemoteCount()
    return F.totalBucketCount(remoteIndex)
end

function F.totalScriptCount()
    return F.totalBucketCount(scriptIndex)
end

function F.buildSummary(elapsed, pathStats)
    local classes = {}

    for className, count in pairs(classCounts) do
        table.insert(classes, {
            ClassName = className,
            Count = count
        })
    end

    table.sort(classes, function(a, b)
        if a.Count ~= b.Count then
            return a.Count > b.Count
        end

        return a.ClassName < b.ClassName
    end)

    local lines = {
        "Schema: " .. SCHEMA_NAME,
        "Schema Version: " .. tostring(SCHEMA_VERSION),
        "Game: " .. F.sanitizeString(game.Name),
        "PlaceId: " .. tostring(game.PlaceId),
        "GameId: " .. tostring(game.GameId),
        "JobId: " .. F.sanitizeString(game.JobId),
        "Serialized Instance Records: " .. tostring(nextInstanceId),
        "Traversed Descendants: " .. tostring(nodeCount),
        "Registered IDs: " .. tostring(nextInstanceId),
        "Remotes / Bindables: " .. tostring(F.totalRemoteCount()),
        "Scripts: " .. tostring(F.totalScriptCount()),
        "Client RunContext Scripts queued: " .. tostring(clientDecompileStats.RunContextClientQueued),
        "Client RunContext Scripts decompiled: " .. tostring(clientDecompileStats.RunContextClientSucceeded),
        "Local decompiler fallback available: " .. tostring(CONFIG.UseExecutorDecompilerFallback and capabilities.decompile),
        "Interaction Research: " .. tostring(SELECTION.InteractionResearch),
        "Outgoing Hook (opt-in): " .. tostring(CONFIG.RuntimeTraceOutgoingRemotes),
        "LocalScripts queued for decompile: " .. tostring(clientDecompileStats.Queued - clientDecompileStats.RunContextClientQueued),
        "LocalScripts decompiled: " .. tostring(clientDecompileStats.Succeeded - clientDecompileStats.RunContextClientSucceeded),
        "LocalScripts decompile failed: " .. tostring(clientDecompileStats.Failed - clientDecompileStats.RunContextClientFailed),
        "LocalScripts decompile skipped: " .. tostring(clientDecompileStats.Skipped - clientDecompileStats.RunContextClientSkipped),
        "ModuleScripts queued for decompile: " .. tostring(moduleDecompileStats.Queued),
        "ModuleScripts decompiled: " .. tostring(moduleDecompileStats.Succeeded),
        "ModuleScripts decompile failed: " .. tostring(moduleDecompileStats.Failed),
        "ModuleScripts decompile timed out: " .. tostring(moduleDecompileStats.TimedOut),
        "ModuleScripts ignored by DecompileIgnore: " .. tostring(moduleDecompileStats.Ignored),
        "ModuleScripts decompile skipped: " .. tostring(moduleDecompileStats.Skipped),
        "Objects With Attributes: " .. tostring(#attributeIndex),
        "ValueBase Records: " .. tostring(#valueRecords),
        "GUI Elements: " .. tostring(guiCapture.SnapshotSaved),
        "GUI Snapshot Omitted: " .. tostring(guiCapture.SnapshotOmitted),
        "Player References: " .. tostring(#playerReferences),
        "Tools: " .. tostring(#toolRecords),
        "Duplicate Path Groups: " .. tostring(pathStats.DuplicatePathGroups),
        "Instances In Duplicate Paths: " .. tostring(pathStats.InstancesInDuplicatePaths),
        "Errors: " .. tostring(#errors),
        "Warnings: " .. tostring(#warnings),
        "Sanitized invalid UTF-8 unique strings: " .. tostring(invalidUtf8StringCount),
        "Invalid / empty class names: " .. tostring(invalidClassNameCount),
        "Time: " .. string.format("%.2fs", elapsed),
        "Runtime Trace: " .. tostring(CONFIG.RuntimeTrace),
        "Runtime Trace Frozen: " .. tostring(runtimeHookState.Frozen),
        "Runtime Ring Window: " .. tostring(CONFIG.RuntimeRingWindowSeconds) .. "s",
        "Runtime Remote Events: " .. tostring(#runtimeEventRecords),
        "  RemoteEvent: " .. tostring(#runtimeEventCategoryRecords.RemoteEvent),
        "  UnreliableRemoteEvent: " .. tostring(#runtimeEventCategoryRecords.UnreliableRemoteEvent),
        "  RemoteFunction: " .. tostring(#runtimeEventCategoryRecords.RemoteFunction),
        "  Other: " .. tostring(#runtimeEventCategoryRecords.Other),
        "Runtime Value Changes: " .. tostring(#runtimeValueRecords),
        "Runtime Attribute Changes: " .. tostring(#runtimeAttributeRecords),
        "Runtime GUI Changes: " .. tostring(#guiCapture.Records),
        "Runtime Character Records: " .. tostring(#runtimeCharacterRecords),
        "Runtime Log Records: " .. tostring(#runtimeLogRecords),
        "Runtime Timeline Records: " .. tostring(#runtimeTimelineRecords),
        "Runtime Error Messages: " .. tostring(#runtimeErrorRecords),
        "Runtime Hook Observations: " .. tostring(#runtimeHookState.HookRecords),
        "Runtime Hook Integrity Records: " .. tostring(#runtimeHookState.HookIntegrityRecords),
        "Buffer Capture: " .. tostring(CONFIG.RuntimeCaptureBuffers and capabilities.buffer_len),
        "Outgoing Remote Hook: " .. tostring(CONFIG.RuntimeTraceOutgoingRemotes and capabilities.hookmetamethod and capabilities.getnamecallmethod),
        "",
        "Top Duplicate Paths:"
    }

    if #pathStats.TopCollisions == 0 then
        table.insert(lines, "(none)")
    else
        for index = 1, math.min(10, #pathStats.TopCollisions) do
            local collision = pathStats.TopCollisions[index]
            table.insert(
                lines,
                string.format("%dx %s", collision.Count, F.escapeText(collision.Path))
            )
        end
    end

    table.insert(lines, "")
    table.insert(lines, "Class Counts:")

    for _, entry in ipairs(classes) do
        table.insert(
            lines,
            string.format("%s: %d", entry.ClassName, entry.Count)
        )
    end

    return table.concat(lines, "\n")
end

function F.encodeJSON(data, label)
    local ok, result = pcall(function()
        return HttpService:JSONEncode(data)
    end)

    if ok then
        return result, true
    end

    F.recordError("JSONEncode", nil, result, label)

    local fallbackOk, fallback = pcall(function()
        return HttpService:JSONEncode({
            Error = F.sanitizeString(result),
            Message = F.sanitizeString(label .. " export failed")
        })
    end)

    if fallbackOk then
        return fallback, false
    end

    return "{}", false
end

function F.ensureFolder(path)
    if capabilities.isfolder then
        local ok, exists = pcall(isfolder, path)
        if ok and exists then
            return true
        end
    end

    if capabilities.makefolder then
        local ok = pcall(makefolder, path)
        if ok then
            return true
        end

        if capabilities.isfolder then
            local checkOk, exists = pcall(isfolder, path)
            if checkOk and exists then
                return true
            end
        end

        if not capabilities.isfolder then
            return true
        end
    end

    return false
end

function F.selectOutputFolder()
    local base = "GameStructureDump"
    local chosen = base
    if capabilities.isfolder then
        local count = 1
        while count <= 100000 do
            local ok, exists = pcall(isfolder, chosen)
            if not ok then
                return false, "isfolder failed: " .. tostring(exists)
            end
            if not exists then break end
            count = count + 1
            chosen = base .. tostring(count)
        end
        if count > 100000 then
            return false, "unable to find an unused dump folder"
        end
    else
        -- Without isfolder, never risk silently overwriting an existing dump.
        local ok, guid = pcall(function() return HttpService:GenerateGUID(false) end)
        if not ok then return false, "isfolder unavailable and could not generate a unique fallback name" end
        chosen = base .. "_" .. tostring(guid):gsub("%-", "")
    end

    local old = OUTPUT_FOLDER
    local function move(path)
        if type(path) == "string" and path:sub(1, #old + 1) == old .. "/" then
            return chosen .. path:sub(#old + 1)
        end
        return path
    end
    META_FILE = move(META_FILE)
    TREE_FILE = move(TREE_FILE)
    STRUCTURE_FILE = move(STRUCTURE_FILE)
    INSTANCES_FILE = move(INSTANCES_FILE)
    VISUAL_ASSETS_FILE = move(VISUAL_ASSETS_FILE)
    GUI_FILE = move(GUI_FILE)
    RUNTIME_VISUAL_ASSETS_FILE = move(RUNTIME_VISUAL_ASSETS_FILE)
    REMOTES_FILE = move(REMOTES_FILE)
    SCRIPTS_FILE = move(SCRIPTS_FILE)
    SUMMARY_FILE = move(SUMMARY_FILE)
    INVENTORY_FILE = move(INVENTORY_FILE)
    ATTRIBUTES_FILE = move(ATTRIBUTES_FILE)
    TOOLS_FILE = move(TOOLS_FILE)
    VALUES_FILE = move(VALUES_FILE)
    PLAYERS_FILE = move(PLAYERS_FILE)
    AVATAR_INSPECTION_FILE = move(AVATAR_INSPECTION_FILE)
    PLAYER_REFERENCES_FILE = move(PLAYER_REFERENCES_FILE)
    STATE_FILE = move(STATE_FILE)
    MANIFEST_FILE = move(MANIFEST_FILE)
    ERRORS_FILE = move(ERRORS_FILE)
    WARNINGS_FILE = move(WARNINGS_FILE)
    DIAGNOSTICS_FILE = move(DIAGNOSTICS_FILE)
    CRASH_FILE = move(CRASH_FILE)
    PREVIOUS_RUN_FILE = move(PREVIOUS_RUN_FILE)
    RECOVERY_FOLDER = move(RECOVERY_FOLDER)
    TAGS_FILE = move(TAGS_FILE)
    INTERACTIONS_FILE = move(INTERACTIONS_FILE)
    PHYSICS_FILE = move(PHYSICS_FILE)
    REMOTE_USAGE_FILE = move(REMOTE_USAGE_FILE)
    INTERACTION_RESEARCH_FILE = move(INTERACTION_RESEARCH_FILE)
    INTERACTION_EVENTS_FILE = move(INTERACTION_EVENTS_FILE)
    SOURCE_REFERENCES_FILE = move(SOURCE_REFERENCES_FILE)
    CONNECTION_RESEARCH_FILE = move(CONNECTION_RESEARCH_FILE)
    MODULE_SOURCES_FOLDER = move(MODULE_SOURCES_FOLDER)
    CLIENT_SOURCES_FOLDER = move(CLIENT_SOURCES_FOLDER)
    for kind, path in pairs(RUNTIME_FILES) do
        RUNTIME_FILES[kind] = move(path)
    end
    OUTPUT_FOLDER = chosen
    if not F.ensureOutputFolder() then
        return false, "failed to create: " .. chosen
    end
    return true
end

function F.ensureOutputFolder()
    return F.ensureFolder(OUTPUT_FOLDER)
end

function F.writeSafe(path, contents)
    local ok, writeError = pcall(writefile, path, contents)
    if not ok then
        F.recordError("WriteFile", nil, writeError, path)
        return false
    end

    return true
end

-- Persistent raw bytecode also protects against a decompiler timeout and a
-- script that is destroyed before its queued worker can run.
function F.cacheScriptBytecode(object, record, bytecode)
    if not record or type(bytecode) ~= "string" or bytecode == "" then return false end
    if record.Bytecode and record.Bytecode.File then return true end
    local discovery = F.scriptDiscovery
    local folder = discovery.BytecodeFolder or (OUTPUT_FOLDER .. "/bytecode")
    if not F.ensureFolder(folder) then
        discovery.CaptureFailures = discovery.CaptureFailures + 1
        return false
    end
    discovery.BytecodeFolder = folder
    local path = string.format("%s/%06d_%s.bin", folder, record.Id,
        F.sanitizeFileComponent(record.Name))
    if not F.writeSafe(path, bytecode) then
        discovery.CaptureFailures = discovery.CaptureFailures + 1
        return false
    end
    record.Bytecode = { File = path, Bytes = #bytecode }
    -- Some executors provide writefile but not readfile.
    if type(readfile) ~= "function" then
        discovery.BytecodeInMemory[object] = bytecode
    end
    discovery.CapturedBytecode = discovery.CapturedBytecode + 1
    return true
end

function F.captureEarlyScriptBytecode(object, record)
    if not capabilities.getscriptbytecode or not record then return end
    if not ((record.ClientExecutable and CONFIG.DecompileLocalScripts)
        or (record.ClassName == "ModuleScript" and CONFIG.DecompileModuleScripts
            and not record.Decompile)) then return end
    if record.Bytecode and record.Bytecode.File then return end
    local ok, bytecode = pcall(getscriptbytecode, object)
    if ok and type(bytecode) == "string" and #bytecode > 0 then
        -- Capture synchronously, before the engine can remove a transient script.
        F.cacheScriptBytecode(object, record, bytecode)
    end
end

function F.discoverScript(object, source, urgent)
    if typeof(object) ~= "Instance" then return end
    if object == selectionGui or (selectionGui and F.safeIsDescendantOf(object, selectionGui)) then
        return
    end
    local className = F.safeClassName(object)
    if not SCRIPT_BUCKETS[className] then return end
    local path = F.safeFullName(object)
    if CONFIG.SkipEngineInternals and
        (path:sub(1, 13) == "game.CoreGui."
        or path == "game.CoreGui"
        or path:sub(1, 18) == "game.CorePackages."
        or path == "game.CorePackages") then return end
    local parent = F.safeGet(object, "Parent")
    local id = F.assignInstanceId(object)
    local record = F.registerScript(object, id, F.safeName(object), className,
        parent and F.assignInstanceId(parent) or nil, path, {}, source)
    if record and urgent then F.captureEarlyScriptBytecode(object, record) end
end

function F.discoverDetachedSubtree(root, source, urgent)
    if typeof(root) ~= "Instance" then return end
    local ok, children = pcall(function() return root:GetDescendants() end)
    if not ok or type(children) ~= "table" then return end
    for index, object in ipairs(children) do
        F.discoverScript(object, source, true)
        if not urgent and index % 256 == 0 then task.wait() end
    end
end

function F.scanScriptProviders(phase)
    local discovery = F.scriptDiscovery
    if not discovery.Active or discovery.Scanning then return end
    discovery.Scanning = true
    local ok, failure = pcall(function()
        local providers = {
            { "getscripts", getscripts },
            { "getrunningscripts", getrunningscripts },
            { "getloadedmodules", getloadedmodules },
            { "getnilinstances", getnilinstances },
            { "getinstances", getinstances }
        }
        for _, provider in ipairs(providers) do
            if not discovery.Active then break end
            local name, reader = provider[1], provider[2]
            if type(reader) == "function" then
                local success, objects = pcall(reader)
                local stat = discovery.ProviderStats[name] or { Calls = 0, Found = 0, Errors = 0 }
                discovery.ProviderStats[name] = stat
                stat.Calls = stat.Calls + 1
                if success and type(objects) == "table" then
                    local visited = 0
                    for _, object in pairs(objects) do
                        if not discovery.Active then break end
                        visited = visited + 1
                        if typeof(object) == "Instance" then
                            if SCRIPT_BUCKETS[F.safeClassName(object)] then
                                F.discoverScript(object, name, true)
                                stat.Found = stat.Found + 1
                            elseif name == "getnilinstances" then
                                -- A nil-parent Actor / Model can own still-accessible scripts.
                                local class = F.safeClassName(object)
                                if class == "Actor" or class == "Model" or class == "Folder"
                                    or class == "Tool" or class == "ScreenGui" then
                                    F.discoverDetachedSubtree(object, name .. ":subtree", false)
                                end
                            end
                        end
                        if visited % 256 == 0 then task.wait() end
                    end
                else
                    stat.Errors = stat.Errors + 1
                    if stat.Errors == 1 then
                        F.recordWarning("ScriptDiscovery:" .. name, nil,
                            F.sanitizeString(success and "API returned an invalid collection" or objects))
                    end
                end
            end
        end
    end)
    discovery.Scanning = false
    if not ok then F.recordWarning("ScriptDiscovery:" .. tostring(phase), nil, failure) end
end

function F.startScriptDiscovery()
    if not (SELECTION.Scripts or SELECTION.LocalSources or SELECTION.ModuleSources
        or SELECTION.InteractionResearch) then return end
    local discovery = F.scriptDiscovery
    discovery.Active = true
    local function observe(object, label)
        if not discovery.Active then return end
        local className = F.safeClassName(object)
        if SCRIPT_BUCKETS[className] then
            F.discoverScript(object, label, true)
        elseif className == "Actor" then
            F.discoverDetachedSubtree(object,
                label == "BeforeRemoval" and "BeforeActorRemoval" or "ActorAdded", true)
        end
    end
    for _, signal in ipairs({
        { "DescendantAdded", "DynamicAdded" },
        { "DescendantRemoving", "BeforeRemoval" }
    }) do
        local ok, connection = pcall(function()
            return game[signal[1]]:Connect(function(object)
                observe(object, signal[2])
            end)
        end)
        if ok and connection then
            discovery.Connections[#discovery.Connections + 1] = connection
        else
            F.recordWarning("ScriptDiscoveryEvent", nil, connection)
        end
    end
    task.spawn(function()
        while discovery.Active do
            F.scanScriptProviders("Periodic")
            task.wait(4)
        end
    end)
end

function F.stopScriptDiscovery()
    local discovery = F.scriptDiscovery
    if not discovery.Active then return end
    local deadline = os.clock() + 6
    while discovery.Scanning and os.clock() < deadline do task.wait(0.05) end
    if not discovery.Scanning then F.scanScriptProviders("Final") end
    discovery.Active = false
    F.disconnectConnections(discovery.Connections)
end

function F.exportActorContexts()
    local output = {}
    for _, actor in ipairs(F.scriptDiscovery.ActorContexts) do
        output[#output + 1] = {
            Id = actor.Id, Name = actor.Name, Path = actor.Path,
            ScriptIds = actor.ScriptIds,
            Note = "Actor execution context; separate VM inspection depends on executor support"
        }
    end
    return output
end



F.avatarInspection = {
    Active = false, Records = {}, LastSignatures = {}, LastSavedAt = 0,
    Connections = {}, WatchedPlayers = {}, Descriptions = setmetatable({}, { __mode = "k" }),
    CapturedPlayerIds = {}, UniquePlayers = 0, Errors = {}, Skipped = 0,
    StartedAt = nil, MaxRecords = 480, MaxAccessories = 48
}

F.AVATAR_DESCRIPTION_PROPERTIES = {
    "RightLeg", "LeftLeg", "RightArm", "LeftArm", "Torso", "Head", "Face",
    "Shirt", "Pants", "GraphicTShirt", "HairAccessory", "HatAccessory",
    "FaceAccessory", "NeckAccessory", "ShouldersAccessory", "FrontAccessory",
    "BackAccessory", "WaistAccessory", "EyebrowAccessory", "EyelashAccessory",
    "HeightScale", "WidthScale", "DepthScale", "HeadScale", "BodyTypeScale",
    "ProportionScale", "RightLegColor", "LeftLegColor", "LeftArmColor",
    "RightArmColor", "HeadColor", "TorsoColor", "IdleAnimation",
    "WalkAnimation", "RunAnimation", "JumpAnimation", "FallAnimation",
    "ClimbAnimation", "SwimAnimation", "MoodAnimation"
}
F.AVATAR_PART_PROPERTIES = {
    "Size", "MeshSize", "MeshId", "TextureID", "Color", "Transparency",
    "Material", "Reflectance", "CastShadow", "CFrame", "PivotOffset", "LocalTransparencyModifier"
}
F.AVATAR_JOINT_CLASSES = {
    Motor6D = true, AnimationConstraint = true, Weld = true, ManualWeld = true,
    WeldConstraint = true, RigidConstraint = true
}

function F.avatarRead(object, property)
    if not object then return nil end
    local ok, value = pcall(function() return object[property] end)
    if not ok or value == nil then return nil end
    local typ = typeof(value)
    if typ == "Instance" then
        local fullPathOk, fullPath = pcall(function() return value:GetFullName() end)
        return {
            Name = F.safeName(value), ClassName = F.safeClassName(value),
            Path = fullPathOk and F.sanitizeString(fullPath) or nil
        }
    end
    local converted, result = pcall(serializeValue, value, {
        seen = {}, depth = 0, noAssignInstanceId = true
    })
    return converted and result or F.sanitizeString(tostring(value))
end

function F.avatarProps(object, keys)
    local result = {}
    for _, key in ipairs(keys) do
        local value = F.avatarRead(object, key)
        if value ~= nil then result[key] = value end
    end
    return result
end

function F.avatarChildNames(parent, classFilter, limit)
    local result = {}
    local ok, children = pcall(function() return parent:GetChildren() end)
    if not ok then return result end
    for _, child in ipairs(children) do
        if not classFilter or classFilter[F.safeClassName(child)] then
            local info = {
                Name = F.safeName(child), ClassName = F.safeClassName(child)
            }
            if child:IsA("Attachment") then
                info.Properties = F.avatarProps(child, { "CFrame", "Position", "Orientation", "Axis", "SecondaryAxis" })
            elseif child:IsA("SpecialMesh") then
                info.Properties = F.avatarProps(child, { "MeshId", "TextureId", "Scale", "Offset", "MeshType" })
            elseif child:IsA("Vector3Value") then
                info.Properties = F.avatarProps(child, { "Value" })
            elseif child:IsA("SurfaceAppearance") then
                info.Properties = F.avatarProps(child, { "ColorMap", "NormalMap", "MetalnessMap", "RoughnessMap" })
            elseif child:IsA("WrapLayer") then
                info.Properties = F.avatarProps(child, { "ReferenceMeshId", "CageMeshId", "Order", "Puffiness", "AutoSkin" })
            elseif child:IsA("WrapTarget") then
                info.Properties = F.avatarProps(child, { "CageMeshId", "Stiffness" })
            end
            result[#result + 1] = info
            if #result >= limit then break end
        end
    end
    return result
end

function F.avatarGetDescription(humanoid, character)
    local cache = F.avatarInspection.Descriptions[character]
    if cache and os.clock() - cache.At < 15 then
        return cache.Properties, cache.Accessories, cache.Error
    end
    local ok, description = pcall(function() return humanoid:GetAppliedDescription() end)
    local result, accessories, err = nil, nil, nil
    if ok and description then
        result = F.avatarProps(description, F.AVATAR_DESCRIPTION_PROPERTIES)
        local accOk, acc = pcall(function() return description:GetAccessories(true) end)
        if accOk and type(acc) == "table" then
            accessories = {}
            for i, value in ipairs(acc) do
                if i > 80 then break end
                accessories[#accessories + 1] = {
                    AssetId = value.AssetId, AccessoryType = tostring(value.AccessoryType),
                    IsLayered = value.IsLayered, Order = value.Order, Puffiness = value.Puffiness
                }
            end
        end
    else
        err = F.sanitizeString(tostring(description))
    end
    F.avatarInspection.Descriptions[character] = {
        At = os.clock(), Properties = result, Accessories = accessories, Error = err
    }
    return result, accessories, err
end

function F.avatarCapturePlayer(player, reason, force)
    if not F.avatarInspection.Active or (F.Capture39 and F.Capture39.deadline and os.clock()>=F.Capture39.deadline) then return end
    local ok, err = pcall(function()
        local character = player.Character
        local record = {
            TimeSeconds = math.floor((os.clock() - F.avatarInspection.StartedAt) * 100) / 100,
            Reason = reason, Name = F.safeName(player), UserId = player.UserId,
            DisplayName = F.avatarRead(player, "DisplayName"),
            HasCharacter = character ~= nil, RigType = nil,
            Description = nil, DescriptionAccessories = nil,
            BodyParts = {}, BodyJoints = {}, LegParts = {}, LegJoints = {}, Accessories = {}, ScaleValues = {}, RigHierarchy = nil, AppearanceDiscrepancies = {}
        }
        if character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                record.RigType = F.avatarRead(humanoid, "RigType")
                record.Description, record.DescriptionAccessories, record.DescriptionError =
                    F.avatarGetDescription(humanoid, character)
                record.Humanoid = F.avatarProps(humanoid, { "HipHeight", "AutoRotate" })
                F.V38.trackAssets(player, record.Description, "AvatarDescription")
                for _, scaleName in ipairs({
                    "BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale",
                    "BodyTypeScale", "BodyProportionScale"
                }) do
                    local scale = humanoid:FindFirstChild(scaleName)
                    if scale and scale:IsA("NumberValue") then
                        record.ScaleValues[scaleName] = F.avatarRead(scale, "Value")
                    end
                end
            else
                record.DescriptionError = "Humanoid missing at capture"
            end

            local legParts, bodyParts = {}, {}
            local rigRoot = character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart
            record.RootPart = rigRoot and F.safeFullName(rigRoot) or nil
            local descendantsOk, descendants = pcall(function() return character:GetDescendants() end)
            if descendantsOk then
                for _, part in ipairs(descendants) do
                    if F.safeIsA(part, "BasePart")
                        and not part:FindFirstAncestorOfClass("Accessory")
                        and not part:FindFirstAncestorOfClass("Tool") then
                        if #record.BodyParts >= 180 then
                            record.BodyPartsOmitted = (record.BodyPartsOmitted or 0) + 1
                        else
                            bodyParts[part] = true
                            local name = F.safeName(part)
                            local lowerName = string.lower(name)
                            local isLeg = lowerName:find("leg", 1, true) ~= nil
                                or lowerName:find("foot", 1, true) ~= nil
                            if isLeg then legParts[part] = true end
                            local fields = F.avatarProps(part, F.AVATAR_PART_PROPERTIES)
                            F.V38.trackAssets(part, fields, "AvatarBody")
                            local extra = F.avatarChildNames(part, {
                                Attachment = true, SpecialMesh = true, Vector3Value = true,
                                SurfaceAppearance = true, WrapLayer = true, WrapTarget = true
                            }, 30)
                            local item = {
                                Name = name, Path = F.safeFullName(part), ClassName = part.ClassName,
                                Properties = fields, Children = extra,
                                RelativeToRoot = rigRoot and F.V38.relativeFrame(rigRoot, part) or nil,
                                OriginalSize = (part:FindFirstChild("OriginalSize") and
                                    F.avatarRead(part:FindFirstChild("OriginalSize"), "Value")) or nil
                            }
                            record.BodyParts[#record.BodyParts + 1] = item
                            if isLeg then record.LegParts[#record.LegParts + 1] = item end
                        end
                    end
                end
            end
            if descendantsOk then
                for _, item in ipairs(descendants) do
                    local class = F.safeClassName(item)
                    if F.AVATAR_JOINT_CLASSES[class] then
                        local part0Ok, part0 = pcall(function() return item.Part0 end)
                        local part1Ok, part1 = pcall(function() return item.Part1 end)
                        local a0Ok, a0 = pcall(function() return item.Attachment0 end)
                        local a1Ok, a1 = pcall(function() return item.Attachment1 end)
                        local relevant = (part0Ok and bodyParts[part0]) or (part1Ok and bodyParts[part1])
                        if not relevant then
                            if a0Ok and a0 and bodyParts[a0.Parent] then relevant = true end
                            if a1Ok and a1 and bodyParts[a1.Parent] then relevant = true end
                        end
                        if relevant and #record.BodyJoints < 100 then
                            local joint = F.V38.captureJoint(item, character)
                            record.BodyJoints[#record.BodyJoints + 1] = joint
                            if (part0Ok and legParts[part0]) or (part1Ok and legParts[part1])
                                or (a0Ok and a0 and legParts[a0.Parent])
                                or (a1Ok and a1 and legParts[a1.Parent]) then
                                record.LegJoints[#record.LegJoints + 1] = joint
                            end
                        end
                    elseif class == "Accessory" and #record.Accessories < F.avatarInspection.MaxAccessories then
                        local handle = item:FindFirstChild("Handle")
                        local handleInfo = nil
                        if handle and handle:IsA("BasePart") then
                            handleInfo = {
                                ClassName = handle.ClassName,
                                Properties = F.avatarProps(handle, F.AVATAR_PART_PROPERTIES),
                                Children = F.avatarChildNames(handle, {
                                    SpecialMesh = true, Attachment = true, SurfaceAppearance = true
                                }, 12)
                            }
                        end
                        local accessoryInfo = F.V38.captureAccessory(item, handle, character)
                        accessoryInfo.Handle = handleInfo
                        if handleInfo then F.V38.trackAssets(handle, handleInfo.Properties, "AvatarAccessory") end
                        record.Accessories[#record.Accessories + 1] = accessoryInfo
                    end
                end
            end
        end

        table.sort(record.BodyParts, function(a, b) return a.Name < b.Name end)
        table.sort(record.BodyJoints, function(a, b) return a.Name < b.Name end)
        table.sort(record.LegParts, function(a, b) return a.Name < b.Name end)
        table.sort(record.LegJoints, function(a, b) return a.Name < b.Name end)
        table.sort(record.Accessories, function(a, b) return a.Name < b.Name end)
        record.RigHierarchy = F.V38.buildRigHierarchy(record)
        record.AppearanceDiscrepancies, record.AssetIdentityComparisons = F.V38.compareAppearance(record)
        local signatureData = {
            HasCharacter = record.HasCharacter, RigType = record.RigType,
            Description = record.Description, DescriptionAccessories = record.DescriptionAccessories,
            ScaleValues = record.ScaleValues, Accessories = {}, BodyParts = {}, JointConfiguration = {}
        }
        for _, part in ipairs(record.BodyParts) do
            signatureData.BodyParts[#signatureData.BodyParts + 1] = {
                Name = part.Name, ClassName = part.ClassName,
                MeshId = part.Properties.MeshId, TextureID = part.Properties.TextureID,
                Size = part.Properties.Size, MeshSize = part.Properties.MeshSize,
                OriginalSize = part.OriginalSize, Children = part.Children
            }
        end
        for _, joint in ipairs(record.BodyJoints) do
            signatureData.JointConfiguration[#signatureData.JointConfiguration + 1] = {
                Name = joint.Name, ClassName = joint.ClassName, Part0 = joint.Properties.Part0,
                Part1 = joint.Properties.Part1, C0 = joint.QuantizedC0, C1 = joint.QuantizedC1,
                Enabled = joint.Properties.Enabled
            }
        end
        for _, accessory in ipairs(record.Accessories) do
            signatureData.Accessories[#signatureData.Accessories + 1] = {
                Name = accessory.Name,
                AccessoryType = accessory.AccessoryType,
                MeshId = accessory.Handle and accessory.Handle.Properties.MeshId,
                TextureID = accessory.Handle and accessory.Handle.Properties.TextureID
            }
        end
        local sigOk, signature = pcall(function() return HttpService:JSONEncode(signatureData) end)
        signature = sigOk and signature or tostring(character)
        local previous = F.avatarInspection.LastSignatures[player.UserId]
        if previous and previous.SignatureData then
            record.JointChanges = F.V38.diffJoints(previous.SignatureData.JointConfiguration, signatureData.JointConfiguration)
        end
        local changed = not previous or previous.Character ~= character or previous.Signature ~= signature
        local checkpoint = not previous or os.clock() - previous.At >= 30
        if not changed and not checkpoint and not force then return end
        F.avatarInspection.LastSignatures[player.UserId] = {
            At = os.clock(), Character = character, Signature = signature, SignatureData = signatureData
        }
        if #F.avatarInspection.Records >= F.avatarInspection.MaxRecords then
            F.avatarInspection.Skipped = F.avatarInspection.Skipped + 1
            return
        end
        record.Changed = changed
        F.avatarInspection.Records[#F.avatarInspection.Records + 1] = record
        if not F.avatarInspection.CapturedPlayerIds[player.UserId] then
            F.avatarInspection.CapturedPlayerIds[player.UserId] = true
            F.avatarInspection.UniquePlayers = F.avatarInspection.UniquePlayers + 1
        end
    end)
    if not ok then
        if #F.avatarInspection.Errors < 45 then
            F.avatarInspection.Errors[#F.avatarInspection.Errors + 1] =
                { Player = F.safeName(player), Error = F.sanitizeString(tostring(err)) }
        end
    end
end

function F.avatarInspectionDocument()
    return {
        Schema = "Averyn.AvatarInspection", Version = 2, DumpId = currentDumpId,
        GeneratedAtUnix = os.time(), GameId = game.GameId, PlaceId = game.PlaceId,
        JobId = tostring(game.JobId), ReadOnly = true,
        Notes = {
            "RightLeg / LeftLeg in Description are body part asset IDs, not bundle IDs.",
            "MeshId and TextureID identify rendered meshes when client security permits reads.",
            "A player must have a streamed-in character for physical MeshPart measurements.",
            "This does not contain downloadable mesh binary geometry."
        },
        UniquePlayers = F.avatarInspection.UniquePlayers, Total = #F.avatarInspection.Records,
        Skipped = F.avatarInspection.Skipped, Errors = F.avatarInspection.Errors,
        Records = F.avatarInspection.Records
    }
end

function F.avatarWriteProgress(force)
    if not SELECTION.AvatarInspection then return end
    if not force and os.clock() - F.avatarInspection.LastSavedAt < 12 then return end
    F.avatarInspection.LastSavedAt = os.clock()
    local ok, encoded = pcall(function()
        return HttpService:JSONEncode(F.avatarInspectionDocument())
    end)
    if ok then F.writeSafe(AVATAR_INSPECTION_FILE, encoded) end
end

function F.avatarWatchPlayer(player)
    if F.avatarInspection.WatchedPlayers[player] then return end
    F.avatarInspection.WatchedPlayers[player] = true
    F.avatarInspection.Connections[#F.avatarInspection.Connections + 1] =
        player.CharacterAdded:Connect(function()
            task.delay(1, function() F.avatarCapturePlayer(player, "CharacterAdded", true) end)
            task.delay(4, function() F.avatarCapturePlayer(player, "CharacterReady", false) end)
        end)
    local appearanceOk, appearanceConnection = pcall(function()
        return player.CharacterAppearanceLoaded:Connect(function()
            local character = player.Character
            if character then F.avatarInspection.Descriptions[character] = nil end
            task.defer(function() F.avatarCapturePlayer(player, "AppearanceLoaded", true) end)
        end)
    end)
    if appearanceOk then
        F.avatarInspection.Connections[#F.avatarInspection.Connections + 1] = appearanceConnection
    end
    F.avatarCapturePlayer(player, "Initial", true)
end

function F.startAvatarInspection()
    if F.avatarInspection.Active then return end
    F.avatarInspection.Active = true
    F.avatarInspection.StartedAt = os.clock()
    for _, player in ipairs(Players:GetPlayers()) do
        F.avatarWatchPlayer(player)
    end
    F.avatarInspection.Connections[#F.avatarInspection.Connections + 1] =
        Players.PlayerAdded:Connect(F.avatarWatchPlayer)
    task.spawn(function()
        while F.avatarInspection.Active do
            task.wait(3)
            if not F.avatarInspection.Active then break end
            for _, player in ipairs(Players:GetPlayers()) do
                F.avatarWatchPlayer(player)
                F.avatarCapturePlayer(player, "Periodic", false)
            end
            F.avatarWriteProgress(false)
        end
    end)
    F.avatarWriteProgress(true)
    F.log("Avatar inspection v3.8 enabled | full body, joints, wraps, accessories, pose")
end

function F.finishAvatarInspection()
    if not F.avatarInspection.Active then return end
    F.avatarInspection.Active = false
    -- Preserve the last observed snapshot rather than sampling after the runtime deadline.
    for _, connection in ipairs(F.avatarInspection.Connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(F.avatarInspection.Connections)
    F.avatarWriteProgress(true)
end

F.V38 = {
    SchemaVersion = 4.0,
    Events = {}, EventOmitted = 0, Connections = {},
    Observed = setmetatable({}, { __mode = "k" }), ObservedCount = 0,
    TagWatch = {}, TagEventCount = 0,
    AssetIndex = {}, AssetList = {}, AssetOmitted = 0,
    DependencyEdges = {}, DependencyOmitted = 0,
    RemoteStats = {}, RecentInputs = {}, RecentRemotes = {}, RecentEffects = {},
    SampledCamera = nil, LastCameraSample = 0,
    PlayerCharacters = setmetatable({}, { __mode = "k" }),
    CharacterSnapshots = {}, CharacterDeaths = {},
    BaselinePose = setmetatable({}, { __mode = "k" }),
    ToolSnapshots = {}, ToolOmitted = 0,
    ListenerMarkers = 0,
    CallbacksWrapped = setmetatable({}, { __mode = "k" }),
    CallbackCoverage = { NamecallHook = false, DirectCalls = "NotIntercepted", CallbackWrappingOptIn = false },
    Missing = {}, MissingCounts = {},
    Coverage = { TrackedObjects = 0, ObserversOmitted = 0, EventRecordsOmitted = 0, UnknownUnreplicatedObjects = true },
    MaxTrackedPlayerCharacters = 150
}

function F.V38.digest(value)
    if type(value) == "string" then return F.comparisonDigest(value) end
    local ok, encoded = pcall(function() return HttpService:JSONEncode(value) end)
    if ok and type(encoded) == "string" then return F.comparisonDigest(encoded) end
    return F.comparisonDigest(F.sanitizeString(tostring(value)))
end

function F.V38.addEvent(kind, object, details)
    if not runtimeTraceActive or (F.Capture39 and F.Capture39.deadline and os.clock()>=F.Capture39.deadline) then return end
    local r = F.V38
    local row = {
        Time = os.clock() - runtimeStartedAt, Kind = kind,
        Object = object and F.safeFullName(object) or nil,
        ClassName = object and F.safeClassName(object) or nil,
        Details = details
    }
    local category=kind:match("^Animation") and "animation" or kind:match("^Sound") and "sound" or kind:match("^Physics") and "physics" or kind:match("^Visual") and "visual" or kind:match("^Tool") and "tool" or kind:match("^Player") and "player" or kind:match("^Callback") and "callback" or "other"
    r.EventTotal=(r.EventTotal or 0)+1
    r.EventCategories=r.EventCategories or {}; local bucket=r.EventCategories[category] or {}; r.EventCategories[category]=bucket; bucket[#bucket+1]=row
    if #bucket>1500 then table.remove(bucket,1) end
    if F.Capture39 and F.Capture39.active then F.Capture39.emit("v38_"..category,row) end
    if kind == "SoundPlayed" or kind == "ParticleEnabled" or kind == "ParticleEmitted"
        or kind == "BeamEnabled" or kind == "TrailEnabled" or kind == "VisualCreated" then
        r.RecentEffects[#r.RecentEffects + 1] = row
        if #r.RecentEffects > 150 then table.remove(r.RecentEffects, 1) end
        F.V38.trackEffectCorrelation(row)
    end
    -- Capture archive already stores V38 records; do not duplicate them in recovery.
end

function F.V38.connect(signal, callback, owner)
    if not signal then return false end
    local ok, connection = pcall(function() return signal:Connect(callback) end)
    if ok and connection then
        local r=F.V38
        if owner then r.OwnedConnections=r.OwnedConnections or {}; local owned=r.OwnedConnections[owner] or {}; r.OwnedConnections[owner]=owned; owned[#owned+1]=connection else r.Connections[#r.Connections+1]=connection end
        return true
    end
    return false
end

function F.V38.signal(object, eventName, callback)
    local ok, signal = pcall(function() return object[eventName] end)
    return ok and F.V38.connect(signal, callback, object) or false
end

function F.V38.propertySignal(object, key, callback)
    local ok, signal = pcall(function() return object:GetPropertyChangedSignal(key) end)
    return ok and F.V38.connect(signal, callback, object) or false
end

function F.V38.relativeFrame(root, part)
    local ok, value = pcall(function() return root.CFrame:ToObjectSpace(part.CFrame) end)
    if not ok then return nil end
    local components = { value:GetComponents() }
    for i = 1, #components do components[i] = math.floor(components[i] * 1000 + 0.5) / 1000 end
    return components
end

function F.V38.frameKey(value)
    if typeof(value) ~= "CFrame" then return nil end
    local raw = { value:GetComponents() }
    local out = {}
    for i, n in ipairs(raw) do out[i] = (n >= 0 and math.floor(n * 100 + 0.5) or math.ceil(n * 100 - 0.5)) / 100 end
    return out
end

function F.V38.captureJoint(joint, character)
    local props = F.avatarProps(joint, {
        "Part0", "Part1", "Attachment0", "Attachment1", "C0", "C1", "Enabled", "Transform", "Active"
    })
    local row = {
        Name = F.safeName(joint), Path = F.safeFullName(joint), ClassName = F.safeClassName(joint),
        Properties = props
    }
    local ok0, c0 = pcall(function() return joint.C0 end)
    local ok1, c1 = pcall(function() return joint.C1 end)
    if ok0 then row.QuantizedC0 = F.V38.frameKey(c0) end
    if ok1 then row.QuantizedC1 = F.V38.frameKey(c1) end
    if row.ClassName == "Motor6D" then
        local ok, transform = pcall(function() return joint.Transform end)
        if ok and typeof(transform) == "CFrame" then
            local position = transform.Position.Magnitude
            local axis, angle = transform:ToAxisAngle()
            if position >= CONFIG.V38PoseTranslationTolerance
                or math.abs(angle) >= CONFIG.V38PoseRotationTolerance then
                row.PoseDifferenceFromRest = {
                    TranslationStuds = math.floor(position * 1000 + 0.5) / 1000,
                    RotationRadians = math.floor(math.abs(angle) * 1000 + 0.5) / 1000,
                    Observation = "May be normal animation; not an avatar mismatch"
                }
            end
            if not F.V38.BaselinePose[joint] then
                F.V38.BaselinePose[joint] = F.V38.frameKey(transform)
            end
            row.FirstObservedTransform = F.V38.BaselinePose[joint]
        end
    end
    return row
end

function F.V38.diffJoints(previous, current)
    local old = {}
    for _, joint in ipairs(previous or {}) do old[tostring(joint.Path or joint.Name) .. "|" .. tostring(joint.ClassName)] = joint end
    local changes = {}
    for _, joint in ipairs(current or {}) do
        local key = tostring(joint.Path or joint.Name) .. "|" .. tostring(joint.ClassName)
        local prior = old[key]
        if prior then
            local before = F.V38.digest(prior)
            local after = F.V38.digest(joint)
            if before ~= after then
                changes[#changes + 1] = { Joint = key, Before = prior, After = joint }
            end
            old[key] = nil
        else
            changes[#changes + 1] = { Joint = key, Change = "Added" }
        end
        if #changes >= 60 then break end
    end
    for key in pairs(old) do
        if #changes >= 60 then break end
        changes[#changes + 1] = { Joint = key, Change = "Removed" }
    end
    return changes
end

function F.V38.captureAccessory(accessory, handle, character)
    local row = {
        Name = F.safeName(accessory), Path = F.safeFullName(accessory),
        AccessoryType = F.avatarRead(accessory, "AccessoryType"),
        AttachmentPoint = F.avatarRead(accessory, "AttachmentPoint"),
        Welds = {}, Attachments = {}, Wraps = {}, LinkedBodyParts = {}, LinkingMethod = nil
    }
    local found = {}
    local descendantsOk, descendants = pcall(function() return accessory:GetDescendants() end)
    if not descendantsOk then return row end
    local bodyAttachments = {}
    for _, body in ipairs(character:GetChildren()) do
        if body:IsA("BasePart") then
            for _, attachment in ipairs(body:GetChildren()) do
                if attachment:IsA("Attachment") then
                    local name = F.safeName(attachment)
                    bodyAttachments[name] = bodyAttachments[name] or {}
                    bodyAttachments[name][#bodyAttachments[name] + 1] = body
                end
            end
        end
    end
    for _, item in ipairs(descendants) do
        local class = F.safeClassName(item)
        if F.AVATAR_JOINT_CLASSES[class] and #row.Welds < 30 then
            local info = F.V38.captureJoint(item, character)
            row.Welds[#row.Welds + 1] = info
            for _, field in ipairs({ "Part0", "Part1", "Attachment0", "Attachment1" }) do
                local ok, ref = pcall(function() return item[field] end)
                if ok and typeof(ref) == "Instance" then
                    local bodyPart = ref:IsA("Attachment") and ref.Parent or ref
                    if bodyPart and bodyPart.Parent == character and not found[bodyPart] then
                        found[bodyPart] = true
                        row.LinkedBodyParts[#row.LinkedBodyParts + 1] = F.safeName(bodyPart)
                        row.LinkingMethod = "JointReference"
                    end
                end
            end
        elseif class == "Attachment" and #row.Attachments < 30 then
            local attachmentName = F.safeName(item)
            row.Attachments[#row.Attachments + 1] = {
                Name = attachmentName, Path = F.safeFullName(item),
                Properties = F.avatarProps(item, { "CFrame", "Position", "Orientation", "Axis", "SecondaryAxis" })
            }
            for _, body in ipairs(bodyAttachments[attachmentName] or {}) do
                if not found[body] then
                    found[body] = true
                    row.LinkedBodyParts[#row.LinkedBodyParts + 1] = F.safeName(body)
                    if not row.LinkingMethod then row.LinkingMethod = "MatchingAttachmentName (inferred)" end
                end
            end
        elseif (class == "WrapLayer" or class == "WrapTarget") and #row.Wraps < 24 then
            row.Wraps[#row.Wraps + 1] = {
                Name = F.safeName(item), ClassName = class,
                Properties = F.avatarProps(item, class == "WrapLayer"
                    and { "ReferenceMeshId", "CageMeshId", "Order", "Puffiness", "AutoSkin" }
                    or { "CageMeshId", "Stiffness" })
            }
        end
    end
    table.sort(row.LinkedBodyParts)
    return row
end

function F.V38.buildRigHierarchy(record)
    local result = {
        RigType = record.RigType, Parts = {}, Joints = record.BodyJoints,
        Accessories = {}, RootPart = record.RootPart,
        PoseExplanation = "PoseDifferenceFromRest is an observation, not evidence of tampering"
    }
    for _, part in ipairs(record.BodyParts) do
        result.Parts[#result.Parts + 1] = {
            Name = part.Name, Path = part.Path, ClassName = part.ClassName,
            Properties = part.Properties, RelativeToRoot = part.RelativeToRoot,
            AttachmentsAndWraps = part.Children, OriginalSize = part.OriginalSize
        }
    end
    for _, accessory in ipairs(record.Accessories) do
        result.Accessories[#result.Accessories + 1] = {
            Name = accessory.Name, Path = accessory.Path,
            LinkedBodyParts = accessory.LinkedBodyParts, LinkingMethod = accessory.LinkingMethod,
            Attachments = accessory.Attachments, Welds = accessory.Welds, Wraps = accessory.Wraps,
            Handle = accessory.Handle
        }
    end
    return result
end

function F.V38.compareAppearance(record)
    local result, comparisons = {}, {}
    local descriptions = record.Description or {}
    local bodyAssetKeys = {
        Head = "Head", Torso = "Torso", UpperTorso = "Torso", LowerTorso = "Torso",
        ["Left Arm"] = "LeftArm", ["Right Arm"] = "RightArm",
        LeftUpperArm = "LeftArm", LeftLowerArm = "LeftArm", LeftHand = "LeftArm",
        RightUpperArm = "RightArm", RightLowerArm = "RightArm", RightHand = "RightArm",
        ["Left Leg"] = "LeftLeg", ["Right Leg"] = "RightLeg",
        LeftUpperLeg = "LeftLeg", LeftLowerLeg = "LeftLeg", LeftFoot = "LeftLeg",
        RightUpperLeg = "RightLeg", RightLowerLeg = "RightLeg", RightFoot = "RightLeg"
    }
    local pairsOfColors = {
        Head = "HeadColor", Torso = "TorsoColor", UpperTorso = "TorsoColor",
        LowerTorso = "TorsoColor", ["Left Arm"] = "LeftArmColor", ["Right Arm"] = "RightArmColor",
        ["Left Leg"] = "LeftLegColor", ["Right Leg"] = "RightLegColor",
        LeftUpperArm = "LeftArmColor", RightUpperArm = "RightArmColor",
        LeftUpperLeg = "LeftLegColor", RightUpperLeg = "RightLegColor"
    }
    for _, part in ipairs(record.BodyParts) do
        local key = pairsOfColors[part.Name]
        local expected = key and descriptions[key]
        local actual = part.Properties.Color
        if type(actual) == "table" and type(expected) == "table"
            and expected.__type == "Color3" and actual.__type == "Color3" then
            local distance = math.abs((actual.r or 0) - (expected.r or 0))
                + math.abs((actual.g or 0) - (expected.g or 0))
                + math.abs((actual.b or 0) - (expected.b or 0))
            if distance > 0.08 then
                result[#result + 1] = { BodyPart = part.Name, Property = "Color", Expected = expected,
                    Observed = actual, Reason = "Description and locally rendered color differ" }
            end
        end
        local bodyId = descriptions[bodyAssetKeys[part.Name]]
        if part.Properties.MeshId and tonumber(bodyId) and tonumber(bodyId) > 0 then
            comparisons[#comparisons + 1] = {
                BodyPart = part.Name, DescriptionAssetId = bodyId,
                RenderedMeshId = part.Properties.MeshId, TextureId = part.Properties.TextureID,
                Status = "Different asset identifier namespaces; cannot assert mismatch from ID comparison alone"
            }
        end
    end
    for name, descriptionKey in pairs({
        BodyHeightScale = "HeightScale", BodyWidthScale = "WidthScale", BodyDepthScale = "DepthScale",
        HeadScale = "HeadScale", BodyTypeScale = "BodyTypeScale", BodyProportionScale = "ProportionScale"
    }) do
        local actual = record.ScaleValues[name]
        local expected = descriptions[descriptionKey]
        if type(actual) == "number" and type(expected) == "number"
            and math.abs(actual - expected) > 0.03 then
            result[#result + 1] = { Property = name, Expected = expected, Observed = actual,
                Reason = "AppliedDescription and replicated humanoid scale value differ" }
        end
    end
    return result, comparisons
end

function F.V38.makeRigDocument()
    local byId = {}
    for _, row in ipairs(F.avatarInspection.Records) do
        if row.RigHierarchy then byId[tostring(row.UserId)] = {
            UserId = row.UserId, Name = row.Name, TimeSeconds = row.TimeSeconds,
            Hierarchy = row.RigHierarchy, JointChanges = row.JointChanges,
            AppearanceDiscrepancies = row.AppearanceDiscrepancies,
            AssetIdentityComparisons = row.AssetIdentityComparisons
        } end
    end
    local rigs = {}
    for _, row in pairs(byId) do rigs[#rigs + 1] = row end
    table.sort(rigs, function(a, b) return a.UserId < b.UserId end)
    return { Schema = "Averyn.RigHierarchy", Version = 1, DumpId = currentDumpId,
        TotalPlayers = #rigs, Note = "Best-effort client-replicated rig, not mesh binary data", Players = rigs }
end

F.V38.AssetFields = {
    Animation = {AnimationId=true}, Sound = {SoundId=true}, AudioPlayer = {AssetId=true,Asset=true},
    MeshPart = {MeshId=true,TextureID=true,TextureId=true}, SpecialMesh = {MeshId=true,TextureId=true},
    Decal = {Texture=true,ColorMap=true}, Texture = {Texture=true,ColorMap=true},
    ImageLabel = {Image=true}, ImageButton = {Image=true,HoverImage=true,PressedImage=true},
    VideoFrame = {Video=true}, ParticleEmitter = {Texture=true}, Beam = {Texture=true}, Trail = {Texture=true},
    Shirt = {ShirtTemplate=true}, Pants = {PantsTemplate=true}, ShirtGraphic = {Graphic=true},
    SurfaceAppearance = {ColorMap=true,NormalMap=true,MetalnessMap=true,RoughnessMap=true,EmissiveMask=true},
    MaterialVariant = {ColorMap=true,NormalMap=true,MetalnessMap=true,RoughnessMap=true},
    Sky = {SkyboxBk=true,SkyboxDn=true,SkyboxFt=true,SkyboxLf=true,SkyboxRt=true,SkyboxUp=true,SunTextureId=true,MoonTextureId=true},
    Lighting = {}, Workspace = {}, Camera = {}, Terrain = {},
    Atmosphere = {}, Clouds = {}, BloomEffect = {}, BlurEffect = {},
    ColorCorrectionEffect = {}, DepthOfFieldEffect = {}, SunRaysEffect = {},
    ColorGradingEffect = {}, ForceField = {},
    Tool = {TextureId=true}, ClickDetector = {CursorIcon=true}, ProximityPrompt = {Style=false},
    HumanoidDescription = {Head=true,Torso=true,LeftArm=true,RightArm=true,LeftLeg=true,RightLeg=true,Face=true,Shirt=true,Pants=true,GraphicTShirt=true,ClimbAnimation=true,FallAnimation=true,IdleAnimation=true,JumpAnimation=true,MoodAnimation=true,RunAnimation=true,SwimAnimation=true,WalkAnimation=true,BackAccessory=true,FaceAccessory=true,FrontAccessory=true,HairAccessory=true,HatAccessory=true,NeckAccessory=true,ShouldersAccessory=true,WaistAccessory=true}
}
function F.V38.trackAssets(object, properties, source)
    if type(properties) ~= "table" then return end
    local r = F.V38
    local className = source == "AvatarDescription" and "HumanoidDescription" or F.safeClassName(object)
    local fields = r.AssetFields[className]
    if not fields then return end
    local oid = F.assignInstanceId(object)
    for property, value in pairs(properties) do
        if fields[property] and (type(value)=="string" or type(value)=="number") then
            local raw=tostring(value); local ids={}
            local asset=raw:match("^rbxassetid://(%d+)$") or raw:match("[?&]id=(%d+)") or raw:match("^%s*(%d+)%s*$")
            if asset then ids[1]=asset elseif className=="HumanoidDescription" and property:match("Accessory$") and raw:match("^[%d,%s]+$") then for n in raw:gmatch("%d+") do ids[#ids+1]=n end end
            for _, assetId in ipairs(ids) do if tonumber(assetId)>0 then
                local entry=r.AssetIndex[assetId]
                if not entry then entry={Id=assetId,TotalReferences=0,Properties={},References={},ReferenceOmitted=0,_Seen={}}; r.AssetIndex[assetId]=entry; r.AssetList[#r.AssetList+1]=entry end
                local k=tostring(oid).."|"..property
                if not entry._Seen[k] then entry._Seen[k]=true; entry.TotalReferences+=1; entry.Properties[property]=(entry.Properties[property] or 0)+1; entry.References[#entry.References+1]={Id=oid,Path=F.safeFullName(object),ClassName=className,Property=property,Source=source} end
            end end
        end
    end
end

function F.V38.visualEvent(kind, object, details)
    F.V38.addEvent(kind, object, details)
end

function F.V38.watchMarker(track, marker, log)
    if type(marker) ~= "string" or #marker == 0 then return end
    local r = F.V38
    if not r.TrackMarkerNames then r.TrackMarkerNames = setmetatable({}, { __mode = "k" }) end
    local names = r.TrackMarkerNames[track]
    if not names then names = {} r.TrackMarkerNames[track] = names end
    if names[marker] then return end
    local ok, signal = pcall(function() return track:GetMarkerReachedSignal(marker) end)
    if ok and F.V38.connect(signal, function(value)
        log("AnimationMarkerReached", { Marker = marker, Value = F.sanitizeString(tostring(value)) })
    end, track) then
        names[marker] = true
        r.ListenerMarkers = r.ListenerMarkers + 1
    end
end

function F.V38.discoverAnimationMarkers(track, log)
    if not CONFIG.V38DiscoverAnimationMarkers then return end
    local r=F.V38
    local function capturing() return (runtimeTraceActive and r.Active) or (F.Capture39 and F.Capture39.active) end
    local ok,assetId=pcall(function() return track.Animation.AnimationId end)
    if not ok or type(assetId)~="string" or assetId=="" then return end
    r.MarkerLookupCache=r.MarkerLookupCache or {}; r.MarkerWaiters=r.MarkerWaiters or {}; r.MarkerQueue=r.MarkerQueue or {}
    local entry=r.MarkerLookupCache[assetId]
    if entry and entry.Status=="Complete" then for _,n in ipairs(entry.Names) do F.V38.watchMarker(track,n,log) end; return end
    local waiters=r.MarkerWaiters[assetId] or setmetatable({}, {__mode="k"}); r.MarkerWaiters[assetId]=waiters; waiters[track]=waiters[track] or log
    if entry and (entry.Status=="Pending" or entry.Status=="Loading" or (entry.Attempts or 0)>=3) then return end
    if not entry then entry={Attempts=0}; r.MarkerLookupCache[assetId]=entry end
    entry.Status="Pending"; r.MarkerQueue[#r.MarkerQueue+1]=assetId
    if r.MarkerWorker then return end
    r.MarkerWorker=true
    task.spawn(function()
        while capturing() do
            local active=r.MarkerLookupsActive or 0
            while active<CONFIG.V38MaxMarkerLookupConcurrent and #r.MarkerQueue>0 do
                local aid=table.remove(r.MarkerQueue,1); local item=r.MarkerLookupCache[aid]; item.Status="Loading"; item.Attempts+=1
                r.MarkerLookupsRequested=(r.MarkerLookupsRequested or 0)+1; r.MarkerLookupsActive=(r.MarkerLookupsActive or 0)+1; active+=1
                task.spawn(function()
                    local names,seen={},{}; local success,err=pcall(function()
                        local sequence=game:GetService("KeyframeSequenceProvider"):GetKeyframeSequenceAsync(aid)
                        local readOk,readErr=pcall(function() for _,frame in ipairs(sequence:GetKeyframes()) do for _,marker in ipairs(frame:GetMarkers()) do local n=marker.Name; if not seen[n] then seen[n]=true; names[#names+1]=n end end end end)
                        pcall(function() sequence:Destroy() end); if not readOk then error(readErr) end
                    end)
                    r.MarkerLookupsActive=math.max(0,(r.MarkerLookupsActive or 1)-1)
                    if not capturing() then item.Status="NotCompletedBeforeCaptureEnd"; return end
                    if success then item.Status="Complete"; item.Names=names; if capturing() then for t,callback in pairs(r.MarkerWaiters[aid] or {}) do if (r.Tracks and r.Tracks[t]) or (F.Capture39 and F.Capture39.tracks and F.Capture39.tracks[t]) then for _,n in ipairs(names) do F.V38.watchMarker(t,n,callback) end end end end; r.MarkerWaiters[aid]=nil
                    else item.Status="Failed"; item.Error=tostring(err); if capturing() and item.Attempts<3 then item.Status="Pending"; task.delay(2^item.Attempts,function() if capturing() then r.MarkerQueue[#r.MarkerQueue+1]=aid end end) else F.V38.markMissing("AnimationMarkerAssetUnavailable",aid); r.MarkerWaiters[aid]=nil end end
                end)
            end
            task.wait(0.1)
        end
        r.MarkerWorker=false
    end)
end

function F.V38.watchAnimationTrack(track, animator, alreadyPlaying)
    local r = F.V38
    if not r.Active or not track then return end
    if not r.Tracks then r.Tracks = setmetatable({}, { __mode = "k" }) end
    if r.Tracks[track] then return end
    r.Tracks[track] = true
    local function log(event, details)
        F.V38.addEvent(event, animator, {
            Track = F.avatarRead(track, "Name"), Animation = F.avatarRead(track, "Animation"),
            AnimationId = (function()
                local ok, id = pcall(function() return track.Animation.AnimationId end)
                return ok and id or nil
            end)(),
            Properties = F.avatarProps(track, { "TimePosition", "Priority", "Speed", "WeightCurrent", "WeightTarget" }),
            Details = details
        })
    end
    log(alreadyPlaying and "AnimationObservedPlaying" or "AnimationStarted", nil)
    F.V38.signal(track, "Stopped", function() log("AnimationStopped", nil) end)
    F.V38.signal(track, "Ended", function() log("AnimationEnded", nil); F.V38.releaseObserver(track) end)
    F.V38.signal(track, "DidLoop", function() log("AnimationLooped", nil) end)
    F.V38.signal(track, "KeyframeReached", function(name)
        log("AnimationKeyframeReached", { Keyframe = F.sanitizeString(tostring(name)) })
    end)
    F.V38.discoverAnimationMarkers(track, log)
end

function F.V38.watchAnimator(animator)
    F.V38.signal(animator, "AnimationPlayed", function(track)
        F.V38.watchAnimationTrack(track, animator)
    end)
    local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
    if ok and type(tracks) == "table" then
        for _, track in ipairs(tracks) do F.V38.watchAnimationTrack(track, animator, true) end
    end
end

function F.V38.watchVisual(object, className)
    if className == "Animation" then
        F.V38.propertySignal(object,"AnimationId",function() F.V38.visualEvent("AnimationIdChanged",object,F.avatarProps(object,{"AnimationId"})) end)
    elseif className == "Animator" then
        F.V38.watchAnimator(object)
    elseif className == "Sound" then
        for _, event in ipairs({ "Played", "Paused", "Resumed", "Stopped", "Ended", "DidLoop" }) do
            F.V38.signal(object, event, function()
                F.V38.visualEvent("Sound" .. event, object, F.avatarProps(object,
                    { "SoundId", "TimePosition", "Volume", "PlaybackSpeed", "Playing" }))
            end)
        end
        F.V38.propertySignal(object, "SoundId", function()
            F.V38.visualEvent("SoundIdChanged", object, { SoundId = F.avatarRead(object, "SoundId") })
        end)
    elseif className == "ParticleEmitter" then
        for _, prop in ipairs({ "Enabled", "Rate", "Texture", "Color", "Transparency", "Size", "Speed", "Lifetime", "TimeScale", "FlipbookLayout", "FlipbookMode", "FlipbookFramerate", "FlipbookStartRandom", "FlipbookBlendFrames", "FlipbookSizeX", "FlipbookSizeY", "LocalTransparencyModifier" }) do
            F.V38.propertySignal(object, prop, function()
                local value = F.avatarRead(object, prop)
                F.V38.visualEvent((prop == "Enabled" and value == true) and "ParticleEnabled"
                    or "ParticlePropertyChanged", object, { Property = prop, Value = value })
            end)
        end
        -- ParticleEmitter:Emit(count) has no passive event; do not falsely report emitted particles.
    elseif className == "Beam" or className == "Trail" then
        F.V38.propertySignal(object, "Enabled", function()
            local active = F.avatarRead(object, "Enabled")
            F.V38.visualEvent(className .. (active and "Enabled" or "Disabled"), object,
                { Enabled = active })
        end)
    end
    local visualFields = {
        BasePart = { "Color", "Material", "MaterialVariant", "Transparency", "Size" },
        MeshPart = { "MeshId", "TextureID" },
        SpecialMesh = { "MeshId", "TextureId", "Scale" },
        Decal = { "Texture", "Transparency" }, Texture = { "Texture", "Transparency" },
        SurfaceAppearance = { "ColorMap", "NormalMap", "MetalnessMap", "RoughnessMap" },
        MaterialVariant = { "ColorMap", "NormalMap", "MetalnessMap", "RoughnessMap", "BaseMaterial" },
        AudioPlayer = { "AssetId", "Playing", "Volume", "TimePosition" },
        Lighting = F.VISUAL_PROPERTIES.Lighting,
        Workspace = F.VISUAL_PROPERTIES.Workspace,
        Camera = F.VISUAL_PROPERTIES.Camera,
        Terrain = F.VISUAL_PROPERTIES.Terrain,
        Sky = F.VISUAL_PROPERTIES.Sky,
        Atmosphere = F.VISUAL_PROPERTIES.Atmosphere,
        Clouds = F.VISUAL_PROPERTIES.Clouds,
        BloomEffect = F.VISUAL_PROPERTIES.BloomEffect,
        BlurEffect = F.VISUAL_PROPERTIES.BlurEffect,
        ColorCorrectionEffect = F.VISUAL_PROPERTIES.ColorCorrectionEffect,
        DepthOfFieldEffect = F.VISUAL_PROPERTIES.DepthOfFieldEffect,
        SunRaysEffect = F.VISUAL_PROPERTIES.SunRaysEffect,
        ColorGradingEffect = F.VISUAL_PROPERTIES.ColorGradingEffect,
        ForceField = F.VISUAL_PROPERTIES.ForceField,
        VideoFrame = F.VISUAL_PROPERTIES.VideoFrame,
        PointLight = F.VISUAL_PROPERTIES.PointLight,
        SpotLight = F.VISUAL_PROPERTIES.SpotLight,
        SurfaceLight = F.VISUAL_PROPERTIES.SurfaceLight,
        Highlight = F.VISUAL_PROPERTIES.Highlight,
        Fire = F.VISUAL_PROPERTIES.Fire,
        Smoke = F.VISUAL_PROPERTIES.Smoke,
        Sparkles = F.VISUAL_PROPERTIES.Sparkles,
        Explosion = F.VISUAL_PROPERTIES.Explosion
    }
    local fields = visualFields[className]
    if not fields and F.safeIsA(object, "BasePart") then fields = visualFields.BasePart end
    local merged, seen = {}, {}
    if F.safeIsA(object, "BasePart") then
        for _, property in ipairs(visualFields.BasePart) do
            if not seen[property] then seen[property] = true merged[#merged + 1] = property end
        end
    end
    if fields then
        for _, property in ipairs(fields) do
            if not seen[property] then seen[property] = true merged[#merged + 1] = property end
        end
    end
    for _, property in ipairs(merged) do
        F.V38.propertySignal(object, property, function()
            F.V38.visualEvent("VisualPropertyChanged", object, {
                Property = property, Value = F.avatarRead(object, property)
            })
        end)
    end
end

function F.V38.toolAppearance(tool, phase)
    local items, truncated = {}, false
    local ok, descendants = pcall(function() return tool:GetDescendants() end)
    if not ok then return { Phase = phase, Error = "DescendantsInaccessible" } end
    for index, item in ipairs(descendants) do
        if index > 140 then truncated = true break end
        local class = F.safeClassName(item)
        if F.safeIsA(item, "BasePart") or class == "SpecialMesh" or class == "Decal"
            or class == "Texture" or class == "SurfaceAppearance" or class == "MaterialVariant" then
            items[#items + 1] = { Path = F.safeFullName(item), ClassName = class,
                Properties = F.avatarProps(item, {
                    "MeshId", "TextureID", "TextureId", "Texture", "Color", "Material",
                    "MaterialVariant", "Transparency", "Size", "ColorMap", "NormalMap", "MetalnessMap", "RoughnessMap"
                }) }
        end
    end
    return { Phase = phase, Time = os.clock() - runtimeStartedAt, Tool = F.safeFullName(tool),
        ToolProperties = F.avatarProps(tool, { "Grip", "GripForward", "GripRight", "GripUp",
            "GripPos", "RequiresHandle", "TextureId", "Enabled" }),
        Items = items, Truncated = truncated }
end

function F.V38.captureRigAndCameraState(tool, event)
    local camera = workspace.CurrentCamera
    local row = {
        Event = event, Camera = camera and F.avatarProps(camera,
            { "CFrame", "Focus", "CameraType", "CameraSubject", "FieldOfView" }) or nil,
        Tool = tool and F.safeFullName(tool) or nil, Parts = {}, Joints = {}, Tracks = {}
    }
    local character = LocalPlayer and LocalPlayer.Character
    if character then
        for _, part in ipairs(character:GetDescendants()) do
            if F.safeIsA(part, "BasePart") and #row.Parts < 60
                and not part:FindFirstAncestorOfClass("Accessory")
                and not part:FindFirstAncestorOfClass("Tool") then
                row.Parts[#row.Parts + 1] = {
                    Path = F.safeFullName(part), ClassName = F.safeClassName(part),
                    Properties = F.avatarProps(part, { "CFrame", "Size", "LocalTransparencyModifier" }) }
            elseif F.safeClassName(part) == "Motor6D" and #row.Joints < 70 then
                row.Joints[#row.Joints + 1] = F.V38.captureJoint(part, character)
            elseif F.safeClassName(part) == "Animator" then
                row.Tracks = F.getAnimatorPlaybackTracks(part) or {}
            end
        end
    end
    return row
end

function F.V38.watchTool(tool)
    if not LocalPlayer then return end
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    local character = LocalPlayer.Character
    if not ((backpack and F.safeIsDescendantOf(tool, backpack))
        or (character and F.safeIsDescendantOf(tool, character))) then return end
    local r = F.V38
    if not r.Tools then r.Tools = setmetatable({}, { __mode = "k" }) end
    if r.Tools[tool] then return end
    r.Tools[tool] = true
    local function snapshot(phase)
        if not runtimeTraceActive then return end
        if #r.ToolSnapshots >= 350 then r.ToolOmitted = r.ToolOmitted + 1 return end
        local record = F.V38.toolAppearance(tool, phase)
        record.CharacterRigAndCamera = F.V38.captureRigAndCameraState(tool, phase)
        r.ToolSnapshots[#r.ToolSnapshots + 1] = record
        F.V38.addEvent("Tool" .. phase, tool, { AppearanceSnapshot = #r.ToolSnapshots })
    end
    snapshot("Observed")
    F.V38.signal(tool, "Equipped", function()
        snapshot("Equipped")
        task.delay(0.12, function()
            if runtimeTraceActive then snapshot("EquippedSettled") end
        end)
    end)
    F.V38.signal(tool, "Unequipped", function() snapshot("Unequipped") end)
    F.V38.signal(tool, "Activated", function() snapshot("Activated") end)
    F.V38.signal(tool, "Deactivated", function() snapshot("Deactivated") end)
end

function F.V38.watchConstraint(object, className)
    local fields = {
        "Enabled", "Active", "Part0", "Part1", "Attachment0", "Attachment1",
        "C0", "C1", "LimitsEnabled", "TargetAngle", "AngularVelocity", "Length"
    }
    for _, property in ipairs(fields) do
        F.V38.propertySignal(object, property, function()
            F.V38.addEvent("PhysicsPropertyChanged", object,
                { Property = property, Value = F.avatarRead(object, property) })
        end)
    end
end

function F.V38.watchTags(tag)
    local r = F.V38
    if r.TagWatch[tag] then return end
    local count = 0
    for _ in pairs(r.TagWatch) do count = count + 1 end
    if count >= CONFIG.V38MaxTags then
        F.V38.markMissing("LimitReached", "TagWatcherCap")
        return
    end
    r.TagWatch[tag] = true
    for _, action in ipairs({ "Added", "Removed" }) do
        local ok, signal = pcall(function()
            return action == "Added" and CollectionService:GetInstanceAddedSignal(tag)
                or CollectionService:GetInstanceRemovedSignal(tag)
        end)
        if ok then
            F.V38.connect(signal, function(object)
                r.TagEventCount = r.TagEventCount + 1
                F.V38.addEvent("Tag" .. action, object, { Tag = tag })
            end)
        end
    end
end

function F.V38.observeInstance(object, className)
    local r = F.V38
    if not runtimeTraceActive or r.Observed[object] then return end
    className = className or F.safeClassName(object)
    local isVisual = (SELECTION.Visuals or className == "Animator" or className == "Animation") and (F.safeIsA(object, "BasePart")
        or className == "Animator" or className == "Animation" or className == "Sound" or className == "ParticleEmitter"
        or className == "Beam" or className == "Trail" or className == "AudioPlayer"
        or className == "MeshPart" or className == "Part" or className == "SpecialMesh"
        or className == "Decal" or className == "Texture" or className == "MaterialVariant"
        or className == "SurfaceAppearance" or F.VISUAL_RUNTIME_WATCH_CLASSES[className] == true)
    local isPhysics = SELECTION.Structure and PHYSICS_CLASSES[className]
        and className ~= "Attachment" and className ~= "Bone"
    local isTool = className == "Tool"
    local isBindable = (className == "BindableEvent"
        or className == "BindableFunction" or className == "RemoteFunction")
    if not isVisual and not isPhysics and not isTool and not isBindable then return end
    local critical = className == "Animator" or className == "Animation" or className == "Sound" or isTool
        or F.VISUAL_ENVIRONMENT_CLASSES[className] == true
        or className == "ParticleEmitter" or className == "Beam" or className == "Trail"
        or className == "Fire" or className == "Smoke" or className == "Sparkles" or className == "Explosion"
    r.CriticalObserved=r.CriticalObserved or 0
    if not critical and r.ObservedCount-r.CriticalObserved >= CONFIG.V38MaxObserved then
        r.Coverage.ObserversOmitted = r.Coverage.ObserversOmitted + 1
        return
    end
    local lowPriority=false
    local commonPart = F.safeIsA(object, "BasePart") and not isTool
    if commonPart then
        r.LowPriorityObserved = r.LowPriorityObserved or 0
        local parent = object.Parent
        local isEquipment = parent and (F.safeIsA(parent, "Tool") or F.safeIsA(parent, "Accessory"))
        local isCharacter = parent and F.safeIsA(parent, "Model")
            and parent:FindFirstChildOfClass("Humanoid") ~= nil
        if not isEquipment and not isCharacter then
            if r.LowPriorityObserved >= 500 then
                r.Coverage.ObserversOmitted = r.Coverage.ObserversOmitted + 1
                return
            end
            r.LowPriorityObserved = r.LowPriorityObserved + 1
            lowPriority=true
        end
    end
    r.Observed[object] = {LowPriority=lowPriority,Critical=critical}
    if critical then r.CriticalObserved+=1 end
    r.ObservedCount = r.ObservedCount + 1
    r.ObservedTotal=(r.ObservedTotal or 0)+1; r.PeakObserved=math.max(r.PeakObserved or 0,r.ObservedCount)
    if isVisual then F.V38.watchVisual(object, className) end
    if isPhysics then F.V38.watchConstraint(object, className) end
    if isTool then F.V38.watchTool(object) end
    if isBindable then F.V38.watchBindable(object, className) end
end

function F.V38.releaseObserver(object)
    local r=F.V38; local entry=r.Observed[object]
    if entry then r.Observed[object]=nil; r.ObservedCount=math.max(0,r.ObservedCount-1); if entry.LowPriority then r.LowPriorityObserved=math.max(0,(r.LowPriorityObserved or 0)-1) end; if entry.Critical then r.CriticalObserved=math.max(0,(r.CriticalObserved or 0)-1) end end
    if r.OwnedConnections and r.OwnedConnections[object] then for _,c in ipairs(r.OwnedConnections[object]) do pcall(function() c:Disconnect() end) end; r.OwnedConnections[object]=nil end
    if r.TrackMarkerNames and r.TrackMarkerNames[object] then for _ in pairs(r.TrackMarkerNames[object]) do r.ListenerMarkers=math.max(0,r.ListenerMarkers-1) end; r.TrackMarkerNames[object]=nil end
    if r.Tracks then r.Tracks[object]=nil end; if r.Tools then r.Tools[object]=nil end
    if r.CallbackCandidates then r.CallbackCandidates[object]=nil end
    local wrapped=r.CallbacksWrapped[object]; if wrapped then pcall(function() if object[wrapped.Property]==wrapped.Wrapper then object[wrapped.Property]=wrapped.Original end end); r.CallbacksWrapped[object]=nil end
end

function F.V38.markMissing(category, detail)
    local r = F.V38
    local key = tostring(category) .. "|" .. tostring(detail)
    r.MissingCounts[key] = (r.MissingCounts[key] or 0) + 1
    if not r.Missing[key] then
        local count = 0
        for _ in pairs(r.Missing) do count = count + 1 end
        if count < 120 then r.Missing[key] = true end
    end
end

function F.V38.inferValue(value, depth, seen)
    local kind = typeof(value)
    if kind == "buffer" then
        local size = nil
        if type(buffer) == "table" and type(buffer.len) == "function" then
            local ok, result = pcall(buffer.len, value)
            if ok then size = result end
        end
        return { Type = "buffer", Length = size }
    end
    if kind ~= "table" then
        return { Type = kind, InstanceClass = kind == "Instance" and F.safeClassName(value) or nil }
    end
    if seen[value] then return { Type = "table", Circular = true } end
    if depth >= CONFIG.V38MaxNestedDepth then return { Type = "table", DepthLimit = true } end
    seen[value] = true
    local entries, n, omitted = {}, 0, 0
    for key, child in pairs(value) do
        n = n + 1
        if n <= CONFIG.V38MaxNestedItems then
            entries[#entries + 1] = {
                KeyType = typeof(key), Key = F.sanitizeString(tostring(key)):sub(1, 80),
                Shape = F.V38.inferValue(child, depth + 1, seen)
            }
        else
            omitted = omitted + 1
        end
    end
    seen[value] = nil
    table.sort(entries, function(a, b)
        return a.KeyType == b.KeyType and a.Key < b.Key or a.KeyType < b.KeyType
    end)
    return { Type = "table", Size = n, Entries = entries, Omitted = omitted,
        Note = "Observed client-side schema; not a definitive remote contract" }
end

function F.V38.inferPacked(packed)
    local results = {}
    if type(packed) ~= "table" then return results end
    for index = 1, math.min(packed.n or #packed, 24) do
        local ok, shape = pcall(F.V38.inferValue, packed[index], 0, {})
        results[index] = ok and shape or { Type = typeof(packed[index]), AnalysisError = true }
    end
    return results
end

function F.V38.onRemoteRecord(record)
    local r = F.V38
    local key = tostring(record.Path) .. "|" .. tostring(record.Method) .. "|" .. tostring(record.Direction)
    local stats = r.RemoteStats[key]
    if not stats then
        r.RemoteStatsCount = r.RemoteStatsCount or 0
        if r.RemoteStatsCount >= 5000 then
            r.RemoteStatsOmitted = (r.RemoteStatsOmitted or 0) + 1
            return
        end
        r.RemoteStatsCount = r.RemoteStatsCount + 1
        stats = { Path = record.Path, Method = record.Method, Direction = record.Direction,
            Calls = 0, FirstTime = record.Time, LastTime = nil, PeakCallsPerSecond = 0,
            MinInterval = nil, MaxInterval = nil, Seconds = {}, Samples = {} }
        r.RemoteStats[key] = stats
    end
    stats.Calls = stats.Calls + 1
    local second = math.floor(record.Time)
    stats.Seconds[second] = (stats.Seconds[second] or 0) + 1
    stats.PeakCallsPerSecond = math.max(stats.PeakCallsPerSecond, stats.Seconds[second])
    if stats.LastTime then
        local delta = math.max(0, record.Time - stats.LastTime)
        stats.MinInterval = math.min(stats.MinInterval or delta, delta)
        stats.MaxInterval = math.max(stats.MaxInterval or delta, delta)
    end
    stats.LastTime = record.Time
    if #stats.Samples < 12 then
        stats.Samples[#stats.Samples + 1] = { Time = record.Time, Shape = record.ArgumentShape }
    end
    local recent = { Time = record.Time, Path = record.Path, Method = record.Method }
    r.RecentRemotes[#r.RecentRemotes + 1] = recent
    if #r.RecentRemotes > 150 then table.remove(r.RecentRemotes, 1) end
    for i = #r.RecentInputs, 1, -1 do
        local input = r.RecentInputs[i]
        if record.Time - input.Time > 1.2 then break end
        if input.Time <= record.Time then
            F.V38.addCorrelation(input, recent, nil)
            break
        end
    end
end

function F.V38.addCorrelation(input, remote, effect)
    local r = F.V38
    if not r.Correlations then r.Correlations = {} end
    if #r.Correlations >= 1500 then return end
    r.Correlations[#r.Correlations + 1] = {
        Input = input, Remote = remote,
        Effect = effect and { Kind = effect.Kind, Time = effect.Time, Object = effect.Object } or nil,
        Analysis = "Temporal proximity only; causality is not established"
    }
end

function F.V38.trackEffectCorrelation(row)
    if not row or not row.Time then return end
    for i = #F.V38.RecentRemotes, 1, -1 do
        local remote = F.V38.RecentRemotes[i]
        if row.Time - remote.Time > 0.9 then break end
        if remote.Time <= row.Time then
            F.V38.addCorrelation(nil, remote, row)
            return
        end
    end
end

function F.V38.scanSource(source, record, path)
    if type(source) ~= "string" or not record then return end
    local r = F.V38
    local n = 0
    local aliases = {}
    for lineNumber, line in ipairs(string.split(source, "\n")) do
        local alias, expression = line:match("local%s+([%w_]+)%s*=%s*(.+)")
        if alias and expression and #expression < 220 and
            (expression:find("GetService", 1, true) or expression:find("WaitForChild", 1, true)
                or expression:find("FindFirstChild", 1, true)) then
            aliases[alias] = expression
        end
        local edges = {}
        local requireExpr = line:match("require%s*%(%s*([^%)]+)")
        if requireExpr then
            edges[#edges + 1] = { Kind = "Require", TargetExpression = requireExpr:sub(1, 170),
                Confidence = requireExpr:find("script.", 1, true) and "Medium" or "Low" }
        end
        for _, method in ipairs({ "FireServer", "InvokeServer", "OnClientEvent", "OnClientInvoke",
            "Fire", "Invoke" }) do
            local pos = line:find(method, 1, true)
            if pos then
                local prefix = line:sub(1, pos - 1)
                local expr = prefix:match("([%w_%.%[%]\"']+):?$") or "Unknown"
                local alias = expr:match("^([%w_]+)$")
                local probablePath = alias and aliases[alias]
                edges[#edges + 1] = { Kind = "RemoteOrBindableReference", Method = method,
                    TargetExpression = expr:sub(1, 170),
                    ProbableSourceExpression = probablePath,
                    Confidence = probablePath and "Medium" or "Low",
                    DirectCallCandidate = (method == "FireServer" or method == "InvokeServer")
                        and prefix:match("%.$") ~= nil or nil }
            end
        end
        for _, edge in ipairs(edges) do
            if #r.DependencyEdges >= CONFIG.V38MaxDependencyEdges then
                r.DependencyOmitted = r.DependencyOmitted + 1
                return
            end
            edge.ScriptPath = record.Path
            edge.ScriptClass = record.ClassName
            edge.File = path
            edge.Line = lineNumber
            edge.Text = line:sub(1, 240)
            r.DependencyEdges[#r.DependencyEdges + 1] = edge
        end
        if #edges > 0 then n = n + #edges end
        if n >= 150 then break end
    end
end

function F.V38.watchCallbacks(object, className)
    if not CONFIG.V38CaptureCallbackCalls then return end
    if className ~= "RemoteFunction" and className ~= "BindableFunction" then return end
    local property = className == "RemoteFunction" and "OnClientInvoke" or "OnInvoke"
    local existing = F.V38.CallbacksWrapped[object]
    if existing then
        local readOk, current = pcall(function() return object[property] end)
        if readOk and current == existing.Wrapper then return end
        F.V38.CallbacksWrapped[object] = nil
    end
    local ok, original = pcall(function() return object[property] end)
    if not ok then
        if not F.V38.CallbackDenied then F.V38.CallbackDenied = setmetatable({}, { __mode = "k" }) end
        if not F.V38.CallbackDenied[object] then
            F.V38.CallbackDenied[object] = true
            F.V38.markMissing("CallbackReadDenied", F.safeFullName(object))
        end
        return
    end
    if type(original) ~= "function" then return end
    local function wrapper(...)
        local args = table.pack(...)
        F.V38.addEvent("CallbackInvoked", object, {
            CallbackProperty = property, ArgumentShape = F.V38.inferPacked(args),
            Arguments = F.serializePackedRuntimeValues(args)
        })
        -- Calling original directly preserves errors and yielding behavior of its callback.
        local returns = table.pack(original(...))
        F.V38.addEvent("CallbackReturned", object, {
            CallbackProperty = property, Returns = F.serializePackedRuntimeValues(returns)
        })
        return table.unpack(returns, 1, returns.n)
    end
    local installed = pcall(function() object[property] = wrapper end)
    if installed then
        F.V38.CallbacksWrapped[object] = { Property = property, Original = original, Wrapper = wrapper }
        F.V38.addEvent("CallbackWrapperInstalled", object, { Property = property })
    else
        F.V38.markMissing("CallbackWriteDenied", F.safeFullName(object))
    end
end

function F.V38.watchBindable(object, className)
    if className == "BindableEvent" then
        F.V38.signal(object, "Event", function(...)
            local args = table.pack(...)
            F.V38.addEvent("BindableEventFired", object, {
                Arguments = F.serializePackedRuntimeValues(args), ArgumentShape = F.V38.inferPacked(args)
            })
        end)
    elseif className == "BindableFunction" or className == "RemoteFunction" then
        if not F.V38.CallbackCandidates then
            F.V38.CallbackCandidates = setmetatable({}, { __mode = "k" })
        end
        F.V38.CallbackCandidates[object] = className
        F.V38.watchCallbacks(object, className)
    end
end

function F.V38.collisionMatrix()
    local physics = game:GetService("PhysicsService")
    local ok, groups = pcall(function() return physics:GetRegisteredCollisionGroups() end)
    if not ok then
        ok, groups = pcall(function() return physics:GetCollisionGroups() end)
    end
    if not ok or type(groups) ~= "table" then
        F.V38.markMissing("ApiUnavailable", "CollisionGroups")
        return { Available = false, Groups = {}, Matrix = {} }
    end
    local names = {}
    for _, entry in ipairs(groups) do
        local name = entry.name or entry.Name
        if type(name) == "string" then names[#names + 1] = name end
    end
    table.sort(names)
    local matrix = {}
    for _, a in ipairs(names) do
        local row = {}
        for _, b in ipairs(names) do
            local works, collides = pcall(function() return physics:CollisionGroupsAreCollidable(a, b) end)
            row[b] = works and collides or "Unavailable"
        end
        matrix[a] = row
    end
    return { Available = true, Groups = names, Matrix = matrix }
end

function F.V38.characterSnapshot(player, character, cause)
    if not character then return nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local backpack = player:FindFirstChildOfClass("Backpack")
    local snapshot = {
        UserId = player.UserId, Name = F.safeName(player), Event = cause,
        Time = os.clock() - runtimeStartedAt, Attributes = F.getAttributes(character),
        CharacterParts = {}, Inventory = {}, Humanoid = humanoid and F.avatarProps(humanoid,
            { "RigType", "MaxHealth", "HipHeight", "WalkSpeed", "JumpPower" }) or nil
    }
    for _, child in ipairs(character:GetChildren()) do
        snapshot.CharacterParts[#snapshot.CharacterParts + 1] = {
            Id=F.assignInstanceId(child), Name = F.safeName(child), ClassName = F.safeClassName(child),
            Attributes = F.optionalMap(F.getAttributes(child)),
            Size = F.safeIsA(child, "BasePart") and F.avatarRead(child, "Size") or nil
        }
    end
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") then
                snapshot.Inventory[#snapshot.Inventory + 1] = {Id=F.assignInstanceId(tool),Name=F.safeName(tool),ClassName=F.safeClassName(tool),Properties=F.avatarProps(tool,{"TextureId","Enabled","Grip"})}
            end
        end
    end
    table.sort(snapshot.Inventory,function(a,b) return a.Id<b.Id end)
    table.sort(snapshot.CharacterParts, function(a, b) return a.Id < b.Id end)
    return snapshot
end

function F.V38.diffCharacterSnapshots(previous, current)
    local result = {
        AddedParts = {}, RemovedParts = {}, ChangedParts = {},
        AddedTools = {}, RemovedTools = {}, ChangedAttributes = {},
        HumanoidChanged = F.V38.digest(previous.Humanoid) ~= F.V38.digest(current.Humanoid),
        PreviousHumanoid = previous.Humanoid, CurrentHumanoid = current.Humanoid
    }
    local oldParts, newParts = {}, {}
    for _, item in ipairs(previous.CharacterParts or {}) do
        oldParts[tostring(item.Id)] = item
    end
    for _, item in ipairs(current.CharacterParts or {}) do
        local key = tostring(item.Id)
        newParts[key] = true
        if not oldParts[key] then
            if #result.AddedParts < 40 then result.AddedParts[#result.AddedParts + 1] = key end
        elseif F.V38.digest(oldParts[key]) ~= F.V38.digest(item) then
            if #result.ChangedParts < 40 then result.ChangedParts[#result.ChangedParts + 1] = {
                Key = key, Before = oldParts[key], After = item } end
        end
    end
    for key in pairs(oldParts) do
        if not newParts[key] and #result.RemovedParts < 40 then
            result.RemovedParts[#result.RemovedParts + 1] = key
        end
    end
    local oldTools, newTools = {}, {}
    result.ChangedTools={}
    for _, item in ipairs(previous.Inventory or {}) do oldTools[item.Id] = item end
    for _, item in ipairs(current.Inventory or {}) do
        newTools[item.Id] = item
        if not oldTools[item.Id] then result.AddedTools[#result.AddedTools+1]=item
        elseif F.V38.digest(oldTools[item.Id])~=F.V38.digest(item) then result.ChangedTools[#result.ChangedTools+1]={Before=oldTools[item.Id],After=item} end
    end
    for oid,item in pairs(oldTools) do if not newTools[oid] then result.RemovedTools[#result.RemovedTools+1]=item end end
    local attrNames = {}
    for key in pairs(previous.Attributes or {}) do attrNames[key] = true end
    for key in pairs(current.Attributes or {}) do attrNames[key] = true end
    for key in pairs(attrNames) do
        local before = previous.Attributes and previous.Attributes[key]
        local after = current.Attributes and current.Attributes[key]
        if F.V38.digest(before) ~= F.V38.digest(after) and #result.ChangedAttributes < 50 then
            result.ChangedAttributes[#result.ChangedAttributes + 1] = {
                Name = key, Before = before, After = after }
        end
    end
    return result
end

function F.V38.watchCharacter(player, character)
    if not character or not runtimeTraceActive then return end
    local r = F.V38
    if r.PlayerCharacters[character] then return end
    r.PlayerCharacters[character] = true
    local snapshot = F.V38.characterSnapshot(player, character, "Spawn")
    local previous = r.CharacterSnapshots[player.UserId]
    local difference = nil
    if previous then difference = F.V38.diffCharacterSnapshots(previous, snapshot) end
    r.CharacterSnapshots[player.UserId] = snapshot
    F.V38.addEvent("CharacterSpawned", character, { Player = player.UserId,
        RespawnDifferences = difference, Snapshot = snapshot })
    local function watchHumanoid(humanoid)
        if not humanoid or not humanoid:IsA("Humanoid") then return end
        if not r.Humanoids then r.Humanoids = setmetatable({}, { __mode = "k" }) end
        if r.Humanoids[humanoid] then return end
        r.Humanoids[humanoid] = true
        F.V38.signal(humanoid, "Died", function()
            if not runtimeTraceActive then return end
            local row = { Time = os.clock() - runtimeStartedAt,
                PlayerUserId = player.UserId, Name = F.safeName(player),
                Character = F.safeFullName(character),
                LastPosition = F.avatarRead(character:FindFirstChild("HumanoidRootPart"), "Position"),
                Humanoid = F.avatarProps(humanoid, { "Health", "MaxHealth" }) }
            if #r.CharacterDeaths < 700 then r.CharacterDeaths[#r.CharacterDeaths + 1] = row end
            F.V38.addEvent("PlayerDied", character, row)
        end)
    end
    watchHumanoid(character:FindFirstChildOfClass("Humanoid"))
    F.V38.connect(character.ChildAdded, function(child)
        if child:IsA("Humanoid") then watchHumanoid(child) end
    end,character)
end

function F.V38.watchPlayer(player)
    local r = F.V38
    if not r.Players then r.Players = setmetatable({}, { __mode = "k" }) end
    if r.Players[player] then return end
    r.Players[player] = true
    F.V38.signal(player, "CharacterAdded", function(char)
        F.V38.watchCharacter(player, char)
        task.delay(1, function()
            if runtimeTraceActive then
                local snap = F.V38.characterSnapshot(player, char, "CharacterReady")
                if snap then r.CharacterSnapshots[player.UserId] = snap end
            end
        end)
    end)
    F.V38.signal(player, "CharacterRemoving", function(char)
        F.V38.addEvent("CharacterRemoving", char, { PlayerUserId = player.UserId })
    end)
    F.V38.watchCharacter(player, player.Character)
end

function F.V38.startRuntime()
    local r = F.V38
    if r.Active or not runtimeTraceActive then return end
    r.Active = true
    r.CallbackCoverage = {
        NamecallHook = CONFIG.RuntimeTraceOutgoingRemotes and capabilities.hookmetamethod or false,
        DirectCalls = "NotIntercepted: direct method calls may bypass __namecall",
        CallbackWrappingOptIn = CONFIG.V38CaptureCallbackCalls,
        CallbackLimitations = "Existing readable callback only; later replacements not reliably observable"
    }
    if CONFIG.V38CaptureCallbackCalls then
        task.spawn(function()
            while runtimeTraceActive and r.Active do
                task.wait(1)
                if not runtimeTraceActive or not r.Active then break end
                for candidate, className in pairs(r.CallbackCandidates or {}) do
                    if candidate.Parent then F.V38.watchCallbacks(candidate, className) end
                end
            end
        end)
    end
    for _, player in ipairs(Players:GetPlayers()) do F.V38.watchPlayer(player) end
    F.V38.connect(Players.PlayerAdded, function(player)
        F.V38.watchPlayer(player)
        F.V38.addEvent("PlayerJoined", player, { UserId = player.UserId })
    end)
    F.V38.connect(Players.PlayerRemoving, function(player)
        F.V38.addEvent("PlayerLeft", player, {
            UserId = player.UserId, LastCharacter = r.CharacterSnapshots[player.UserId]
        })
    end)
    local inputService = game:GetService("UserInputService")
    F.V38.connect(inputService.InputBegan, function(input, consumed)
        if consumed or not runtimeTraceActive then return end
        local kind = input.UserInputType
        local key = input.KeyCode
        local allowedActionKey = kind == Enum.UserInputType.Keyboard and (
            key == Enum.KeyCode.E or key == Enum.KeyCode.R or key == Enum.KeyCode.F
            or key == Enum.KeyCode.Q or key == Enum.KeyCode.Space)
        if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch
            and kind ~= Enum.UserInputType.Gamepad1 and not allowedActionKey then return end
        local item = { Time = os.clock() - runtimeStartedAt, Type = tostring(kind),
            KeyCode = tostring(input.KeyCode), ScreenPosition = F.serializeRuntimeValue(input.Position) }
        r.RecentInputs[#r.RecentInputs + 1] = item
        if #r.RecentInputs > 100 then table.remove(r.RecentInputs, 1) end
        F.V38.addEvent("UserInput", nil, item)
    end)
    local ok, allTags = pcall(function() return CollectionService:GetAllTags() end)
    if ok and type(allTags) == "table" then
        for _, tag in ipairs(allTags) do F.V38.watchTags(tag) end
    end
    task.spawn(function()
        while runtimeTraceActive and r.Active do
            task.wait(3)
            if not runtimeTraceActive or not r.Active then break end
            local success, tags = pcall(function() return CollectionService:GetAllTags() end)
            if success and type(tags) == "table" then
                for _, tag in ipairs(tags) do F.V38.watchTags(tag) end
            end
        end
    end)
    F.V38.connect(game.DescendantRemoving, function(object) F.V38.releaseObserver(object) end)
    F.V38.connect(game.DescendantAdded, function(object)
        if not runtimeTraceActive then return end
        local className = F.safeClassName(object)
        F.V38.observeInstance(object, className)
        for _, tag in ipairs(F.getTags(object)) do F.V38.watchTags(tag) end
        if SELECTION.Visuals and (className == "Sound" or F.VISUAL_TRANSIENT_EFFECT_CLASSES[className] == true) then
            F.V38.addEvent("VisualCreated", object, { ClassName = className })
        end
    end)
    local okCamera, runService = pcall(function() return game:GetService("RunService") end)
    if okCamera then
        F.V38.connect(runService.Heartbeat, function()
            if not runtimeTraceActive then return end
            local now = os.clock()
            if now - r.LastCameraSample < CONFIG.V38CameraSampleSeconds then return end
            r.LastCameraSample = now
            local camera = workspace.CurrentCamera
            if not camera then return end
            local state = F.avatarProps(camera, { "CFrame", "FieldOfView", "CameraType", "CameraSubject" })
            local key = F.V38.digest(state)
            if r.SampledCamera == key then return end
            r.SampledCamera = key
            F.V38.addEvent("CameraChanged", camera, state)
        end)
    end
end

function F.V38.stopRuntime()
    local r = F.V38
    r.Active = false
    for object, values in pairs(r.CallbacksWrapped) do
        pcall(function()
            if object[values.Property] == values.Wrapper then
                object[values.Property] = values.Original
            end
        end)
        r.CallbacksWrapped[object] = nil
    end
    for _, connection in ipairs(r.Connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(r.Connections)
    for object in pairs(r.OwnedConnections or {}) do F.V38.releaseObserver(object) end
end

function F.V38.buildEffectGroups()
    local rows = {}
    for _, event in ipairs(F.V38.Events) do
        if event.Kind == "SoundPlayed" or event.Kind == "ParticleEnabled"
            or event.Kind == "BeamEnabled" or event.Kind == "TrailEnabled"
            or event.Kind == "VisualCreated" then
            rows[#rows + 1] = event
        end
    end
    table.sort(rows, function(a, b) return a.Time < b.Time end)
    local groups, current = {}, nil
    for _, row in ipairs(rows) do
        if not current or row.Time - current.StartSeconds > CONFIG.V38EffectGroupWindow then
            if #groups >= 2500 then break end
            current = { StartSeconds = row.Time, EndSeconds = row.Time, Events = {} }
            groups[#groups + 1] = current
        end
        current.EndSeconds = row.Time
        if #current.Events < 50 then
            current.Events[#current.Events + 1] = { Time = row.Time, Kind = row.Kind, Path = row.Object }
        end
    end
    return { WindowSeconds = CONFIG.V38EffectGroupWindow, Groups = groups,
        Caveat = "Temporal clustering only. Emit(count) and non-replicated effects cannot be observed passively." }
end

function F.V38.makeCoverage()
    local r = F.V38
    local unavailable = {}
    for key in pairs(r.Missing) do unavailable[#unavailable + 1] = {
        Category = key, Count = r.MissingCounts[key] } end
    table.sort(unavailable, function(a, b) return a.Category < b.Category end)
    local issueCategories = {}
    local issueSamples = {}
    for _, issue in ipairs(errors) do
        local stage = tostring(issue.Stage or "Unknown")
        local reason = tostring(issue.Error or "")
        local kind = "UnknownCause"
        if stage == "ReadProperty" or stage == "SerializeProperty" then
            kind = "PropertyInaccessibleOrSerializationFailed"
        elseif stage:find("Decompile") or reason:lower():find("decompil") then
            kind = "DecompilationFailed"
        elseif reason:lower():find("destroy") or reason:lower():find("parent") then
            kind = "PossiblyRemovedObject"
        elseif reason:lower():find("limit") or reason:lower():find("maximum") then
            kind = "LimitReached"
        end
        issueCategories[kind] = (issueCategories[kind] or 0) + 1
        if #issueSamples < 40 then issueSamples[#issueSamples + 1] = {
            Kind = kind, Stage = stage, Path = issue.Path, Property = issue.Property,
            Message = reason:sub(1, 160) } end
    end
    local caps = {
        VisualSnapshot = visualSnapshotOmitted, VisualRuntime = visualDynamicOmitted,
        VisualAnimation = visualAnimationPlaybackOmitted, GUI = guiCapture.SnapshotOmitted,
        RuntimeEvents = r.EventOmitted, RemoteUsage = remoteUsageOverflow,
        Tags = tagOmitted, Physics = physicsOmitted, Interactions = interactionOmitted,
        AvatarRecords = F.avatarInspection.Skipped, ToolSnapshots = r.ToolOmitted,
        AssetIds = r.AssetOmitted, DependencyEdges = r.DependencyOmitted,
        RemoteStats = r.RemoteStatsOmitted or 0,
        Observers = r.Coverage.ObserversOmitted,
        LocalDecompilerSkipped = clientDecompileStats.Skipped,
        ModuleDecompilerSkipped = moduleDecompileStats.Skipped
    }
    local partial = #errors > 0 or clientDecompileStats.Failed > 0 or moduleDecompileStats.Failed > 0
    for name, count in pairs(caps) do
        if count > 0 then
            partial = true
            unavailable[#unavailable + 1] = { Category = "LimitReached:" .. name, Count = count }
        end
    end
    return {
        Schema = "Averyn.CaptureCoverage", Version = 1, DumpId = currentDumpId,
        Selection = SELECTION,
        Totals = {
            TraversedNodes = nodeCount, RegisteredIds = nextInstanceId,
            Remotes = F.totalRemoteCount(), Scripts = F.totalScriptCount(),
            VisualSnapshot = visualSnapshotSaved, VisualRuntime = #visualDynamicRecords,
            AvatarRecords = #F.avatarInspection.Records, RuntimeEvents = #runtimeEventRecords,
            V38Events = r.EventTotal or 0, Observers = r.ObservedTotal or 0, PeakObservers=r.PeakObserved or 0, ActiveObservers=r.ObservedCount, Assets = #r.AssetList,
            LocalDecompilerSucceeded = clientDecompileStats.Succeeded,
            LocalDecompilerFailed = clientDecompileStats.Failed,
            ModuleDecompilerSucceeded = moduleDecompileStats.Succeeded,
            ModuleDecompilerFailed = moduleDecompileStats.Failed
        },
        Limits = caps, IncompleteCategories = unavailable,
        ErrorClassification = issueCategories, ErrorSamples = issueSamples,
        Partial = partial,
        Limitations = {
            "Inaccessible properties may be security-restricted; no server-side access is implied.",
            "Unreplicated/streamed-out objects cannot be enumerated or counted reliably.",
            "Callback wrapping requires opt-in and an existing readable callback.",
            "Direct remote calls can bypass __namecall; coverage cannot be measured fully.",
            "Animation marker listeners support named candidates, not every unknown name.",
            "Failed decompilation cannot distinguish server-only source from network failure.",
            "A full client-side view is not evidence of complete game replication."
        }
    }
end

function F.V38.export(writtenFiles)
    local r = F.V38
    r.Events={}; for _,bucket in pairs(r.EventCategories or {}) do for _,row in ipairs(bucket) do r.Events[#r.Events+1]=row end end; table.sort(r.Events,function(a,b) return a.Time<b.Time end)
    F.Capture39.export(writtenFiles)
    r.CallbackCoverage.NamecallHook = runtimeOutgoingHookInstalled == true
    local function write(name, document)
        F.writeJSONDocument(OUTPUT_FOLDER .. "/" .. name, document, name, writtenFiles, false)
    end
    write("coverage.json", F.V38.makeCoverage())
    if SELECTION.AvatarInspection then write("rig_hierarchy.json", F.V38.makeRigDocument()) end
    if SELECTION.Visuals or SELECTION.AvatarInspection then
        table.sort(r.AssetList, function(a, b) return a.Id < b.Id end)
        for _, asset in ipairs(r.AssetList) do asset._Seen = nil end
        write("asset_catalogue.json", { DumpId = currentDumpId, UniqueAssets = #r.AssetList,
            Omitted = r.AssetOmitted, Assets = r.AssetList })
    end
    if SELECTION.Structure then write("collision_matrix.json", F.V38.collisionMatrix()) end
    if SELECTION.LocalSources or SELECTION.ModuleSources then
        write("source_dependency_graph.json", { DumpId = currentDumpId,
            Edges = r.DependencyEdges, Total = #r.DependencyEdges, Omitted = r.DependencyOmitted,
            Caveat = "Static source heuristics; dynamic requires and remote bindings may be unresolved" })
    end
    if SELECTION.Runtime then
        local bursts = {}
        for _, stat in pairs(r.RemoteStats) do
            local seconds = {}
            for second, count in pairs(stat.Seconds) do
                seconds[#seconds + 1] = { Second = second, Calls = count }
            end
            table.sort(seconds, function(a, b) return a.Second < b.Second end)
            stat.Seconds = seconds
            bursts[#bursts + 1] = stat
        end
        table.sort(bursts, function(a, b) return a.Path < b.Path end)
        write("runtime_v38_events.json", {
            DumpId = currentDumpId, Total = r.EventTotal or 0,
            OmittedByCap = r.EventOmitted, Events = r.Events, RecentView=true, CategoryArchives=F.Capture39.v38Archives(),
            MarkerCoverage = "KeyframeReached and best-effort discovery of markers from animation assets",
            MarkerLookupsRequested = r.MarkerLookupsRequested or 0,
            MarkerListenerCount = r.ListenerMarkers
        })
        write("runtime_traffic_analysis.json", {
            DumpId = currentDumpId, RemoteStats = bursts,
            RemoteStatsOmitted = r.RemoteStatsOmitted or 0,
            Correlations = r.Correlations or {}, CallbackCoverage = r.CallbackCoverage,
            EffectGroups = F.V38.buildEffectGroups(),
            Limitations = "Direct calls and server-only interactions cannot be measured conclusively"
        })
        write("runtime_tool_visual_state.json", { DumpId = currentDumpId,
            Snapshots = r.ToolSnapshots, Omitted = r.ToolOmitted,
            PlayerDeaths = r.CharacterDeaths, LastCharacterSnapshots = r.CharacterSnapshots })
    end
end


initRecovery = function()
    if not CONFIG.RecoveryEnabled or not capabilities.writefile then return end
    if not F.ensureFolder(RECOVERY_FOLDER) then
        F.recordWarning("RecoveryInit", nil, "Recovery folder unavailable")
        return
    end
    local leaf = string.gsub(tostring(currentDumpId or os.time()), "[^%w%-_]", "_")
    local folder = RECOVERY_FOLDER .. "/" .. leaf
    if not F.ensureFolder(folder) then
        F.recordWarning("RecoveryInit", nil, "Recovery run folder unavailable: " .. folder)
        return
    end
    recoveryState.Folder = folder
    recoveryLastFlush = os.clock()
    recoveryLastDiagnostics = 0
end

journalRecord = function(stream, entry)
    if not recoveryState.Folder then return end
    local bufferEntries = recoveryState.Buffers[stream]
    if bufferEntries then
        local cap=stream=="Snapshot" and 10000 or 4000
        if #bufferEntries>=cap then
            recoveryState.Dropped=recoveryState.Dropped or {}
            recoveryState.Dropped[stream]=(recoveryState.Dropped[stream] or 0)+1
            return
        end
        bufferEntries[#bufferEntries + 1] = entry
    end
end

writeDiagnostics = function(status, extra)
    if not currentDumpId or not capabilities.writefile then return end
    local now = os.clock()
    local memoryOk, memoryKb = pcall(collectgarbage, "count")
    local payload = {
        Schema = SCHEMA_NAME,
        SchemaVersion = SCHEMA_VERSION,
        DumpId = currentDumpId,
        Status = status or "InProgress",
        Stage = currentStage,
        LastObjectPath = recoveryLastPath,
        LastObjectClass = recoveryLastClass,
        LastError = recoveryLastError,
        SnapshotBusy = snapshotBusy,
        RuntimeTraceActive = runtimeTraceActive,
        ElapsedSeconds = now - started,
        UpdatedAtUnix = os.time(),
        MemoryKilobytes = memoryOk and memoryKb or nil,
        Counts = { Traversed = nodeCount, RegisteredIds = nextInstanceId,
            Errors = #errors, Warnings = #warnings,
            RemoteEvents = #runtimeEventRecords,
            RuntimeValues = #runtimeValueRecords,
            RuntimeAttributes = #runtimeAttributeRecords,
            LocalDecompiled = clientDecompileStats.Succeeded,
            ModuleDecompiled = moduleDecompileStats.Succeeded },
        Recovery = { Folder = recoveryState.Folder, Sequences = recoveryState.Sequences,
            SavedRecords = recoveryState.Saved, DroppedRecords = recoveryState.Dropped, FailedWrites = recoveryState.FailedWrites,
            LastWriteFailure = recoveryState.LastFailure },
        Details = extra
    }
    local encodedOk, encoded = pcall(HttpService.JSONEncode, HttpService, payload)
    if encodedOk then
        local savedOk = pcall(writefile, DIAGNOSTICS_FILE, encoded)
        if savedOk then recoveryLastDiagnostics = now end
    end
end

flushRecovery = function(force)
    if not recoveryState.Folder or recoveryFlushBusy then return end
    local now = os.clock()
    local interval = math.max(0.2, tonumber(CONFIG.RecoveryFlushSeconds) or 2)
    if not force and now - recoveryLastFlush < interval then return end
    recoveryLastFlush = now
    recoveryFlushBusy = true
    local flushOk, flushError = pcall(function()
    for _, stream in ipairs({ "Snapshot", "Runtime", "Issues" }) do
        local bufferEntries = recoveryState.Buffers[stream]
        if #bufferEntries > 0 then
            local batchSize = stream == "Snapshot" and CONFIG.RecoverySnapshotBatch
                or (stream == "Runtime" and CONFIG.RecoveryRuntimeBatch or CONFIG.RecoveryIssueBatch)
            batchSize = math.max(1, math.floor(tonumber(batchSize) or 100))
            local entryIndex = 1
            local written = 0
            while entryIndex <= #bufferEntries do
                local stopIndex = math.min(#bufferEntries, entryIndex + batchSize - 1)
                local batch = {}
                for index = entryIndex, stopIndex do
                    batch[#batch + 1] = bufferEntries[index]
                end
                local sequence = recoveryState.Sequences[stream] + 1
                local path = string.format("%s/%s_%06d.json", recoveryState.Folder,
                    string.lower(stream), sequence)
                local encodedOk, encoded = pcall(HttpService.JSONEncode, HttpService, {
                    DumpId = currentDumpId, Stream = stream, Sequence = sequence,
                    SavedAtUnix = os.time(), Count = #batch, Entries = batch
                })
                local savedOk, saveError = false, nil
                if encodedOk then savedOk, saveError = pcall(writefile, path, encoded) end
                if not encodedOk or not savedOk then
                    recoveryState.FailedWrites = recoveryState.FailedWrites + 1
                    recoveryState.LastFailure = tostring(encodedOk and saveError or encoded)
                    break
                end
                recoveryState.Sequences[stream] = sequence
                recoveryState.Saved[stream] = recoveryState.Saved[stream] + #batch
                written = stopIndex
                entryIndex = stopIndex + 1
            end
            if written > 0 then
                local remaining = {}
                for index = written + 1, #bufferEntries do
                    remaining[#remaining + 1] = bufferEntries[index]
                end
                recoveryState.Buffers[stream] = remaining
            end
        end
    end
    local indexOk, indexJson = pcall(HttpService.JSONEncode, HttpService, {
        DumpId = currentDumpId, Stage = currentStage,
        Status = currentStage == "complete" and "Complete" or "InProgress",
        Sequences = recoveryState.Sequences, Saved = recoveryState.Saved,
        FailedWrites = recoveryState.FailedWrites, LastFailure = recoveryState.LastFailure,
        LastObjectPath = recoveryLastPath, LastObjectClass = recoveryLastClass,
        UpdatedAtUnix = os.time()
    })
    if indexOk then
        pcall(writefile, recoveryState.Folder .. "/index.json", indexJson)
    end
    end)
    recoveryFlushBusy = false
    if not flushOk then
        recoveryState.FailedWrites = recoveryState.FailedWrites + 1
        recoveryState.LastFailure = tostring(flushError)
    end
end

function F.base64Encode(data)
    if type(nativeBase64Encoder) == "function" then
        local ok, encoded = pcall(nativeBase64Encoder, data)
        if ok and type(encoded) == "string" and encoded ~= "" then
            return encoded
        end
    end

    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    return ((data:gsub(".", function(char)
        local bits = ""
        local byte = string.byte(char)
        for bit = 8, 1, -1 do
            bits = bits .. (byte % 2 ^ bit - byte % 2 ^ (bit - 1) > 0 and "1" or "0")
        end
        return bits
    end) .. "0000"):gsub("%d%d%d?%d?%d?%d?", function(bits)
        if #bits < 6 then
            return ""
        end

        local value = 0
        for index = 1, 6 do
            if bits:sub(index, index) == "1" then
                value = value + 2 ^ (6 - index)
            end
        end

        return alphabet:sub(value + 1, value + 1)
    end) .. ({ "", "==", "=" })[#data % 3 + 1])
end

function F.sanitizeFileComponent(value)
    local text = F.sanitizeString(value or "ModuleScript")
    text = text:gsub("%c", "_")
    text = text:gsub('[/:*?"<>|]', "_")
    text = text:gsub("\\", "_")
    text = text:gsub("%s+$", "")
    text = text:gsub("^%s+", "")

    if text == "" or text == "." or text == ".." then
        text = "ModuleScript"
    end

    if #text > 96 then
        text = text:sub(1, 96)
    end

    return text
end

function F.moduleSourcePath(record)
    local safeName = F.sanitizeFileComponent(record and record.Name or "ModuleScript")
    local id = record and record.Id or 0
    local folder = currentModuleSourcesFolder or MODULE_SOURCES_FOLDER
    return string.format("%s/%06d_%s.luau", folder, id, safeName)
end

function F.compactDecompilerError(value)
    local text = F.sanitizeString(value or "unknown decompiler error")
    if #text > 2048 then
        return text:sub(1, 2048) .. "..."
    end
    return text
end

function F.requestByteFall(bytecode)
    if type(executorRequest) ~= "function" then
        return false, nil, 0, "no HTTP request function available", 0
    end

    local encodeOk, encodedBytecode = pcall(F.base64Encode, bytecode)
    if not encodeOk or type(encodedBytecode) ~= "string" or encodedBytecode == "" then
        return false, nil, 0, "failed to base64 encode bytecode: " .. tostring(encodedBytecode), 0
    end

    local jsonOk, body = pcall(HttpService.JSONEncode, HttpService, {
        script = encodedBytecode
    })
    encodedBytecode = nil

    if not jsonOk then
        return false, nil, 0, "failed to encode ByteFall request body: " .. tostring(body), 0
    end

    local maxAttempts = math.max(1, math.floor(tonumber(CONFIG.ModuleDecompilerRetryCount) or 0) + 1)
    local lastError = "request failed"
    local lastStatus = 0

    for attempt = 1, maxAttempts do
        local requestOk, result = pcall(executorRequest, {
            Url = CONFIG.ModuleDecompilerEndpoint,
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json"
            },
            Body = body
        })

        if requestOk and type(result) == "table" then
            local statusCode = tonumber(result.StatusCode or result.Status) or 0
            local responseBody = tostring(result.Body or "")
            lastStatus = statusCode

            if statusCode == 200 then
                if responseBody ~= "" then
                    return true, responseBody, statusCode, nil, attempt
                end
                lastError = "ByteFall returned an empty 200 response"
            elseif statusCode == 400 then
                lastError = "ByteFall 400 bad request: " .. responseBody
            elseif statusCode == 404 then
                lastError = "ByteFall 404 not found: wrong endpoint?"
            elseif statusCode == 500 then
                lastError = "ByteFall 500 decompilation failed: " .. responseBody
            else
                lastError = "ByteFall HTTP " .. tostring(statusCode) .. ": " .. responseBody
            end

            local retryable = statusCode == 0
                or statusCode == 408
                or statusCode == 425
                or statusCode == 429
                or statusCode >= 500

            if not retryable then
                return false, nil, statusCode, lastError, attempt
            end
        elseif requestOk then
            lastError = "ByteFall returned an invalid response"
        else
            lastError = "ByteFall request failed: " .. tostring(result)
        end

        if attempt < maxAttempts then
            task.wait(math.max(0, tonumber(CONFIG.ModuleDecompilerRetryDelay) or 0) * attempt)
        end
    end

    return false, nil, lastStatus, lastError, maxAttempts
end

-- Best-effort local fallback. Does not call or mutate any game function.
-- Executors without decompile() keep the original ByteFall behavior.
function F.tryExecutorDecompiler(object, guard, bytecodeBytes, bytecodeDigest)
    if not CONFIG.UseExecutorDecompilerFallback or not capabilities.decompile then
        return nil, "executor decompile() unavailable"
    end
    local ok, source = pcall(decompile, object)
    if guard and guard.Cancelled then
        return nil, "decompile cancelled"
    end
    if not ok or type(source) ~= "string" or source == "" then
        return nil, F.compactDecompilerError(ok and "decompile() returned no source" or source)
    end
    -- Some executor APIs return error text instead of raising an exception.
    local prefix = source:sub(1, 200):lower()
    if prefix:match("^%s*decompilation failed") or prefix:match("^%s*decompile failed") then
        return nil, F.compactDecompilerError(source)
    end
    return {
        Status = "Success",
        Method = "ExecutorDecompile",
        Source = source,
        BytecodeBytes = bytecodeBytes,
        BytecodeDigest = bytecodeDigest,
        SourceDigest = SELECTION.InteractionResearch and F.comparisonDigest(source) or nil,
        SourceBytes = #source
    }, nil
end

function F.buildModuleDecompileResult(entry, guard)
    local object = entry and entry.Object or nil
    local record = entry and entry.Record or nil
    if not record then
        return {
            Status = "Failed",
            Reason = "module record is unavailable"
        }
    end

    local bytecodeOk, bytecode = false, "getscriptbytecode unavailable"
    local saved = record.Bytecode and record.Bytecode.File
    if saved and type(readfile) == "function" then
        bytecodeOk, bytecode = pcall(readfile, saved)
    elseif F.scriptDiscovery.BytecodeInMemory[object] then
        bytecodeOk, bytecode = true, F.scriptDiscovery.BytecodeInMemory[object]
    end
    if (not bytecodeOk or type(bytecode) ~= "string" or bytecode == "")
        and capabilities.getscriptbytecode then
        bytecodeOk, bytecode = pcall(getscriptbytecode, object)
    end
    if guard and guard.Cancelled then
        return nil
    end

    if not bytecodeOk or type(bytecode) ~= "string" or bytecode == "" then
        local reason = bytecodeOk
            and "getscriptbytecode returned empty or non-string data"
            or ("getscriptbytecode failed: " .. tostring(bytecode))
        local fallback, fallbackError = F.tryExecutorDecompiler(object, guard)
        if guard and guard.Cancelled then return nil end
        if fallback then return fallback end
        return {
            Status = "Failed",
            Reason = F.compactDecompilerError(reason .. "; fallback: " .. tostring(fallbackError))
        }
    end

    local bytecodeBytes = #bytecode
    local bytecodeDigest = SELECTION.InteractionResearch and F.comparisonDigest(bytecode) or nil
    -- Persist before the external request; a timeout must not discard the raw code.
    F.cacheScriptBytecode(object, record, bytecode)
    F.scriptDiscovery.BytecodeInMemory[object] = nil
    local success, source, statusCode, requestError, attempts
    if capabilities.http_request then
        success, source, statusCode, requestError, attempts = F.requestByteFall(bytecode)
    else
        success, source, statusCode, requestError, attempts = false, nil, 0, "HTTP API unavailable", 0
    end
    bytecode = nil

    if guard and guard.Cancelled then
        source = nil
        return nil
    end

    if not success then
        local fallback, fallbackError = F.tryExecutorDecompiler(object, guard, bytecodeBytes, bytecodeDigest)
        if guard and guard.Cancelled then return nil end
        if fallback then return fallback end
        return {
            Status = "Failed",
            HttpStatus = statusCode,
            Attempts = attempts,
            BytecodeBytes = bytecodeBytes,
            BytecodeDigest = bytecodeDigest,
            Reason = F.compactDecompilerError(tostring(requestError) .. "; fallback: " .. tostring(fallbackError))
        }
    end

    return {
        Status = "Success",
        Method = "ByteFall",
        Source = source,
        HttpStatus = statusCode,
        Attempts = attempts,
        BytecodeBytes = bytecodeBytes,
        BytecodeDigest = bytecodeDigest,
        SourceDigest = SELECTION.InteractionResearch and F.comparisonDigest(source) or nil,
        SourceBytes = #source
    }
end

function F.applyModuleDecompileResult(entry, result)
    local object = entry and entry.Object or nil
    local record = entry and entry.Record or nil
    if not record then
        return
    end

    if type(result) ~= "table" then
        local reason = "module decompiler returned no result"
        record.Decompile = {
            Status = "Failed",
            Reason = reason
        }
        moduleDecompileStats.Failed = moduleDecompileStats.Failed + 1
        F.recordWarning("ModuleDecompile", object, reason)
        return
    end

    local bytecodeBytes = tonumber(result.BytecodeBytes) or 0
    moduleDecompileStats.BytecodeBytes = moduleDecompileStats.BytecodeBytes + bytecodeBytes

    if result.Status ~= "Success" then
        record.Decompile = {
            Status = result.Status or "Failed",
            HttpStatus = result.HttpStatus,
            Attempts = result.Attempts,
            Method = result.Method,
            BytecodeBytes = result.BytecodeBytes,
            BytecodeDigest = result.BytecodeDigest,
            BytecodeFile = record.Bytecode and record.Bytecode.File or nil,
            Reason = result.Reason
        }
        moduleDecompileStats.Failed = moduleDecompileStats.Failed + 1
        F.recordWarning("ModuleDecompile", object, result.Reason or "module decompilation failed")
        return
    end

    local source = result.Source
    local path = F.moduleSourcePath(record)
    local writeOk = type(source) == "string" and F.writeSafe(path, source)
    if not writeOk then
        record.Decompile = {
            Status = "Failed",
            HttpStatus = result.HttpStatus,
            Attempts = result.Attempts,
            BytecodeBytes = result.BytecodeBytes,
            SourceBytes = result.SourceBytes,
            Reason = "decompiled source could not be written"
        }
        moduleDecompileStats.Failed = moduleDecompileStats.Failed + 1
        return
    end

    record.Decompile = {
        Status = "Success",
        File = path,
        HttpStatus = result.HttpStatus,
        Attempts = result.Attempts,
        Method = result.Method,
        BytecodeBytes = result.BytecodeBytes,
        BytecodeDigest = result.BytecodeDigest,
        BytecodeFile = record.Bytecode and record.Bytecode.File or nil,
        SourceDigest = result.SourceDigest,
        SourceBytes = result.SourceBytes
    }
    F.scanSourceReferences(source, record, path)
    F.V38.scanSource(source, record, path)

    moduleDecompileStats.Succeeded = moduleDecompileStats.Succeeded + 1
    moduleDecompileStats.Written = moduleDecompileStats.Written + 1
    moduleDecompileStats.SourceBytes = moduleDecompileStats.SourceBytes + (tonumber(result.SourceBytes) or 0)
    result.Source = nil
end

function F.runModuleDecompileWithTimeout(entry, timeoutSeconds)
    local guard = {
        Cancelled = false,
        Done = false,
        Ok = false,
        Result = nil,
        Error = nil
    }

    task.spawn(function()
        local ok, result = pcall(F.buildModuleDecompileResult, entry, guard)
        if guard.Cancelled then
            return
        end
        guard.Ok = ok
        if ok then
            guard.Result = result
        else
            guard.Error = result
        end
        guard.Done = true
    end)

    local startedAt = os.clock()
    local timeout = math.max(0.1, tonumber(timeoutSeconds) or 10)
    while not guard.Done and os.clock() - startedAt < timeout do
        task.wait(0.05)
    end

    if not guard.Done then
        guard.Cancelled = true
        return false, nil, "decompile timed out after " .. tostring(timeout) .. "s"
    end

    if not guard.Ok then
        return true, nil, "unexpected module decompiler error: " .. tostring(guard.Error)
    end

    return true, guard.Result, nil
end

function F.clientScriptSourcePath(record)
    local safeName = F.sanitizeFileComponent(record and record.Name or "LocalScript")
    local id = record and record.Id or 0
    local folder = currentClientSourcesFolder or CLIENT_SOURCES_FOLDER
    -- The ID guarantees uniqueness even when multiple scripts share a name.
    -- Record.ClassName remains available in scripts.json to identify the source type.
    return string.format("%s/%06d_%s.luau", folder, id, safeName)
end

function F.applyClientDecompileResult(entry, result)
    local record = entry and entry.Record
    local object = entry and entry.Object
    if not record then
        return
    end
    if type(result) ~= "table" then
        result = {Status = "Failed", Reason = "client decompiler returned no result"}
    end

    local bytecodeBytes = tonumber(result.BytecodeBytes) or 0
    clientDecompileStats.BytecodeBytes = clientDecompileStats.BytecodeBytes + bytecodeBytes

    if result.Status ~= "Success" then
        record.Decompile = {
            Status = result.Status or "Failed",
            HttpStatus = result.HttpStatus,
            Attempts = result.Attempts,
            Method = result.Method,
            BytecodeBytes = result.BytecodeBytes,
            BytecodeDigest = result.BytecodeDigest,
            BytecodeFile = record.Bytecode and record.Bytecode.File or nil,
            Reason = result.Reason or "client decompilation failed"
        }
        clientDecompileStats.Failed = clientDecompileStats.Failed + 1
        if record.ClassName == "Script" then
            clientDecompileStats.RunContextClientFailed = clientDecompileStats.RunContextClientFailed + 1
        end
        F.recordWarning("LocalScriptDecompile", object, record.Decompile.Reason)
        return
    end

    local path = F.clientScriptSourcePath(record)
    local ok = type(result.Source) == "string" and F.writeSafe(path, result.Source)
    if not ok then
        record.Decompile = {
            Status = "Failed",
            BytecodeBytes = result.BytecodeBytes,
            SourceBytes = result.SourceBytes,
            Reason = "failed to write decompiled client source"
        }
        clientDecompileStats.Failed = clientDecompileStats.Failed + 1
        if record.ClassName == "Script" then
            clientDecompileStats.RunContextClientFailed = clientDecompileStats.RunContextClientFailed + 1
        end
        F.recordWarning("LocalScriptDecompileWrite", object, record.Decompile.Reason)
        return
    end

    record.Decompile = {
        Status = "Success",
        File = path,
        HttpStatus = result.HttpStatus,
        Attempts = result.Attempts,
        Method = result.Method,
        BytecodeBytes = result.BytecodeBytes,
        BytecodeDigest = result.BytecodeDigest,
        BytecodeFile = record.Bytecode and record.Bytecode.File or nil,
        SourceDigest = result.SourceDigest,
        SourceBytes = result.SourceBytes
    }
    F.scanSourceReferences(result.Source, record, path)
    F.V38.scanSource(result.Source, record, path)
    clientDecompileStats.Succeeded = clientDecompileStats.Succeeded + 1
    if record.ClassName == "Script" and record.ClientExecutable then
        clientDecompileStats.RunContextClientSucceeded = clientDecompileStats.RunContextClientSucceeded + 1
    end
    clientDecompileStats.Written = clientDecompileStats.Written + 1
    clientDecompileStats.SourceBytes = clientDecompileStats.SourceBytes + (tonumber(result.SourceBytes) or 0)
    result.Source = nil
end

function F.markClientScriptsSkipped(reason, startIndex, countAsAborted)
    for i = math.max(1, tonumber(startIndex) or 1), #clientScriptQueue do
        local entry = clientScriptQueue[i]
        local record = entry and entry.Record
        if record and not record.Decompile then
            record.Decompile = {Status = "Skipped", Reason = reason}
            clientDecompileStats.Skipped = clientDecompileStats.Skipped + 1
            if record.ClassName == "Script" then
                clientDecompileStats.RunContextClientSkipped = clientDecompileStats.RunContextClientSkipped + 1
            end
            if countAsAborted then
                clientDecompileStats.Aborted = clientDecompileStats.Aborted + 1
            end
        end
    end
end

function F.decompileQueuedClientScripts(scriptsDocument)
    local started = os.clock()
    if not CONFIG.DecompileLocalScripts or #clientScriptQueue == 0 then
        clientDecompileStats.ElapsedSeconds = os.clock() - started
        return
    end
    if (not capabilities.getscriptbytecode or not capabilities.http_request)
        and not (CONFIG.UseExecutorDecompilerFallback and capabilities.decompile) then
        F.markClientScriptsSkipped("getscriptbytecode/HTTP unavailable and executor decompile() unavailable")
        clientDecompileStats.ElapsedSeconds = os.clock() - started
        table.clear(clientScriptQueue)
        return
    end

    currentClientSourcesFolder = CLIENT_SOURCES_FOLDER .. "/" .. F.sanitizeFileComponent(currentDumpId or "dump")
    clientDecompileStats.OutputFolder = currentClientSourcesFolder
    if not F.ensureFolder(CLIENT_SOURCES_FOLDER) or not F.ensureFolder(currentClientSourcesFolder) then
        F.markClientScriptsSkipped("client scripts output folder could not be created")
        clientDecompileStats.ElapsedSeconds = os.clock() - started
        table.clear(clientScriptQueue)
        return
    end

    table.sort(clientScriptQueue, function(a, b)
        local pathA = a.Record.Path or ""
        local pathB = b.Record.Path or ""
        local _, depthA = pathA:gsub("%.", "")
        local _, depthB = pathB:gsub("%.", "")
        if depthA ~= depthB then return depthA < depthB end
        if pathA ~= pathB then return pathA < pathB end
        return (a.Record.Id or 0) < (b.Record.Id or 0)
    end)

    local maxScripts = math.max(0, math.floor(tonumber(CONFIG.LocalDecompilerMaxScripts) or 0))
    local total = maxScripts > 0 and math.min(#clientScriptQueue, maxScripts)
        or #clientScriptQueue
    if total < #clientScriptQueue then
        F.markClientScriptsSkipped("LocalDecompilerMaxScripts limit reached", total + 1)
    end
    if total == 0 then
        clientDecompileStats.ElapsedSeconds = os.clock() - started
        table.clear(clientScriptQueue)
        return
    end

    local nextIndex, completed, activeWorkers = 0, 0, 0
    local timeouts, abortRequested = 0, false
    local workerCount = math.max(1, math.min(total, math.floor(tonumber(CONFIG.LocalDecompilerWorkers) or 2)))
    local timeoutSeconds = math.max(0.1, tonumber(CONFIG.LocalDecompilerTimeout) or 10)
    local abortAfter = math.max(1, math.floor(tonumber(CONFIG.LocalDecompilerAbortAfterTimeouts) or 4))
    F.log("LocalScript decompile candidates:", total, "workers:", workerCount)

    for _ = 1, workerCount do
        activeWorkers = activeWorkers + 1
        task.spawn(function()
            local ok, err = pcall(function()
                while not abortRequested do
                    nextIndex = nextIndex + 1
                    local index = nextIndex
                    if index > total then
                        break
                    end
                    local entry = clientScriptQueue[index]
                    clientDecompileStats.Attempted = clientDecompileStats.Attempted + 1
                    local finished, result, errorText = F.runModuleDecompileWithTimeout(entry, timeoutSeconds)
                    if not finished then
                        local record = entry.Record
                        record.Decompile = {Status = "TimedOut", Reason = F.compactDecompilerError(errorText),
                            BytecodeFile = record.Bytecode and record.Bytecode.File or nil}
                        clientDecompileStats.Failed = clientDecompileStats.Failed + 1
                        if record.ClassName == "Script" then
                            clientDecompileStats.RunContextClientFailed = clientDecompileStats.RunContextClientFailed + 1
                        end
                        clientDecompileStats.TimedOut = clientDecompileStats.TimedOut + 1
                        timeouts = timeouts + 1
                        F.recordWarning("LocalScriptDecompileTimeout", entry.Object, errorText)
                        if timeouts >= abortAfter then
                            abortRequested = true
                        end
                    elseif errorText then
                        F.applyClientDecompileResult(entry, {
                            Status = "Failed",
                            Reason = F.compactDecompilerError(errorText)
                        })
                    else
                        F.applyClientDecompileResult(entry, result)
                    end
                    completed = completed + 1
                    if completed % 10 == 0 or completed == total then
                        F.log("LocalScripts decompiled:", completed, "/", total,
                            "success:", clientDecompileStats.Succeeded, "failed:", clientDecompileStats.Failed)
                    end
                    if scriptsDocument and completed % 75 == 0 then
                        pcall(function()
                            F.writeJSONDocument(SCRIPTS_FILE, scriptsDocument, "scripts_local_checkpoint.json", nil, false)
                            checkpointStage("decompile_localscripts")
                        end)
                    end
                    task.wait()
                end
            end)
            if not ok then
                F.recordWarning("LocalScriptDecompileWorker", nil, tostring(err))
                abortRequested = true
            end
            activeWorkers = activeWorkers - 1
        end)
    end
    while activeWorkers > 0 do
        task.wait(0.05)
    end
    if abortRequested then
        local reason = "client decompilation aborted after " .. tostring(timeouts) .. " timeout(s)"
        for i = nextIndex + 1, total do
            local record = clientScriptQueue[i] and clientScriptQueue[i].Record
            if record and not record.Decompile then
                record.Decompile = {Status = "Skipped", Reason = reason}
                clientDecompileStats.Skipped = clientDecompileStats.Skipped + 1
                if record.ClassName == "Script" then
                    clientDecompileStats.RunContextClientSkipped = clientDecompileStats.RunContextClientSkipped + 1
                end
                clientDecompileStats.Aborted = clientDecompileStats.Aborted + 1
            end
        end
        F.recordWarning("LocalScriptDecompileCircuitBreaker", nil, reason)
    end
    clientDecompileStats.ElapsedSeconds = os.clock() - started
    table.clear(clientScriptQueue)
    F.releaseTemporaryMemory()
end

function F.markQueuedModulesSkipped(reason, startIndex, countAsAborted)
    local first = math.max(1, tonumber(startIndex) or 1)
    for index = first, #moduleScriptQueue do
        local entry = moduleScriptQueue[index]
        local record = entry and entry.Record or nil
        if record and record.Decompile == nil then
            record.Decompile = {
                Status = "Skipped",
                Reason = reason
            }
            moduleDecompileStats.Skipped = moduleDecompileStats.Skipped + 1
            if countAsAborted then
                moduleDecompileStats.Aborted = moduleDecompileStats.Aborted + 1
            end
        end
    end
end

function F.decompileQueuedModules(scriptsDocument)
    local decompileStartedAt = os.clock()

    if not CONFIG.DecompileModuleScripts then
        F.markQueuedModulesSkipped("module decompilation disabled by configuration")
        moduleDecompileStats.ElapsedSeconds = os.clock() - decompileStartedAt
        table.clear(moduleScriptQueue)
        return
    end

    if #moduleScriptQueue == 0 then
        moduleDecompileStats.ElapsedSeconds = os.clock() - decompileStartedAt
        return
    end

    if (not capabilities.getscriptbytecode or not capabilities.http_request)
        and not (CONFIG.UseExecutorDecompilerFallback and capabilities.decompile) then
        F.markQueuedModulesSkipped("getscriptbytecode/HTTP unavailable and executor decompile() unavailable")
        moduleDecompileStats.ElapsedSeconds = os.clock() - decompileStartedAt
        table.clear(moduleScriptQueue)
        return
    end

    currentModuleSourcesFolder = MODULE_SOURCES_FOLDER .. "/" .. F.sanitizeFileComponent(currentDumpId or "dump")
    moduleDecompileStats.OutputFolder = currentModuleSourcesFolder

    if not F.ensureFolder(MODULE_SOURCES_FOLDER) or not F.ensureFolder(currentModuleSourcesFolder) then
        F.markQueuedModulesSkipped("modules output folder could not be created")
        moduleDecompileStats.ElapsedSeconds = os.clock() - decompileStartedAt
        table.clear(moduleScriptQueue)
        return
    end

    local total = #moduleScriptQueue
    local nextIndex = 0
    local completed = 0
    local activeWorkers = 0
    local timeoutCount = 0
    local abortRequested = false
    local workerCount = math.max(1, math.min(total, math.floor(tonumber(CONFIG.ModuleDecompilerWorkers) or 1)))
    local progressEvery = math.max(1, math.floor(tonumber(CONFIG.ModuleDecompilerProgressEvery) or 10))
    local checkpointEvery = math.max(1, math.floor(tonumber(CONFIG.ModuleDecompilerCheckpointEvery) or 25))
    local timeoutSeconds = math.max(0.1, tonumber(CONFIG.ModuleDecompilerTimeout) or 10)
    local abortAfterTimeouts = math.max(1, math.floor(tonumber(CONFIG.ModuleDecompilerAbortAfterTimeouts) or workerCount))

    F.log("ModuleScript decompile candidates:", total, "workers:", workerCount, "timeout:", timeoutSeconds)

    for _ = 1, workerCount do
        activeWorkers = activeWorkers + 1
        task.spawn(function()
            local workerOk, workerError = pcall(function()
                while not abortRequested do
                    nextIndex = nextIndex + 1
                    local index = nextIndex
                    if index > total then
                        break
                    end

                    local entry = moduleScriptQueue[index]
                    moduleDecompileStats.Attempted = moduleDecompileStats.Attempted + 1
                    local finished, result, err = F.runModuleDecompileWithTimeout(entry, timeoutSeconds)

                    if not finished then
                        local record = entry and entry.Record or nil
                        local object = entry and entry.Object or nil
                        if record then
                            record.Decompile = {
                                Status = "TimedOut",
                                Reason = F.compactDecompilerError(err),
                                BytecodeFile = record.Bytecode and record.Bytecode.File or nil
                            }
                        end
                        moduleDecompileStats.Failed = moduleDecompileStats.Failed + 1
                        moduleDecompileStats.TimedOut = moduleDecompileStats.TimedOut + 1
                        timeoutCount = timeoutCount + 1
                        F.recordWarning("ModuleDecompileTimeout", object, err)
                        if timeoutCount >= abortAfterTimeouts then
                            abortRequested = true
                        end
                    elseif err then
                        F.applyModuleDecompileResult(entry, {
                            Status = "Failed",
                            Reason = F.compactDecompilerError(err)
                        })
                    else
                        F.applyModuleDecompileResult(entry, result)
                    end

                    completed = completed + 1
                    if completed % progressEvery == 0 or completed == total then
                        F.log("ModuleScripts decompiled:", completed, "/", total,
                            "success:", moduleDecompileStats.Succeeded, "failed:", moduleDecompileStats.Failed)
                    end

                    if scriptsDocument and completed % checkpointEvery == 0 then
                        pcall(function()
                            F.writeJSONDocument(SCRIPTS_FILE, scriptsDocument, "scripts_checkpoint.json", nil, false)
                            checkpointStage("decompile_modules")
                        end)
                    end

                    task.wait()
                end
            end)

            if not workerOk then
                F.recordWarning("ModuleDecompileWorker", nil, "worker crashed: " .. tostring(workerError))
                abortRequested = true
            end
            activeWorkers = activeWorkers - 1
        end)
    end

    while activeWorkers > 0 do
        task.wait(0.05)
    end

    if abortRequested then
        local reason = "module decompilation aborted after " .. tostring(timeoutCount) .. " timeout(s); remaining modules skipped"
        F.markQueuedModulesSkipped(reason, nextIndex + 1, true)
        F.recordWarning("ModuleDecompileCircuitBreaker", nil, reason)
    end

    moduleDecompileStats.ElapsedSeconds = os.clock() - decompileStartedAt
    table.clear(moduleScriptQueue)
    F.releaseTemporaryMemory()
end

-- Universal completeness report. It distinguishes unavailable server source,
-- unsupported executor APIs, decompiler failures and successfully captured code.
function F.buildSourceCoverageDocument()
    local rows, counts = {}, {
        Total = 0, ClientExecutable = 0, RunContextClient = 0,
        Succeeded = 0, Failed = 0, Skipped = 0, TimedOut = 0,
        NotRequested = 0, ByteFall = 0, ExecutorDecompile = 0
    }
    for _, bucket in pairs(scriptIndex) do
        for _, entry in ipairs(bucket) do
            counts.Total = counts.Total + 1
            if entry.ClientExecutable then counts.ClientExecutable = counts.ClientExecutable + 1 end
            if entry.ClassName == "Script" and entry.ClientExecutable then
                counts.RunContextClient = counts.RunContextClient + 1
            end
            local result = entry.Decompile
            local status = result and result.Status or "NotRequested"
            counts[status] = (counts[status] or 0) + 1
            if result and result.Method and counts[result.Method] ~= nil then
                counts[result.Method] = counts[result.Method] + 1
            end
            rows[#rows + 1] = {
                Id = entry.Id, ClassName = entry.ClassName,
                Path = entry.Path, RunContext = entry.RunContext,
                ClientExecutable = entry.ClientExecutable,
                Status = status,
                Method = result and result.Method,
                File = result and result.File,
                BytecodeFile = entry.Bytecode and entry.Bytecode.File or nil,
                ActorContext = entry.ActorContext,
                OutsideGame = entry.OutsideGame,
                DiscoverySources = entry.DiscoverySources,
                Reason = result and result.Reason
            }
        end
    end
    table.sort(rows, function(a, b)
        if a.Path ~= b.Path then return a.Path < b.Path end
        return a.Id < b.Id
    end)
    return {
        SchemaVersion = SCHEMA_VERSION, DumpId = currentDumpId,
        Counts = counts, Scripts = rows,
        Notes = {
            "This report covers only Instances visible to the current client.",
            "A Script with RunContext=Client is a client decompilation candidate.",
            "Server or legacy Script source is not exposed by normal client bytecode APIs.",
            "A missing or failed decompilation is not proof of source virtualization.",
            "ExecutorDecompile indicates the optional local decompile() fallback."
        }
    }
end

checkpointStage = function(stage)
    local changed = currentStage ~= stage
    if changed then
        local elapsed = os.clock() - started
        if progressLastStage then
            F.log(string.format("Stage %s completed after %.1fs (%d nodes)", progressLastStage, elapsed, nodeCount))
        end
        F.log(string.format("Stage: %s | %.1fs | %d nodes", tostring(stage), elapsed, nodeCount))
        progressLastStage = stage
    end
    currentStage = stage
    if selectionStatus and selectionStatus.Parent then
        selectionStatus.Text = "Stage: " .. tostring(stage) .. " · " .. OUTPUT_FOLDER
    end

    if not currentDumpId or not capabilities.writefile then
        return
    end

    local checkpoint = {
        Schema = SCHEMA_NAME,
        SchemaVersion = SCHEMA_VERSION,
        DumpId = currentDumpId,
        Complete = false,
        Status = "InProgress",
        Stage = currentStage,
        GeneratedAtUnix = os.time(),
        Stats = {
            TraversedDescendants = nodeCount,
            RegisteredIds = nextInstanceId,
            Errors = #errors,
            Warnings = #warnings,
            ModuleDecompileQueued = moduleDecompileStats.Queued,
            ModuleDecompileAttempted = moduleDecompileStats.Attempted,
            ModuleDecompileSucceeded = moduleDecompileStats.Succeeded,
            ModuleDecompileFailed = moduleDecompileStats.Failed,
            ModuleDecompileTimedOut = moduleDecompileStats.TimedOut,
            ModuleDecompileIgnored = moduleDecompileStats.Ignored
        }
    }

    local encoded = F.encodeJSON(checkpoint, "manifest_checkpoint.json")
    F.writeSafe(MANIFEST_FILE, encoded)
    if flushRecovery then flushRecovery(true) end
    if writeDiagnostics then writeDiagnostics("InProgress") end
end

function F.fileNameFromPath(path)
    return string.match(path, "[^/]+$") or path
end

function F.writeJSONDocument(path, data, label, writtenFiles, required, quietSuccess)
    local encoded, encodeSuccess = F.encodeJSON(data, label)
    local bytes = #encoded
    local writeSuccess = F.writeSafe(path, encoded)
    local success = encodeSuccess and writeSuccess

    if not quietSuccess or not success then
        F.log(string.format("File: %s | %.1f KB | %s", F.fileNameFromPath(path), bytes / 1024,
            success and "OK" or "FAILED"))
    end
    if writtenFiles then
        table.insert(writtenFiles, {
            File = path:sub(1,#OUTPUT_FOLDER+1)==OUTPUT_FOLDER.."/" and path:sub(#OUTPUT_FOLDER+2) or F.fileNameFromPath(path),
            Bytes = bytes,
            Encoded = encodeSuccess,
            Written = writeSuccess,
            Success = success,
            Required = required ~= false
        })
    end

    return success, bytes
end

function F.releaseTemporaryMemory()
    if type(collectgarbage) == "function" then
        pcall(collectgarbage, "collect")
    end
end

function F.writeTextDocument(path, contents, writtenFiles, required)
    local bytes = #contents
    local success = F.writeSafe(path, contents)

    F.log(string.format("File: %s | %.1f KB | %s", F.fileNameFromPath(path), bytes / 1024,
        success and "OK" or "FAILED"))
    if writtenFiles then
        table.insert(writtenFiles, {
            File = F.fileNameFromPath(path),
            Bytes = bytes,
            Success = success,
            Required = required ~= false
        })
    end

    return success, bytes
end

function F.backfillRuntimeIds()
    if not snapshotFinalized then
        return
    end

    local pathToId = {}
    local duplicatePaths = {}

    for id, meta in pairs(instanceMetaById) do
        local path = meta and meta.Path
        if path then
            if pathToId[path] ~= nil then
                duplicatePaths[path] = true
                pathToId[path] = nil
            elseif not duplicatePaths[path] then
                pathToId[path] = id
            end
        end
    end

    local function backfillReference(reference)
        if type(reference) ~= "table" or reference.Id ~= nil then
            return
        end

        local path = reference.Path
        if path and not duplicatePaths[path] then
            reference.Id = pathToId[path]
        end
    end

    for _, record in ipairs(runtimeEventRecords) do
        if record.RemoteId == nil then
            local path = record.Path or record.SnapshotPath
            if path and not duplicatePaths[path] then
                record.RemoteId = pathToId[path]
            end
        end

        backfillReference(record.Caller)
    end

    for _, record in ipairs(runtimeAttributeRecords) do
        if record.Id == nil then
            local path = record.Path or record.SnapshotPath
            if path and not duplicatePaths[path] then
                record.Id = pathToId[path]
            end
        end
    end

    for _, record in ipairs(guiCapture.Records) do
        if record.Id == nil then
            local path = record.Path
            if path and not duplicatePaths[path] then record.Id = pathToId[path] end
        end
    end

    for _, record in ipairs(runtimeValueRecords) do
        if record.Id == nil then
            local path = record.Path or record.SnapshotPath
            if path and not duplicatePaths[path] then
                record.Id = pathToId[path]
            end
        end
    end

    for _, record in ipairs(runtimeCharacterRecords) do
        backfillReference(record.Object)
        backfillReference(record.Character)

        if record.Humanoid and record.Humanoid.Id == nil then
            local path = record.Humanoid.Path
            if path and not duplicatePaths[path] then
                record.Humanoid.Id = pathToId[path]
            end
        end

        if record.Root and record.Root.Id == nil then
            local path = record.Root.Path
            if path and not duplicatePaths[path] then
                record.Root.Id = pathToId[path]
            end
        end
    end
end

function F.makeRuntimeEventDocument(records, category)
    return {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeTrace,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        Category = category,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Total = #records,
        DroppedDueToCategoryCap = category
            and runtimeEventCategoryDropped[category]
            or nil,
        Events = records
    }
end

flushRuntimeTrace = function()
    if not SELECTION.Runtime or not capabilities.writefile then
        return
    end

    F.pruneRuntimeCaches(true)
    F.backfillRuntimeIds()

    local eventsDocument = F.makeRuntimeEventDocument(runtimeEventRecords, nil)
    eventsDocument.CategoryTotals = {
        RemoteEvent = #runtimeEventCategoryRecords.RemoteEvent,
        UnreliableRemoteEvent = #runtimeEventCategoryRecords.UnreliableRemoteEvent,
        RemoteFunction = #runtimeEventCategoryRecords.RemoteFunction,
        Other = #runtimeEventCategoryRecords.Other
    }
    eventsDocument.CategoryDroppedDueToCap = runtimeEventCategoryDropped

    local valuesDocument = {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeTrace,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Total = #runtimeValueRecords,
        Changes = runtimeValueRecords
    }

    local attributesDocument = {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeTrace,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Total = #runtimeAttributeRecords,
        Changes = runtimeAttributeRecords
    }

    local characterDocument = {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeTraceCharacter,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        SampleInterval = CONFIG.RuntimeCharacterSampleInterval,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Total = #runtimeCharacterRecords,
        Records = runtimeCharacterRecords
    }

    local logsDocument = {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeCaptureLogs,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Total = #runtimeLogRecords,
        Records = runtimeLogRecords
    }

    local timelineDocument = {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeTrace,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Total = #runtimeTimelineRecords,
        Timeline = runtimeTimelineRecords
    }

    local disconnectDocument = {
        DumpId = currentDumpId,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        ErrorMessages = runtimeErrorRecords
    }

    local hooksDocument = {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeTraceHookDiagnostics,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Total = #runtimeHookState.HookRecords,
        Records = runtimeHookState.HookRecords
    }

    local hookIntegrityDocument = {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeTraceHookDiagnostics,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Baseline = runtimeHookState.HookIntegrityBaseline,
        LastSnapshot = runtimeHookState.HookIntegrityLast,
        Total = #runtimeHookState.HookIntegrityRecords,
        Records = runtimeHookState.HookIntegrityRecords
    }

    F.writeSafe(RUNTIME_FILES.Events, F.encodeJSON(eventsDocument, "runtime_events.json"))
    F.writeSafe(
        RUNTIME_FILES.EventsRemoteEvent,
        F.encodeJSON(
            F.makeRuntimeEventDocument(runtimeEventCategoryRecords.RemoteEvent, "RemoteEvent"),
            "runtime_events_remote_event.json"
        )
    )
    F.writeSafe(
        RUNTIME_FILES.EventsUnreliableRemoteEvent,
        F.encodeJSON(
            F.makeRuntimeEventDocument(runtimeEventCategoryRecords.UnreliableRemoteEvent, "UnreliableRemoteEvent"),
            "runtime_events_unreliable_remote_event.json"
        )
    )
    F.writeSafe(
        RUNTIME_FILES.EventsRemoteFunction,
        F.encodeJSON(
            F.makeRuntimeEventDocument(runtimeEventCategoryRecords.RemoteFunction, "RemoteFunction"),
            "runtime_events_remote_function.json"
        )
    )
    F.writeSafe(
        RUNTIME_FILES.EventsOther,
        F.encodeJSON(
            F.makeRuntimeEventDocument(runtimeEventCategoryRecords.Other, "Other"),
            "runtime_events_other.json"
        )
    )
    if CONFIG.VisualCapture then
        F.writeSafe(
            RUNTIME_VISUAL_ASSETS_FILE,
            F.encodeJSON(F.buildVisualDocument(visualDynamicRecords, true), "runtime_visual_assets.json")
        )
    end
    F.writeSafe(RUNTIME_FILES.Gui, F.encodeJSON({
        DumpId = currentDumpId, Enabled = CONFIG.RuntimeTraceGui,
        RollingWindow = true, WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        Total = #guiCapture.Records, Changes = guiCapture.Records
    }, "runtime_gui.json"))
    F.writeSafe(RUNTIME_FILES.Values, F.encodeJSON(valuesDocument, "runtime_values.json"))
    F.writeSafe(RUNTIME_FILES.Attributes, F.encodeJSON(attributesDocument, "runtime_attributes.json"))
    F.writeSafe(RUNTIME_FILES.Character, F.encodeJSON(characterDocument, "runtime_character.json"))
    F.writeSafe(RUNTIME_FILES.Logs, F.encodeJSON(logsDocument, "runtime_logs.json"))
    F.writeSafe(RUNTIME_FILES.Timeline, F.encodeJSON(timelineDocument, "runtime_timeline.json"))
    F.writeSafe(RUNTIME_FILES.Disconnect, F.encodeJSON(disconnectDocument, "runtime_disconnect.json"))
    F.writeSafe(RUNTIME_FILES.Hooks, F.encodeJSON(hooksDocument, "runtime_hooks.json"))
    F.writeSafe(
        RUNTIME_FILES.HookIntegrity,
        F.encodeJSON(hookIntegrityDocument, "runtime_hook_integrity.json")
    )

    runtimeHookState.LastFlushAt = os.clock()
    runtimeHookState.MutationsSinceFlush = 0
end

function F.stopRuntimeTrace()
    runtimeTraceActive = false
    F.V38.stopRuntime()
    runtimeHookState.Active = false

    F.disconnectConnections(runtimeCharacterConnections)
    F.disconnectConnections(runtimeConnections)

    flushRuntimeTrace()
end

function F.finishRuntimeTraceAfterSnapshot()
    local C = F.Capture39
    if not CONFIG.RuntimeTrace and not SELECTION.AvatarInspection then return end
    local postSeconds = math.max(0, tonumber(CONFIG.RuntimeTracePostSeconds) or 0)
    C.prepareCandidates()
    runtimeStartedAt = os.clock()
    C.deadline = runtimeStartedAt + postSeconds
    F.log(string.format("Runtime capture: %gs after static snapshot", postSeconds))
    if postSeconds > 0 then
        -- Stop acquisition at the configured deadline, independently of archive draining.
        task.delay(postSeconds, function()
            runtimeTraceActive = false
            runtimeHookState.Active = false
            C.stopping = true
        end)
        C.start()
        if CONFIG.RuntimeTrace and os.clock() < C.deadline then F.startRuntimeTrace() end
        if SELECTION.AvatarInspection and os.clock() < C.deadline then F.startAvatarInspection() end
        local nextReport = 0
        while os.clock() < C.deadline and not runtimeHookState.Frozen do
            local elapsed = os.clock() - runtimeStartedAt
            if elapsed >= nextReport then
                local remaining = math.max(0, math.ceil(C.deadline - os.clock()))
                F.log(string.format("Runtime: %ds left | %d events | %d queued", remaining, #runtimeEventRecords, C.pending or 0))
                if selectionStatus and selectionStatus.Parent then selectionStatus.Text = string.format("Runtime: %ds left", remaining) end
                nextReport = elapsed + 3
            end
            task.wait(math.min(0.1, math.max(0, C.deadline - os.clock())))
        end
    end
    C.captureElapsed = math.min(postSeconds, math.max(0, os.clock() - runtimeStartedAt))
    C.stopping = true
    runtimeTraceActive = false
    runtimeHookState.Active = false
    if SELECTION.AvatarInspection then F.finishAvatarInspection() end
    if CONFIG.RuntimeTrace then F.stopRuntimeTrace() end
    C.stop()

    if runtimeHookState.Frozen then
        print(
            "runtime trace frozen:",
            runtimeHookState.FreezeInfo and runtimeHookState.FreezeInfo.Reason or "unknown reason"
        )
    end

    print(
        "runtime trace finished:",
        #runtimeEventRecords,
        "remote calls/events,",
        #runtimeValueRecords,
        "value changes,",
        #runtimeAttributeRecords,
        "attribute changes,",
        #runtimeCharacterRecords,
        "character records,",
        #runtimeHookState.HookRecords,
        "hook observations,",
        #runtimeHookState.HookIntegrityRecords,
        "hook integrity records"
    )
end

function F.prepareSelectedSnapshotNodes()
    selectedSnapshotNodes = nil
    if SELECTION.Structure then return end
    local allowed = setmetatable({ [game] = true }, { __mode = "k" })
    local function hasAttributes(object)
        local ok, attrs = pcall(function() return object:GetAttributes() end)
        if not ok then
            F.recordError("GetAttributes", object, attrs)
            return false
        end
        return next(attrs) ~= nil
    end
    local childrenOk, children = pcall(function() return game:GetChildren() end)
    if not childrenOk then error("Cannot scan game children: " .. tostring(children)) end
    local stack = children
    local seen = setmetatable({}, { __mode = "k" })
    local visited = 0
    while #stack > 0 do
        local object = stack[#stack]
        stack[#stack] = nil
        if not seen[object] then
            seen[object] = true
            local className = F.safeClassName(object)
            local parentOk, parent = pcall(function() return object.Parent end)
            local isIgnored = (object == selectionGui)
                or (CONFIG.SkipEngineInternals and parentOk and parent == game
                    and (F.safeName(object) == "CoreGui" or F.safeName(object) == "CorePackages"))
            if not isIgnored then
                local matched = (SELECTION.GUI and F.GUI_CLASSES[className])
                    or (SELECTION.InteractionResearch and (REMOTE_BUCKETS[className]
                        or SCRIPT_BUCKETS[className] or INTERACTION_CLASSES[className]
                        or RESEARCH_INTERACTION_SIGNALS[className] or className == "Tool"))
                    or (SELECTION.Remotes and REMOTE_BUCKETS[className])
                    or ((SELECTION.Scripts or SELECTION.LocalSources or SELECTION.ModuleSources)
                        and SCRIPT_BUCKETS[className])
                    or (SELECTION.Values and (F.classIsA(object, className, "ValueBase")
                        or hasAttributes(object)))
                    or (SELECTION.PlayersTools and
                        (className == "Player" or className == "PlayerGui" or className == "Backpack"
                        or className == "Tool" or className == "Humanoid" or className == "StarterGear"))
                    or (SELECTION.Visuals and F.isVisualAsset(object, className))
                if matched then
                    local ancestor = object
                    while ancestor and ancestor ~= game and not allowed[ancestor] do
                        allowed[ancestor] = true
                        local ok, parent = pcall(function() return ancestor.Parent end)
                        ancestor = ok and parent or nil
                    end
                end
                local ok, descendants = pcall(function() return object:GetChildren() end)
                if ok then
                    for i = 1, #descendants do stack[#stack + 1] = descendants[i] end
                end
            end
        end
        visited = visited + 1
        if visited % 256 == 0 then
            local now = os.clock()
            if now - lastSelectionYield >= (CONFIG.MaxSelectionSliceSeconds or 0.013) then
                if now - progressLastLoggedAt >= (CONFIG.ProgressLogEverySeconds or 2) then
                    F.log(string.format("Selecting nodes: %d scanned | %.1fs", visited, now - started))
                    progressLastLoggedAt = now
                    if selectionStatus and selectionStatus.Parent then
                        selectionStatus.Text = string.format("Selecting: %d inspected", visited)
                    end
                end
                task.wait()
                lastSelectionYield = os.clock()
            end
        end
    end
    selectedSnapshotNodes = allowed
end

local activeRegistry
local activeRegistryToken

-- Read-only, client-visible capture. No forced streaming, preloading or asset permission bypass.
F.Capture39 = {}
function F.installCapture39()
    local C = F.Capture39
    local function now() return C.deadline and math.max(0, math.min(os.clock(), C.deadline) - runtimeStartedAt) or 0 end
    local function capturing() return C.active and not C.stopping and os.clock() < (C.deadline or 0) end
    local invalidReads={}
    local function read(o,k)
        if not o then return nil end
        local cl=o.ClassName; local invalid=invalidReads[cl]
        if invalid and invalid[k] then return nil end
        local ok,v=pcall(function() return o[k] end)
        if ok then return v end
        if type(v)=='string' and (v:find('not a valid member',1,true) or v:find('is not a valid member',1,true)) then
            invalid=invalid or {}; invalidReads[cl]=invalid; invalid[k]=true
        end
    end
    local function ref(o) if typeof(o)=="Instance" then return F.makeInstanceReference(o,true) end end
    local function props(o, keys)
        local out={}
        for _,k in ipairs(keys) do local v=read(o,k); if v~=nil then local ok,x=pcall(serializeValue,v); if ok then out[k]=x end end end
        return out
    end
    local function id(o) return F.assignInstanceId(o) end
    local function equal(a,b)
        if a==b then return true end
        if type(a)~='table' or type(b)~='table' then return false end
        for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
        for k in pairs(b) do if a[k]==nil then return false end end
        return true
    end
    -- Existing UI choices are the only source of capture policy.
    function C.makePolicy(selection)
        local structure=selection.Structure==true
        local visuals=selection.Visuals==true
        local players=selection.PlayersTools==true or selection.AvatarInspection==true
        local runtime=CONFIG.RuntimeTrace==true
        local gui=selection.GUI==true
        local values=selection.Values==true
        return {Structure=structure, Streaming=structure, References=structure, Physics=structure, Terrain=structure and CONFIG.CaptureTerrainVoxels,
            Animations=visuals or players or runtime, Playback=visuals or players or runtime,
            Rig=players, Audio=visuals, Assets=visuals, Gui=gui, States=values,
            Inputs=runtime, Runtime=runtime, Transient=structure or runtime,
            RuntimeOnly=runtime and not (structure or visuals or players or gui or values or selection.Scripts or selection.LocalSources or selection.ModuleSources or selection.Remotes or selection.InteractionResearch),
            Scripts=selection.Scripts==true or selection.LocalSources==true or selection.ModuleSources==true,
            Remotes=selection.Remotes==true, Research=selection.InteractionResearch==true,
            Players=players, Visuals=visuals,
            Enabled=structure or visuals or players or runtime or gui or values}
    end
    -- Fast class rejection precedes identifiers, properties, serialization and connections.
    local function classify(o,initial)
        local p=C.policy; local cl=o.ClassName
        local anim=p.Animations and (cl=='Animation' or cl=='Animator' or cl=='Humanoid' or cl=='HumanoidDescription')
        local audio=p.Audio and (cl=='Sound' or cl=='Wire' or cl=='SoundGroup' or cl:match('^Audio')~=nil or o:IsA('SoundEffect'))
        local gui=p.Gui and (F.GUI_CLASSES[cl] or o:IsA('UIComponent'))
        local assets=p.Assets and F.V38.AssetFields[cl]~=nil and (not initial or not o:IsA('BasePart') or read(o,'Anchored')==false)
        local part=p.Physics and o:IsA('BasePart') and (not initial or read(o,'Anchored')==false)
        local constraint=p.Physics and (o:IsA('Constraint') or o:IsA('JointInstance') or cl=='WeldConstraint') and (not initial or cl~='WeldConstraint')
        local joint=p.Rig and (cl=='Motor6D' or cl=='Bone')
        local input=p.Inputs and (cl=='InputContext' or cl=='InputAction' or cl=='InputBinding')
        local states=false
        if p.States then
            states=o:IsA('ValueBase') or cl=='Tool' or cl=='ScreenGui' or cl=='Player' or cl=='Humanoid'
            if not states then local ok,attrs=pcall(o.GetAttributes,o); states=ok and next(attrs)~=nil end
        end
        local player=p.Players and (cl=='Player' or cl=='Tool' or cl=='Backpack' or cl=='Accessory')
        local script=p.Scripts and SCRIPT_BUCKETS[cl]~=nil
        local remote=p.Remotes and REMOTE_BUCKETS[cl]~=nil
        local relevant=anim or audio or gui or assets or part or constraint or joint or input or states or player or script or remote
        local life=(not initial and p.Transient) or (initial and relevant and p.Transient)
        if not (life or anim or audio or gui or assets or part or constraint or joint or input or states) then return nil end
        return {Class=cl, Animation=anim, Audio=audio, Gui=gui, Assets=assets, Part=part, Constraint=constraint, Joint=joint, Input=input, State=states, Lifecycle=life}
    end
    C.classify=classify
    -- Budget cooperative scans using measured frame duration. Event callbacks do not yield.
    local function frameBudget()
        local dt=C.frameSeconds or 1/60
        if dt>1/25 then return 0.0015 end
        if dt>1/40 then return 0.0025 end
        if dt>1/55 then return 0.004 end
        return 0.007
    end
    local function budget()
        local started=os.clock()
        return function()
            if os.clock()-started>=frameBudget() then task.wait(); started=os.clock() end
        end
    end
    local function norm(v) if v==nil then return nil end; local s=tostring(v); local n=s:match('^rbxassetid://(%d+)$') or s:match('[?&]id=(%d+)') or s:match('^%s*(%d+)%s*$'); if n and tonumber(n)>0 then return n end end
    local function count(t) local n=0; for _ in pairs(t) do n+=1 end; return n end
    local function estimatedBytes(value,remaining,depth,seen)
        local kind=type(value)
        if kind=='string' then return #value*2+2 end
        if kind~='table' then return 24 end
        if depth>24 or seen[value] then return remaining+1 end
        seen[value]=true
        local size=2
        for k,v in pairs(value) do
            size+=estimatedBytes(k,remaining-size,depth+1,seen)+estimatedBytes(v,remaining-size,depth+1,seen)+3
            if size>remaining then break end
        end
        seen[value]=nil
        return size
    end
    local function emit(category,row)
        if not capturing() and not C.finalizing then return nil end
        if C.pending >= CONFIG.CaptureMaxPendingRecords or C.accepted >= CONFIG.CaptureMaxArchivedRecords then
            C.dropped[category]=(C.dropped[category] or 0)+1
            return nil
        end
        local size=estimatedBytes(row,CONFIG.CaptureMaxRecordBytes,0,{})
        if size>CONFIG.CaptureMaxRecordBytes or C.pendingBytes+size>CONFIG.CaptureMaxPendingBytes or C.acceptedBytes+size>CONFIG.CaptureMaxArchiveBytes then
            C.dropped[category]=(C.dropped[category] or 0)+1
            return nil
        end
        local b=C.buffers[category]
        if not b then b={Rows={},Sizes={},Head=1,Tail=0,Parts={},Total=0,Failed=0,FirstPending=now()}; C.buffers[category]=b; C.categories[#C.categories+1]=category end
        if b.Head>b.Tail then b.FirstPending=now() end
        row.Time=row.Time or now(); b.Total+=1; b.Tail+=1; b.Rows[b.Tail]=row; C.pending+=1; C.accepted+=1
        b.Sizes[b.Tail]=size; C.pendingBytes+=size; C.acceptedBytes+=size
        C.peakPendingBytes=math.max(C.peakPendingBytes,C.pendingBytes)
        C.peakPending=math.max(C.peakPending,C.pending)
        return b.Total
    end
    local function pending(b) return b.Tail-b.Head+1 end
    local function chunkSize(category) return (category=='references' or category=='states' or category=='availability') and 2048 or 1024 end
    function C.flush(category)
        local b=C.buffers[category]; if not b or pending(b)==0 or b.Writing then return false end
        b.Writing=true
        local n=math.min(pending(b),chunkSize(category)); local batch={}; local batchBytes=0
        for i=1,n do
            local index=b.Head+i-1; local size=b.Sizes[index] or 0
            if i>1 and batchBytes+size>2*1024*1024 then break end
            batch[i]=b.Rows[index]; batchBytes+=size
        end
        n=#batch
        local name='capture_segments/'..category..'_'..string.format('%06d',#b.Parts+1)..'.json'
        local called,ok,bytes=pcall(F.writeJSONDocument,OUTPUT_FOLDER..'/'..name,{DumpId=currentDumpId,Records=batch},name,nil,false,true)
        if called and ok then
            b.Parts[#b.Parts+1]={File=name,Count=n,FirstRecord=b.Total-pending(b)+1,Bytes=bytes}
            for i=b.Head,b.Head+n-1 do b.Rows[i]=nil; b.Sizes[i]=nil end
            C.pendingBytes=math.max(0,C.pendingBytes-batchBytes)
            b.Head+=n; C.pending-=n; C.segmentWrites+=1; C.segmentBytes+=(bytes or 0)
            if b.Head>b.Tail then b.Rows={}; b.Sizes={}; b.Head=1; b.Tail=0 end
        else b.Failed+=1; b.RetryAt=now()+3 end
        b.Writing=false
        return called and ok
    end
    local function pumpWriter(t)
        if #C.categories==0 then return end
        local startedWrite=os.clock()
        local maxBatches=(C.pending>=6000 or C.pendingBytes>=12*1024*1024) and 8 or 3
        local written=0
        for _=1,#C.categories*maxBatches do
            C.writerCursor=C.writerCursor%#C.categories+1
            local category=C.categories[C.writerCursor]; local b=C.buffers[category]
            if pending(b)>0 and t>=(b.RetryAt or 0) and (pending(b)>=chunkSize(category) or t-b.FirstPending>=3 or C.pending>=4000 or C.pendingBytes>=8*1024*1024) then
                if C.flush(category) then written+=1 end
            end
            if written>=maxBatches or os.clock()-startedWrite>=0.012 then break end
        end
    end
    C.emit=emit
    local function document(category)
        local b=C.buffers[category]; local rows={}
        if not b then return {DumpId=currentDumpId,Total=0,Segments={},Records=rows,FailedSegmentWrites=0,Dropped=C.dropped[category] or 0} end
        for i=b.Head,b.Tail do rows[#rows+1]=b.Rows[i] end
        return {DumpId=currentDumpId,Total=b.Total,Segments=b.Parts,Records=rows,FailedSegmentWrites=b.Failed,Dropped=C.dropped[category] or 0}
    end
    C.document=document
    local function connect(o,event,fn,list)
        local s=read(o,event); if typeof(s)~='RBXScriptSignal' then return end
        local ok,c=pcall(function() return s:Connect(function(...) if capturing() then local good,err=pcall(fn,...); if not good then C.errors[event]=(C.errors[event] or 0)+1 end end end) end)
        if ok then list[#list+1]=c end
    end
    local function changed(o,k,fn,list)
        local ok,s=pcall(function() return o:GetPropertyChangedSignal(k) end)
        if ok then local yes,c=pcall(function() return s:Connect(function() if capturing() then local good=pcall(fn); if not good then C.errors[k]=(C.errors[k] or 0)+1 end end end) end); if yes then list[#list+1]=c end end
    end
    local function disconnect(list) for _,c in ipairs(list or {}) do pcall(function() c:Disconnect() end) end end
    local function context(o)
        local p=o; local rig,tool,animator,humanoid,player
        while p and p~=game do
            if not animator and p:IsA('Animator') then animator=p end
            if not tool and p:IsA('Tool') then tool=p end
            if p:IsA('Model') and not rig then local h=p:FindFirstChildOfClass('Humanoid'); local a=p:FindFirstChildOfClass('AnimationController'); if h or a then rig=p; humanoid=h; player=Players:GetPlayerFromCharacter(p) end end
            if p:IsA('Player') then player=player or p end
            p=p.Parent
        end
        local animators={}
        if rig then for _,child in ipairs(rig:GetChildren()) do if child:IsA('Humanoid') or child:IsA('AnimationController') then for _,a in ipairs(child:GetChildren()) do if a:IsA('Animator') then animators[#animators+1]=ref(a); animator=animator or a end end end end end
        return {Rig=ref(rig),Animator=ref(animator),Animators=animators,Tool=ref(tool),Player=ref(player),Humanoid=ref(humanoid),FirstPerson=workspace.CurrentCamera and o:IsDescendantOf(workspace.CurrentCamera) or false},humanoid,rig
    end
    local function catalog(map,asset,o,source,extra,ctx)
        local n=norm(asset); if not n then return end
        local e=map[n]; if not e then e={Id=n,FirstSeen=now(),LastSeen=now(),Sources={},Contexts={},Reproductions=0,AlreadyPlaying=0,ObservedDuration=0}; map[n]=e end
        e.LastSeen=now(); local r=ref(o); local sk=tostring(r and r.Id or 0)..'|'..source
        local c=ctx or context(o); if not e.Sources[sk] then e.Sources[sk]={Instance=r,Source=source,Context=c,Properties=extra,FirstSeen=now()} end; e.Sources[sk].LastSeen=now(); if extra then e.Sources[sk].Properties=extra end
         local ck=tostring(c.Rig and c.Rig.Id or 0)..'|'..tostring(c.Player and c.Player.Id or 0)..'|'..tostring(c.Animator and c.Animator.Id or 0)..'|'..tostring(c.Tool and c.Tool.Id or 0)
        e.Contexts[ck]=c; return e
    end
    local trackKeys={'IsPlaying','TimePosition','Length','Speed','WeightCurrent','WeightTarget','Priority','Looped','Name'}
    local function trackState(t,h) local p=props(t,trackKeys); local priority=read(t,'Priority'); p.Priority=priority and tostring(priority) or nil; if h then local ok,s=pcall(function() return h:GetState() end); if ok then p.HumanoidState=tostring(s) end end; return p end
    local function finishTrack(t,reason)
        local a=C.tracks[t]; if not a then return end
        local s=trackState(t,a.humanoid); local last=a.last or s; local duration=now()-a.start; local length=tonumber(last.Length) or 0; local position=a.lastPlayingPosition or tonumber(last.TimePosition) or 0
        if a.entry then a.entry.ObservedDuration+=duration end
        emit('playback',{Event='Finalized',PlaybackId=a.playback,Track=ref(t),Animator=ref(a.animator),AssetId=a.asset,Reason=reason,ObservedDuration=duration,StoppedAt=a.stopped,EffectiveEndAt=now(),ExpectedClipLength=length,ExpectedAtInitialSpeed=a.expected,LastPlayingPosition=position,EarlyEndCandidate=not last.Looped and length>0 and ((a.initialSpeed or 0)>=0 and position<length-0.1 or (a.initialSpeed or 0)<0 and position>0.1) and reason~='CaptureEnded' and not a.already,State=s,Loops=a.loops,ObservedFromStart=not a.already})
        disconnect(a.connections); C.tracks[t]=nil; if not runtimeTraceActive then F.V38.releaseObserver(t) end
    end
    local function beginTrack(t,animator,already)
        if C.tracks[t] then if already then return end; finishTrack(t,'Replay') end
        local animation=read(t,'Animation'); local asset=animation and read(animation,'AnimationId'); local ctx,h,rig=context(animator); ctx.Animator=ref(animator)
        local e=catalog(C.animations,asset,animation or t,'Playback',nil,ctx)
        if e then if already then e.AlreadyPlaying+=1 else e.Reproductions+=1 end end
        C.playbackCounter+=1; local s=trackState(t,h); local speed=math.abs(tonumber(s.Speed) or 0); local a={playback=C.playbackCounter,animator=animator,humanoid=h,rig=rig,entry=e,asset=norm(asset),start=now(),last=s,lastPlayingPosition=s.TimePosition,next=0,fastUntil=now()+0.6,loops=0,connections={},already=already,initialSpeed=tonumber(s.Speed) or 0,expected=speed>0 and (tonumber(s.Length) or 0)>0 and (tonumber(s.Length) or 0)/speed or nil}; C.tracks[t]=a
        local overlaps={}; for ot,other in pairs(C.tracks) do if ot~=t and other.animator==animator and other.last.Priority==s.Priority then overlaps[#overlaps+1]=other.playback end end
        emit('playback',{Event=already and 'AlreadyPlaying' or 'Started',PlaybackId=a.playback,Track=ref(t),Animator=ref(animator),AssetId=a.asset,Context=ctx,State=s,SamePriority=overlaps})
        connect(t,'DidLoop',function() a.loops+=1; emit('playback',{Event='Loop',PlaybackId=a.playback,State=trackState(t,h)}) end,a.connections)
        connect(t,'Stopped',function() emit('playback',{Event='Stopped',PlaybackId=a.playback,State=trackState(t,h)}); a.fastUntil=now()+0.7; a.stopped=now() end,a.connections)
        connect(t,'Ended',function() finishTrack(t,'Ended') end,a.connections)
        -- Also works in snapshot-only modes, without requiring the legacy runtime observer.
        F.V38.discoverAnimationMarkers(t,function(event,details) emit('playback',{Event=event,PlaybackId=a.playback,Details=details,State=trackState(t,h)}) end)
    end
    local descriptionKeys={'ClimbAnimation','FallAnimation','IdleAnimation','JumpAnimation','MoodAnimation','RunAnimation','SwimAnimation','WalkAnimation'}
    local function description(h)
        local ok,d=pcall(function() return h:GetAppliedDescription() end); if not ok or not d then return end
        for _,k in ipairs(descriptionKeys) do catalog(C.animations,read(d,k),h,'HumanoidDescription.'..k) end
        pcall(function() d:Destroy() end)
    end
    local guiKeys={'Position','Size','Rotation','CanvasPosition','CanvasSize','Visible','Enabled','BackgroundTransparency','TextTransparency','TextStrokeTransparency','ImageTransparency','GroupTransparency','Transparency','BackgroundColor3','TextColor3','TextStrokeColor3','ImageColor3','Color','Offset','Scale','Padding','FillDirection','HorizontalAlignment','VerticalAlignment','SortOrder','LayoutOrder','AnchorPoint','ZIndex','AbsoluteSize','AbsolutePosition','CellSize','CellPadding','AutomaticSize','AutomaticCanvasSize','Text','Image','Value'}
    local audioKeys={'AssetId','Asset','SoundId','Volume','PlaybackSpeed','Speed','TimeLength','TimePosition','IsPlaying','Playing','Looping','Looped','LoopRegion','PlaybackRegion','AutoLoad','IsReady','SourceInstance','TargetInstance','SourceName','TargetName','Connected','AudioInteractionGroup','AcousticSimulationEnabled','Bypass','Gain','GainMakeup','SideChain','Level','Octave','Delay','Duty','Enabled','Priority','Muted','WetDryMix','DistanceAttenuation','AngleAttenuation','Frequency','FilterType','Q','LowGain','MidGain','HighGain','WetLevel','DryLevel','DecayTime','Density','Diffusion','Attack','Release','Threshold','Ratio','MakeupGain','DelayTime','Feedback','Mix','Rate','Depth','Pitch','RollOffMinDistance','RollOffMaxDistance','RollOffMode','SoundGroup','DistanceAttenuation','AngleAttenuation'}
    local refs={'Value','Part0','Part1','Attachment0','Attachment1','Adornee','PrimaryPart','CameraSubject','CurrentCamera','SoundGroup','SourceInstance','TargetInstance','RootPart','AssemblyRootPart','Target','Reference','Object','NextSelectionUp','NextSelectionDown','NextSelectionLeft','NextSelectionRight','SelectionImageObject','SelectionGroup','PlayerToHideFrom','Character','RespawnLocation','Team','LocalizationTable','RootLocalizationTable','LinkedSource','ChainRoot','EndEffector','Pole','Origin','Destination','InputContext','InputAction','Constraint','TargetInstance','Source','TargetAttachment','SourceAttachment','LineAttachment0','LineAttachment1','WeldConstraint','RelativeTo','Attachment','BasePart','Parent'}
    local function graph(o)
        local oid=id(o); local links={}
        for _,p in ipairs(refs) do if p~='Parent' then local v=read(o,p); if typeof(v)=='Instance' then links[p]=id(v) end end end
        local st=C.live[o]; if st and st.propertyNames then for p in pairs(st.propertyNames) do if p~='Parent' then local v=read(o,p); if typeof(v)=='Instance' then links[p]=id(v) end end end end
        if not equal(C.graph[oid] or {},links) then C.graph[oid]=next(links) and links or nil; emit('references',{Id=oid,Outgoing=links}) end
    end
    local function snapshot(o)
        local cl=F.safeClassName(o); local p=read(o,'Parent'); local oid=id(o); local pr=ref(p); F.updateInstanceMeta(o,oid,pr and pr.Id,F.safeName(o),cl,F.safeFullName(o))
        return {Id=oid,ParentId=pr and pr.Id,Name=F.safeName(o),ClassName=cl,Path=F.safeFullName(o),Properties=F.getUsefulProperties(o,cl),Attributes=F.getAttributes(o),Tags=F.getTags(o)}
    end
    local function lifecycle(st,event,row,worldEvent,extra)
        local record=extra or {}; record.Event=event; record.Snapshot=row
        local serial=emit('transient',record)
        if worldEvent and serial then
            emit('streamed',{Event=worldEvent,SnapshotRef={Category='transient',Record=serial},Id=row.Id,ParentId=row.ParentId,ClassName=row.ClassName,Name=row.Name,Path=row.Path,FirstSeen=st.first})
        end
    end
    local function audio(o,phase)
        local p=props(o,audioKeys); p.TimePosition=nil; local oid=id(o); local old=C.audio[tostring(oid)];
        if not old or not equal(old.Properties,p) then C.audio[tostring(oid)]={Instance=ref(o),Properties=p,Time=now()}; if phase~='Initial' then emit('audio',{Id=oid,Phase=phase,Properties=p}) end end
        local raw=read(o,'SoundId') or read(o,'AssetId') or read(o,'Asset'); if raw then
            local e=catalog(C.sounds,raw,o,'Sound',p); local st=C.live[o]; local playing=read(o,'IsPlaying'); if playing==nil then playing=read(o,'Playing') end
            if st then local n=norm(raw); if st.soundAsset~=n then if st.soundPlaying and st.soundStart and C.sounds[st.soundAsset] then C.sounds[st.soundAsset].ObservedDuration+=now()-st.soundStart end; st.soundPlaying=false; st.soundStart=nil; st.soundAsset=n end
                if e and playing and not st.soundPlaying then if phase=='Initial' then e.AlreadyPlaying+=1 else e.Reproductions+=1 end; st.soundStart=now() end
                if e and not playing and st.soundPlaying and st.soundStart then e.ObservedDuration+=now()-st.soundStart; st.soundStart=nil end
                st.soundPlaying=playing==true
            end
        end
    end
    local function gui(o,st,phase)
        local p=props(o,guiKeys); local diff={}; for k,v in pairs(p) do if not st.gui or not equal(st.gui[k],v) then diff[k]=v end end
        if st.gui then for k in pairs(st.gui) do if p[k]==nil then diff[k]={IsNil=true} end end end
        if phase~='Initial' and next(diff) then emit('gui',{Id=id(o),Phase=phase,Transition=st.transition,Changes=diff,FinalState=(phase=='Final' or phase=='Removing' or phase=='CaptureEnded') and p or nil}) end; st.gui=p
    end
    local function state(o,kind,value)
        local serial=emit('states',{Instance=ref(o),Kind=kind,Value=value})
        if serial then local bucket=C.stateWindow; bucket[#bucket+1]={Time=now(),Id=id(o),Kind=kind,Name=F.safeName(o),Record=serial} end
    end
    local function observe(o,initial)
        if not capturing() or C.live[o] or o==selectionGui or (selectionGui and o:IsDescendantOf(selectionGui)) then return end
        if runtimeCoreGui and o:IsDescendantOf(runtimeCoreGui) then return end
        local flags=classify(o,initial); if not flags then return end
        if CONFIG.SkipEngineInternals then local p=o; while p and p.Parent and p.Parent~=game do p=p.Parent end; if p and (p.Name=='CorePackages' or p.Name=='CoreGui') then return end end
        if C.observerCount>=CONFIG.CaptureMaxObservers then C.observersOmitted+=1; return end
        C.matched+=1; C.observerCount+=1
        local st={connections={},first=now(),initial=initial,flags=flags}; C.live[o]=st; C.removedIds[tostring(id(o))]=nil; local cl=flags.Class
        local ok,row=true,nil
        if flags.Lifecycle and not initial then ok,row=pcall(snapshot,o) else
            local parent=read(o,'Parent'); row={Id=id(o),ParentId=parent and id(parent),Name=F.safeName(o),ClassName=cl,Path=F.safeFullName(o)}
        end
        if not ok then C.errors.Snapshot=(C.errors.Snapshot or 0)+1; row={Id=id(o),ParentId=read(o,'Parent') and id(o.Parent),Name=F.safeName(o),ClassName=cl,Path=F.safeFullName(o),SnapshotError=tostring(row)} end
        st.row={Id=row.Id,ParentId=row.ParentId,Name=row.Name,ClassName=row.ClassName,Path=row.Path,PropertiesUnavailableOnRemoval=true}; st.propertyNames={}; for p in pairs(row.Properties or {}) do st.propertyNames[p]=true end; for p in pairs(C.graph[row.Id] or {}) do st.propertyNames[p]=true end; if flags.Assets then F.V38.trackAssets(o,row.Properties,'Capture39') end
        st.world=C.policy.Streaming and o:IsDescendantOf(workspace); local phase=initial and 'Initial' or 'Appeared'
        if flags.Lifecycle and not initial then lifecycle(st,phase,row,st.world and phase or nil) end
        if C.policy.References and not initial then graph(o) end
        if flags.Lifecycle and (flags.Animation or flags.Audio or flags.Gui or flags.State or flags.Constraint or flags.Joint or flags.Input or flags.Assets or flags.Part or REMOTE_BUCKETS[cl] or SCRIPT_BUCKETS[cl]) then changed(o,'Parent',function()
            if not C.live[o] then return end
            local inWorld=C.policy.Streaming and o:IsDescendantOf(workspace); local current={Id=id(o),ParentId=o.Parent and id(o.Parent),Name=F.safeName(o),ClassName=cl,Path=F.safeFullName(o),PropertiesSource=initial and (SELECTION.Structure and 'structure.json' or 'instances.json') or 'transient_instances.json'}
            st.row=current
            lifecycle(st,'Reparented',current,(st.world or inWorld) and (inWorld and 'ReparentedInWorld' or 'LeftWorld') or nil); st.world=inWorld; if C.policy.References then graph(o) end
        end,st.connections) end
        local assetFields=flags.Assets and F.V38.AssetFields[cl]
        if assetFields then for property,enabled in pairs(assetFields) do if enabled then
            local function updateAsset()
                local raw=read(o,property); if raw==nil then return end
                F.V38.trackAssets(o,props(o,{property}),'PropertyObserved')
                local text=tostring(raw)
                if text~='' and not norm(raw) and not (cl=='HumanoidDescription' and property:match('Accessory$')) then
                    local malformed=text:match('^rbxassetid://')~=nil or text:match('^%s*0%s*$')~=nil
                    local code=malformed and 'MalformedOrZeroId' or 'NonNumericOrUnclassifiedContent'
                    C.otherAssets[tostring(id(o))..'|'..property]={Instance=ref(o),Property=property,Raw=text,Status=code}
                end
            end
            updateAsset(); changed(o,property,updateAsset,st.connections)
        end end end
        if flags.Animation and cl=='Animation' then local function update() local e=catalog(C.animations,read(o,'AnimationId'),o,'AnimationInstance'); if e and st.animationAsset~=e.Id then if not initial or st.animationAsset then emit('animations',{Instance=ref(o),AssetId=e.Id}) end; st.animationAsset=e.Id end end; update(); changed(o,'AnimationId',update,st.connections) end
        if flags.Animation and cl=='Animator' then C.animators[o]=true; connect(o,'AnimationPlayed',function(t) beginTrack(t,o,false) end,st.connections); local ok,ts=pcall(function() return o:GetPlayingAnimationTracks() end); if ok then for _,t in ipairs(ts) do beginTrack(t,o,true) end end end
        if flags.Animation and cl=='HumanoidDescription' then for _,k in ipairs(descriptionKeys) do local function update() catalog(C.animations,read(o,k),o,'HumanoidDescription.'..k) end; update(); changed(o,k,update,st.connections) end end
        if flags.Animation and cl=='Humanoid' then description(o); connect(o,'ApplyDescriptionFinished',function() description(o) end,st.connections) end
        if flags.State and cl=='Humanoid' then connect(o,'StateChanged',function(a,b) state(o,'HumanoidState',{Before=tostring(a),After=tostring(b)}) end,st.connections) end
        if flags.Audio then C.audioObjects[o]=true; audio(o,initial and 'Initial' or 'Appeared'); if cl=='Sound' then for _,ev in ipairs({'Played','Paused','Resumed','Stopped','Ended','DidLoop'}) do connect(o,ev,function() audio(o,ev); emit('audio',{Id=id(o),Event=ev,Properties=props(o,audioKeys)}) end,st.connections) end end; for _,p in ipairs({'SoundId','AssetId','Asset','Playing','IsPlaying','SourceInstance','TargetInstance','SourceName','TargetName'}) do changed(o,p,function() audio(o,'Changed') end,st.connections) end end
        if flags.Gui then C.guis[o]=true; st.transition=0; gui(o,st,'Initial'); for _,p in ipairs(guiKeys) do changed(o,p,function() if not st.dirty then st.transition+=1; st.transitionStart=now(); st.nextGui=0 end; st.dirty=true; C.dirtyGuis[o]=true; st.lastGuiChange=now() end,st.connections) end end
        if C.policy.References then for p in pairs(st.propertyNames) do local v=read(o,p); if typeof(v)=='Instance' then changed(o,p,function() graph(o) end,st.connections) end end end
        if flags.Part then C.parts[o]=true end
        if flags.Constraint then C.constraints[o]=true end
        if flags.Joint then local _,_,rig=context(o); C.joints[o]={Rig=rig}; connect(o,'AncestryChanged',function() if C.joints[o] then local _,_,r=context(o); C.joints[o].Rig=r end end,st.connections) end
        if flags.Input then C.inputObjects[o]=true end
        if flags.State then
        if o:IsA('ValueBase') then changed(o,'Value',function() state(o,'ValueChanged',props(o,{'Value'})) end,st.connections) end
        if not initial and (cl=='Tool' or cl=='ScreenGui') then state(o,'Appeared',nil) end
        if cl=='ScreenGui' then changed(o,'Enabled',function() state(o,'MenuVisibility',props(o,{'Enabled'})) end,st.connections) end
        if cl=='Player' then connect(o,'CharacterAdded',function(ch) state(o,'CharacterAdded',ref(ch)) end,st.connections); connect(o,'CharacterRemoving',function(ch) state(o,'CharacterRemoving',ref(ch)) end,st.connections) end
        if cl=='Tool' then connect(o,'Equipped',function() state(o,'Equipped',nil) end,st.connections); connect(o,'Unequipped',function() state(o,'Unequipped',nil) end,st.connections) end
        connect(o,'AttributeChanged',function(n) state(o,'AttributeChanged',{Name=n,Value=F.getAttributes(o)[n]}) end,st.connections)
        end
    end
    local function remove(o)
        local st=C.live[o]; if not st then
            local oid=instanceIds[o]; local meta=oid and instanceMetaById[oid]
            if C.policy.Transient and meta and not meta.ReferencedOnly then
                local row={Id=oid,ParentId=meta.ParentId,Name=meta.Name,ClassName=meta.ClassName,Path=meta.Path,PropertiesSource='structure.json'}
                local serial=emit('transient',{Event='Removing',Snapshot=row,Initial=true})
                if serial and C.policy.Streaming and o:IsDescendantOf(workspace) then emit('streamed',{Event='Removing',Id=oid,SnapshotRef={Category='transient',Record=serial}}) end
                if C.policy.References then C.removedIds[tostring(oid)]=true; C.graph[oid]=nil end
            end
            return
        end
        C.observerCount=math.max(0,C.observerCount-1)
        if st.flags.Lifecycle or C.policy.Runtime then local row=st.row
        lifecycle(st,'Removing',row,st.world and 'Removing' or nil,{FirstSeen=st.first,ObservedLifetime=now()-st.first,Initial=st.initial}) end
        if C.guis[o] then gui(o,st,'Removing') end
        if C.audioObjects[o] then audio(o,'Removing'); if st.soundPlaying and st.soundStart and C.sounds[st.soundAsset] then C.sounds[st.soundAsset].ObservedDuration+=now()-st.soundStart end end
        if C.animators[o] then for t,a in pairs(C.tracks) do if a.animator==o then finishTrack(t,'AnimatorRemoved') end end end
        if st.flags.State and (o:IsA('Tool') or o:IsA('Model') or o:IsA('ScreenGui')) then state(o,'Removing',nil) end
        C.removedIds[tostring(id(o))]=now(); C.graph[id(o)]=nil; disconnect(st.connections); C.live[o]=nil; C.animators[o]=nil; C.audioObjects[o]=nil; C.guis[o]=nil; C.dirtyGuis[o]=nil; C.parts[o]=nil; C.constraints[o]=nil; C.joints[o]=nil; C.inputObjects[o]=nil
    end
    local function sampleTracks(tnow)
        for t,a in pairs(C.tracks) do if tnow>=a.next then
            local s=trackState(t,a.humanoid); local last=a.last
            local animation=read(t,'Animation'); local asset=animation and read(animation,'AnimationId'); local normalized=norm(asset)
            if normalized and normalized~=a.asset then local old=a.asset; a.asset=normalized; local ctx=context(a.animator); ctx.Animator=ref(a.animator); a.entry=catalog(C.animations,asset,animation,'PlaybackAssetChanged',nil,ctx); if a.entry then if a.already then a.entry.AlreadyPlaying+=1 else a.entry.Reproductions+=1 end end; emit('playback',{Event='AssetResolvedOrChanged',PlaybackId=a.playback,Before=old,AssetId=normalized}) end
            if not a.expected and math.abs(a.initialSpeed or 0)>0 and (s.Length or 0)>0 then a.expected=s.Length/math.abs(a.initialSpeed) end
            if s.IsPlaying then a.lastPlayingPosition=s.TimePosition; a.notPlayingSince=nil else a.notPlayingSince=a.notPlayingSince or tnow end
            local transition=s.Speed~=last.Speed or s.Priority~=last.Priority or s.WeightTarget~=last.WeightTarget or s.HumanoidState~=last.HumanoidState or s.IsPlaying~=last.IsPlaying
            local weight=math.abs((s.WeightCurrent or 0)-(last.WeightCurrent or 0))>0.10; local reset=(s.TimePosition or 0)<(last.TimePosition or 0)-0.12 and (s.Speed or 0)>=0 and not s.Looped
            a.next=tnow+CONFIG.CaptureAnimationSampleSeconds
            if transition or weight or reset or tnow-(a.lastEmitted or a.start)>=2 then
                local overlaps={}; for ot,other in pairs(C.tracks) do if ot~=t and other.animator==a.animator and other.last.Priority==s.Priority and other.last.IsPlaying then overlaps[#overlaps+1]=other.playback end end
                emit('playback',{Event='Sample',PlaybackId=a.playback,State=s,Transition=transition,WeightChanged=weight,PositionResetCandidate=reset,SamePriority=overlaps})
                a.lastEmitted=tnow
            end
            a.last=s; if (a.stopped and tnow-a.stopped>4) or (a.notPlayingSince and tnow-a.notPlayingSince>4) then finishTrack(t,'StoppedWithoutEnded') end
        end end
    end
    local function actions()
        local service=game:GetService('ContextActionService'); local ok,info=pcall(function() return service:GetAllBoundActionInfo() end); local out={}
        if ok then for n,v in pairs(info) do local row={}; for k,x in pairs(v) do local yes,y=pcall(serializeValue,x); if yes then row[k]=y end end; local yes,b=pcall(function() return service:GetButton(n) end); if yes then row.TouchButton=ref(b) end; out[n]=row end end
        local objects={}; for o in pairs(C.inputObjects) do objects[tostring(id(o))]={Instance=ref(o),Properties=props(o,{'Enabled','Priority','Sink','Type','KeyCode','InputType','PressedThreshold','ReleasedThreshold','Scale','UIObject','InputAction','InputContext','Vector2Scale','Vector3Scale'})} end
        local data={BoundActions=out,InputObjects=objects,QuerySucceeded=ok}; if not equal(C.actionKey,data) then C.actionKey=data; emit('inputs',data) end
    end
    local function listKeys(map) local out={}; for o in pairs(map) do out[#out+1]=o end; return out end
    local function assemblies()
        local step=budget(); local modelBounds={}; local groups={}; for _,p in ipairs(listKeys(C.parts)) do step(); if not capturing() then return end; if C.parts[p] then local root=read(p,'AssemblyRootPart'); if root then local rid=id(root); local a=groups[rid]; if not a then a={Root=ref(root),Properties=props(root,{'AssemblyMass','AssemblyCenterOfMass','AssemblyLinearVelocity','AssemblyAngularVelocity','Anchored','CFrame'}),Parts={},Constraints={}}; groups[rid]=a; local m=root:FindFirstAncestorOfClass('Model'); if m then local mb=modelBounds[m]; if mb==nil then local ok,cf,size=pcall(function() return m:GetBoundingBox() end); mb=ok and {CFrame=serializeValue(cf),Size=serializeValue(size)} or false; modelBounds[m]=mb end; if mb then a.Model=ref(m); a.Bounds=mb end end end; a.Parts[#a.Parts+1]=id(p); local cf,sz=read(p,'CFrame'),read(p,'Size'); if cf and sz then local h=sz/2; local rx,uy,lz=cf.RightVector,cf.UpVector,cf.LookVector; local ex=Vector3.new(math.abs(rx.X)*h.X+math.abs(uy.X)*h.Y+math.abs(lz.X)*h.Z,math.abs(rx.Y)*h.X+math.abs(uy.Y)*h.Y+math.abs(lz.Y)*h.Z,math.abs(rx.Z)*h.X+math.abs(uy.Z)*h.Y+math.abs(lz.Z)*h.Z); local lo,hi=cf.Position-ex,cf.Position+ex; a._min=a._min and Vector3.new(math.min(a._min.X,lo.X),math.min(a._min.Y,lo.Y),math.min(a._min.Z,lo.Z)) or lo; a._max=a._max and Vector3.new(math.max(a._max.X,hi.X),math.max(a._max.Y,hi.Y),math.max(a._max.Z,hi.Z)) or hi end end end end
        for _,o in ipairs(listKeys(C.constraints)) do step(); if not capturing() then return end; if C.constraints[o] then local a=read(o,'Part0'); local b=read(o,'Part1'); local aa=read(o,'Attachment0'); local bb=read(o,'Attachment1'); a=a or (aa and aa.Parent); b=b or (bb and bb.Parent); local ra=a and read(a,'AssemblyRootPart'); local rb=b and read(b,'AssemblyRootPart'); local g=ra and groups[id(ra)]; if g then g.Constraints[#g.Constraints+1]={Instance=ref(o),OtherRoot=ref(rb),Properties=props(o,{'Enabled','Active','Part0','Part1','Attachment0','Attachment1'})} end end end
        for rid,a in pairs(groups) do step(); if not capturing() then return end; table.sort(a.Parts); table.sort(a.Constraints,function(x,y) return x.Instance.Id<y.Instance.Id end); if a._min and a._max then a.AssemblyBounds={Min=serializeValue(a._min),Max=serializeValue(a._max),Size=serializeValue(a._max-a._min)} end; a._min=nil; a._max=nil; if not equal(C.assemblyKeys[rid],a) then C.assemblyKeys[rid]=a; emit('physics',a) end end
        for rid in pairs(C.assemblyKeys) do if not groups[rid] then C.assemblyKeys[rid]=nil; emit('physics',{RootId=rid,Removed=true}) end end
    end
    local function rigMotion()
        local active={}; for _,a in pairs(C.tracks) do if a.rig then local r=active[a.rig] or {}; active[a.rig]=r; r[#r+1]={PlaybackId=a.playback,State=a.last} end end
        local groups={}; local step=budget(); for _,j in ipairs(listKeys(C.joints)) do step(); if not capturing() then return end; local info=C.joints[j]; local rig=info and info.Rig; if info and not rig then local _,_,found=context(j); info.Rig=found; rig=found end; if rig and active[rig] then local g=groups[rig] or {}; groups[rig]=g; g[#g+1]={Joint=ref(j),Properties=props(j,{'Transform','C0','C1','CFrame','WorldCFrame','Part0','Part1','TransformedWorldCFrame'})} end end
        for rig,joints in pairs(groups) do
            local key=id(rig); local motion={Tracks=active[rig],Joints=joints}
            if not equal(C.rigKeys[key],motion) then C.rigKeys[key]=motion; emit('rig',{Rig=ref(rig),Tracks=motion.Tracks,Joints=motion.Joints}) end
        end
    end
    local function terrain()
        if #C.terrainFiles>=CONFIG.CaptureMaxTerrainChunks then return end
        local t=workspace:FindFirstChildOfClass('Terrain'); local char=LocalPlayer and LocalPlayer.Character; local root=char and char:FindFirstChild('HumanoidRootPart'); local cam=workspace.CurrentCamera; local pos=root and root.Position or cam and cam.CFrame.Position; if not t or not pos then return end
        local size=64; local cx,cy,cz=math.floor(pos.X/size),math.floor(pos.Y/size),math.floor(pos.Z/size)
        for dx=-1,1 do for dy=-1,1 do for dz=-1,1 do
            local x,y,z=cx+dx,cy+dy,cz+dz; local k=x..'_'..y..'_'..z
            if not C.terrainSeen[k] and #C.terrainQueue+#C.terrainFiles<CONFIG.CaptureMaxTerrainChunks then C.terrainSeen[k]=true; C.terrainQueue[#C.terrainQueue+1]={x,y,z,k} end
        end end end
        local q=table.remove(C.terrainQueue,1); if not q then return end
        local min=Vector3.new(q[1]*size,q[2]*size,q[3]*size); local region=Region3.new(min,min+Vector3.new(size,size,size)):ExpandToGrid(4)
        local ok,m,o=pcall(function() return t:ReadVoxels(region,4) end); local runs={}; local previous
        local liquid; local channelsOk,channels=pcall(function() return t:ReadVoxelChannels(region,4,{'LiquidOccupancy'}) end); if channelsOk and type(channels)=='table' then liquid=channels.LiquidOccupancy end
        if ok then for x=1,#m do for y=1,#m[x] do for z=1,#m[x][y] do local mat=tostring(m[x][y][z]); local occ=o[x][y][z]; local water=liquid and liquid[x] and liquid[x][y] and liquid[x][y][z] or (mat=='Enum.Material.Water' and occ or 0); if previous and previous.Material==mat and previous.Occupancy==occ and previous.WaterOccupancy==water then previous.Count+=1 else previous={Material=mat,Occupancy=occ,WaterOccupancy=water,Count=1}; runs[#runs+1]=previous end end end end end
        local file='terrain/'..q[4]..'.json'; local wrote=F.writeJSONDocument(OUTPUT_FOLDER..'/'..file,{DumpId=currentDumpId,Origin=serializeValue(min),Size=size,Resolution=4,Order='X,Y,Z',Encoding='RLE',ReadSucceeded=ok,Runs=runs,Error=not ok and tostring(m) or nil},file,nil,false,true); C.terrainFiles[#C.terrainFiles+1]={File=file,ReadSucceeded=ok,Written=wrote}; if not ok or not wrote then C.terrainAttempts[q[4]]=(C.terrainAttempts[q[4]] or 0)+1; if C.terrainAttempts[q[4]]<2 then C.terrainSeen[q[4]]=nil end end
    end
    local function availability(final)
        local cp=game:GetService('ContentProvider'); local ids={}; if C.policy.Assets then for n in pairs(F.V38.AssetIndex) do ids[n]=true end end; for n in pairs(C.animations) do ids[n]=true end; for n in pairs(C.sounds) do ids[n]=true end
        local processed=0; local step=budget(); local queue={}; for n in pairs(ids) do if not C.assetStatus[n] or now()-C.assetStatus[n].Time>15 then queue[#queue+1]=n end end; table.sort(queue,function(a,b) local aa=C.assetStatus[a]; local bb=C.assetStatus[b]; return (aa and aa.Time or -1)<(bb and bb.Time or -1) end); for _,n in ipairs(queue) do step(); if not capturing() then return end; if not C.assetStatus[n] or now()-C.assetStatus[n].Time>15 then local ok,v=pcall(function() return cp:GetAssetFetchStatus('rbxassetid://'..n) end); local row={Id=n,Status=ok and tostring(v) or 'QueryUnavailable',Error=not ok and tostring(v) or nil,Time=now()}; C.assetStatus[n]=row; emit('availability',row); processed+=1; if not final and processed>=50 then break end end end
    end
    local function safe(name,fn) local ok,err=pcall(fn); if not ok then C.errors[name]=(C.errors[name] or 0)+1; C.errorSamples[name]=tostring(err) end end
    local function flushStates()
        if #C.stateWindow==0 then return end
        local categories={}; for _,e in ipairs(C.stateWindow) do local name=string.lower(e.Name or ''); local kind=e.Kind; if kind=='CharacterAdded' or kind=='CharacterRemoving' then categories.CharacterLifecycle=true elseif kind=='MenuVisibility' then categories.MenuTransition=true elseif name:find('round',1,true) or name:find('match',1,true) then categories.PossibleRoundOrMatchChange=true elseif name:find('map',1,true) or name:find('arena',1,true) then categories.PossibleMapChange=true elseif kind=='Equipped' or kind=='Unequipped' then categories.ToolTransition=true end end
        emit('state_groups',{Evidence=C.stateWindow,CandidateCategories=categories,Hypothesis='Temporally associated observations; labels are hypotheses, not confirmed server states'}); C.stateWindow={}
    end
    local function reportProgress(message, updateHud)
        F.log(message)
        if updateHud and selectionStatus and selectionStatus.Parent then
            selectionStatus.Text = message
        end
    end
    function C.prepare()
        if C.buffers then return end
        C.policy=C.makePolicy(SELECTION)
        if not C.policy.Enabled then
            F.log('Capture39: skipped (no matching capture options)')
            return
        end
        C.matched=0; C.inspected=0; C.frameSeconds=1/60
        local names={}; for name,enabled in pairs(C.policy) do if enabled and name~='Enabled' and name~='RuntimeOnly' then names[#names+1]=name end end; table.sort(names)
        F.log('Capture39 enabled: '..table.concat(names,', '))
        C.active=false; C.stopping=false; C.workerRunning=false; C.accepted=0; C.pendingBytes=0; C.acceptedBytes=0; C.peakPendingBytes=0; C.writerRunning=false; C.dropped={}; C.observerCount=0; C.observersOmitted=0; C.rigKeys={}; C.baselineCount=0; C.candidateBuckets={{},{},{}}; C.candidateSeen=setmetatable({},{__mode="k"}); C.candidateOmitted=0; C.runtimeCandidates={}; C.pending=0; C.peakPending=0; C.categories={}; C.writerCursor=0; C.segmentWrites=0; C.segmentBytes=0; C.dirtyGuis={}; C.constraints={}; C.live={}; C.buffers={}; C.animations={}; C.sounds={}; C.tracks={}; C.animators={}; C.playbackCounter=0; C.graph={}; C.graphKeys={}; C.removedIds={}; C.audio={}; C.audioObjects={}; C.guis={}; C.parts={}; C.joints={}; C.inputObjects={}; C.stateWindow={}; C.assetStatus={}; C.otherAssets={}; C.assemblyKeys={}; C.terrainSeen={}; C.terrainAttempts={}; C.terrainQueue={}; C.terrainFiles={}; C.errors={}; C.errorSamples={}; C.connections={}
        F.ensureFolder(OUTPUT_FOLDER..'/capture_segments'); if SELECTION.Structure then F.ensureFolder(OUTPUT_FOLDER..'/terrain') end
    end
    function C.registerBaseline(o,oid,cl,properties,attributes)
        if not C.buffers then return end
        C.baselineCount+=1
        if C.policy.References then
            local links={}
            for k,v in pairs(properties or {}) do
                if k~='Parent' and type(v)=='table' and v.__type=='Instance' and v.Id then links[k]=v.Id end
            end
            if next(links) then C.graph[oid or id(o)]=links end
        end
        if C.policy.Animations and cl=='Animation' then catalog(C.animations,properties.AnimationId or read(o,'AnimationId'),o,'AnimationInstance',nil,{}) end
        if C.policy.Audio and cl=='Sound' then catalog(C.sounds,properties.SoundId or read(o,'SoundId'),o,'Sound',nil,{}) end
        if C.policy.Audio and (cl=='Sound' or cl=='Wire' or cl=='SoundGroup' or cl:match('^Audio') or F.classIsA(o,cl,'SoundEffect')) then
            oid=oid or id(o)
            local selected={}
            for _,k in ipairs(audioKeys) do if k~='TimePosition' and properties[k]~=nil then selected[k]=properties[k] end end
            C.audio[tostring(oid)]={Instance=ref(o),Properties=selected,Time=0}
        end
        if not (CONFIG.RuntimeTrace or SELECTION.AvatarInspection) then return end
        if C.candidateSeen[o] then return end
        local priority
        if REMOTE_BUCKETS[cl] or cl=='Tool' or cl=='Animator' or cl=='Animation' or cl=='Sound' or cl=='Player' or cl=='Humanoid' or cl=='HumanoidDescription' or F.safeIsA(o,'ValueBase') or INTERACTION_CLASSES[cl] or RESEARCH_INTERACTION_SIGNALS[cl] then priority=1
        elseif F.GUI_CLASSES[cl] or next(attributes or {}) or cl=='Motor6D' or cl=='Bone' or cl=='InputContext' or cl=='InputAction' or cl=='InputBinding' then priority=2
        elseif PHYSICS_CLASSES[cl] or (F.V38.AssetFields[cl] and not F.classIsA(o,cl,'BasePart')) or F.classIsA(o,cl,'SoundEffect') or cl=='Wire' or cl:match('^Audio') or (F.classIsA(o,cl,'BasePart') and read(o,'Anchored')==false) then priority=3 end
        if not priority then return end
        local bucket=C.candidateBuckets[priority]
        if #bucket>=CONFIG.CaptureMaxObservers then C.candidateOmitted+=1; return end
        C.candidateSeen[o]=true; bucket[#bucket+1]=o
    end
    function C.prepareCandidates()
        if not C.buffers then C.prepare() end
        if not C.buffers then return end
        if C.baselineCount==0 or not SELECTION.Structure then
            local step=budget()
            for _,service in ipairs(game:GetChildren()) do
                if service~=selectionGui and not (CONFIG.SkipEngineInternals and (service.Name=='CoreGui' or service.Name=='CorePackages')) then
                    local ok,objects=pcall(service.GetDescendants,service)
                    if ok then for _,o in ipairs(objects) do
                        if not (selectionGui and o:IsDescendantOf(selectionGui)) and not C.candidateSeen[o] then
                            local cl=F.safeClassName(o); local attrs={}; local got,a=pcall(o.GetAttributes,o); if got then attrs=a end
                            C.registerBaseline(o,instanceIds[o],cl,{},attrs)
                        end
                        step()
                    end end
                end
            end
        end
        for _,bucket in ipairs(C.candidateBuckets) do for _,o in ipairs(bucket) do
            if #C.runtimeCandidates<CONFIG.CaptureMaxObservers then C.runtimeCandidates[#C.runtimeCandidates+1]=o else C.candidateOmitted+=1 end
        end end
        C.candidateCount=#C.runtimeCandidates; C.candidateBuckets={{},{},{}}; C.candidateSeen=nil
    end
    function C.start()
        if not C.buffers or C.active or not C.deadline then return end
        C.active=true; C.stopping=false; C.initializing=true
        connect(game:GetService('RunService'),'Heartbeat',function(dt) if type(dt)=='number' and dt>0 then C.frameSeconds=C.frameSeconds*0.85+dt*0.15 end end,C.connections)
        connect(game,'DescendantAdded',function(o) observe(o,false) end,C.connections); connect(game,'DescendantRemoving',remove,C.connections)
        if C.policy.Inputs then local cas=game:GetService('ContextActionService'); for _,ev in ipairs({'BoundActionAdded','BoundActionChanged','BoundActionRemoved'}) do connect(cas,ev,function() C.actionsDirty=true end,C.connections) end end
        reportProgress("Capture: registering prioritized runtime observers",true)
        task.spawn(function() C.workerRunning=true; safe("CaptureWorker",function() local last={}; last.Progress=now(); while capturing() do local t=now(); if C.policy.Playback then safe('Tracks',function() sampleTracks(t) end) end
            if C.policy.Gui then local guiStep=budget(); for _,o in ipairs(listKeys(C.dirtyGuis)) do guiStep(); if not capturing() then break end; local st=C.live[o]; if st and st.dirty and t>=(st.nextGui or 0) then safe('Gui',function() local done=t-st.lastGuiChange>0.15; gui(o,st,done and 'Final' or 'Intermediate'); st.dirty=not done; st.nextGui=t+0.12; if done then C.dirtyGuis[o]=nil end end) end end end
            local function periodic(name,interval,fn) if t-(last[name] or -interval)>=interval then last[name]=t; safe(name,fn) end end
            if C.policy.Animations then periodic('Animators',1.5,function() for animator in pairs(C.animators) do local ok,ts=pcall(function() return animator:GetPlayingAnimationTracks() end); if ok then for _,t in ipairs(ts) do if not C.tracks[t] then beginTrack(t,animator,true) end end end end end) end
            if C.policy.Inputs then periodic('Inputs',C.actionsDirty and 0.25 or 1,function() C.actionsDirty=false; actions() end) end
            if not C.initializing then
                if C.policy.Physics then periodic('Physics',3,assemblies) end
                if C.policy.Terrain then periodic('Terrain',0.75,terrain) end
                if C.policy.Assets or C.policy.Animations then periodic('Availability',1.5,availability) end
            end
            if C.policy.Rig then periodic('Rig',CONFIG.CaptureRigSampleSeconds,rigMotion) end
            if C.policy.Audio then periodic('Audio',2,function() local step=budget(); for _,o in ipairs(listKeys(C.audioObjects)) do step(); if not capturing() then return end; if C.audioObjects[o] then audio(o,'Sample') end end end) end
            if C.policy.References and not C.initializing then periodic('ReferenceGraph',0.1,function() local cursor=C.graphCursor; if cursor and not C.live[cursor] then cursor=nil end; for _=1,80 do local o=next(C.live,cursor); if not o then C.graphCursor=nil; break end; graph(o); cursor=o; C.graphCursor=o end end) end
            if C.policy.States then periodic('StateGroups',1,flushStates) end
            periodic('Progress',10,function()
                if not C.initializing then
                    reportProgress(string.format("Capture live: %ds | %d segments | %.1f MB | %d queued",math.floor(now()),C.segmentWrites,C.segmentBytes/1048576,C.pending),false)
                end
            end)
            task.wait(0.05)
        end end); C.workerRunning=false end)
        task.spawn(function()
            C.writerRunning=true
            safe('CaptureWriter',function()
                while capturing() do
                    pumpWriter(now())
                    task.wait((C.pending>=4000 or C.pendingBytes>=8*1024*1024) and 0.05 or 0.15)
                end
            end)
            C.writerRunning=false
        end)
        task.spawn(function()
            C.registrationRunning=true
            local step=budget()
            for i,o in ipairs(C.runtimeCandidates) do
                if not capturing() then break end
                if o.Parent and o:IsDescendantOf(game) then safe('InitialObservation',function() observe(o,true) end) end
                C.inspected=i; step()
            end
            C.initializing=false; C.registrationRunning=false
            if capturing() and C.policy.Inputs then safe('InitialActions',actions) end
            F.log(string.format("Runtime observers: %d/%d inspected | %d matched",C.inspected,#C.runtimeCandidates,C.matched))
        end)
    end
    function C.stop()
        if not C.active then return end
        C.stopping=true; C.active=false
        disconnect(C.connections)
        for _,st in pairs(C.live) do disconnect(st.connections) end
        while C.workerRunning or C.registrationRunning or C.writerRunning do task.wait() end
        C.finalizing=true
        for t,a in pairs(C.tracks) do
            if a.entry then a.entry.ObservedDuration+=math.max(0,now()-a.start) end
            emit('playback',{Event='Finalized',PlaybackId=a.playback,AssetId=a.asset,Reason='CaptureEnded',ObservedDuration=math.max(0,now()-a.start),State=a.last,Loops=a.loops,ObservedFromStart=not a.already})
            disconnect(a.connections); C.tracks[t]=nil
        end
        for _,st in pairs(C.live) do if st.soundPlaying and st.soundStart and C.sounds[st.soundAsset] then C.sounds[st.soundAsset].ObservedDuration+=math.max(0,now()-st.soundStart) end end
        if C.policy.States then flushStates() end
        C.finalizing=false
        for t in pairs(F.V38.TrackMarkerNames or {}) do F.V38.releaseObserver(t) end
        for _,item in pairs(F.V38.MarkerLookupCache or {}) do if item.Status=='Pending' or item.Status=='Loading' then item.Status='NotCompletedBeforeCaptureEnd' end end
        C.live={}; C.runtimeCandidates={}; C.parts={}; C.constraints={}; C.guis={}; C.audioObjects={}; C.joints={}; C.animators={}
        reportProgress(string.format("Saving capture: %d queued",C.pending),true)
        local nextReport=now()+3
        for _,cat in ipairs(C.categories) do local b=C.buffers[cat]; while pending(b)>0 do if not C.flush(cat) then break end; if now()>=nextReport then reportProgress(string.format("Saving: %d queued | %d files",C.pending,C.segmentWrites),true); nextReport=now()+3 end; task.wait() end end
        reportProgress("Capture: exporting indexes",true)
        F.log(string.format('Capture archive: %d segments | %.1f MB | peak queue %d records',C.segmentWrites,C.segmentBytes/1048576,C.peakPending))
    end
    function C.v38Archives() local out={}; for cat in pairs(C.buffers or {}) do if cat:match("^v38_") then out[cat]=document(cat) end end; return out end
    function C.export(writtenFiles)
        if not C.buffers then return end
        C.stop()
        local function write(name,d)
            if writtenFiles then for i=#writtenFiles,1,-1 do if writtenFiles[i].File==name then table.remove(writtenFiles,i) end end end
            F.writeJSONDocument(OUTPUT_FOLDER..'/'..name,d,name,writtenFiles,false)
        end
        if writtenFiles then for _,b in pairs(C.buffers) do for _,seg in ipairs(b.Parts) do writtenFiles[#writtenFiles+1]={File=seg.File,Success=true,Required=false,Records=seg.Count} end end; for _,chunk in ipairs(C.terrainFiles) do writtenFiles[#writtenFiles+1]={File=chunk.File,Success=chunk.Written,Required=false} end end
        local function catdoc(map,cat) local d=document(cat); d.Assets=map; d.UniqueAssets=count(map); return d end
        if C.policy.Animations then local animationDoc=catdoc(C.animations,'animations'); animationDoc.MarkerLookups=F.V38.MarkerLookupCache or {}; write('animation_catalogue.json',animationDoc); write('animation_playback_analysis.json',document('playback')) end
        if C.policy.Streaming then local worldDoc=document('streamed'); worldDoc.InitialSnapshotSource='structure.json'; worldDoc.RecordsAreChanges=true; worldDoc.SnapshotStorage='transient_instances.json'; worldDoc.SnapshotReferenceSchema='SnapshotRef.Record is the 1-based record number across transient segments and remaining records; segment FirstRecord and Count locate it.'; write('streamed_instances.json',worldDoc) end; if C.policy.Transient then write('transient_instances.json',document('transient')) end; if C.policy.Inputs then write('input_actions.json',document('inputs')) end
        if C.policy.Audio then local au=document('audio'); au.Nodes=C.audio; au.Wires={}; for _,node in pairs(C.audio) do if node.Instance.ClassName=='Wire' then au.Wires[#au.Wires+1]={Wire=node.Instance,Source=node.Properties.SourceInstance,Target=node.Properties.TargetInstance,SourcePin=node.Properties.SourceName,TargetPin=node.Properties.TargetName,Connected=node.Properties.Connected} end end; write('audio_graph.json',au); write('sound_catalogue.json',catdoc(C.sounds,'audio')) end; if C.policy.Physics then write('physics_assemblies.json',document('physics')) end
        if C.policy.Gui then local guiDoc=document('gui'); write('runtime_gui.json',{DumpId=currentDumpId,Enabled=C.policy.Gui,Active=false,Frozen=runtimeHookState.Frozen,RollingWindow=true,WindowSeconds=CONFIG.RuntimeRingWindowSeconds,Total=#guiCapture.Records,Changes=guiCapture.Records,Differential=guiDoc}) end
        if C.policy.States then write('observed_state_transitions.json',{DumpId=currentDumpId,Observations=document('states'),Groups=document('state_groups')}) end; if C.policy.Rig then write('rig_motion.json',document('rig')) end
        if C.policy.References then
            local gd=document('references'); local outgoing={}; for src,links in pairs(C.graph) do outgoing[tostring(src)]=links end
            gd.Outgoing=outgoing; gd.RemovedInstanceIds=C.removedIds; gd.ParentEdgesSource='instances.json'; gd.IncomingDerivedFrom='Outgoing'; gd.RecordsAreChanges=true
            write('instance_reference_graph.json',gd)
        end
        if C.policy.Assets or C.policy.Animations then local av=document('availability'); av.Latest=C.assetStatus; av.OtherContent=C.otherAssets; av.Caveat='Fetch status is not a permission diagnosis; no forced loads'; write('asset_availability.json',av) end
        if SELECTION.Structure then write('terrain/index.json',{DumpId=currentDumpId,Enabled=C.policy.Terrain,Chunks=C.terrainFiles,Pending=#C.terrainQueue,MaxChunks=CONFIG.CaptureMaxTerrainChunks,Scope=C.policy.Terrain and 'Naturally visited client regions only' or 'Terrain properties in structure.json; detailed voxels disabled',Errors=C.errors}) end
        write('capture_coverage.json',{DumpId=currentDumpId,Errors=C.errors,ErrorSamples=C.errorSamples,ClientVisibleOnly=true,SelectionPolicy=C.policy,InitialInspected=C.inspected,StaticBaselineNodes=C.baselineCount,LegacyPrimed=C.legacyPrimed or 0,RuntimeCandidates=C.candidateCount or 0,UninspectedCandidates=math.max(0,(C.candidateCount or 0)-C.inspected),MatchedObservations=C.matched,ObserversOmitted=C.observersOmitted,CandidatesOmitted=C.candidateOmitted,DroppedByCategory=C.dropped,RuntimeConfiguredSeconds=CONFIG.RuntimeTracePostSeconds,RuntimeObservedSeconds=C.captureElapsed or 0,SegmentDirectory='capture_segments',MarkerLookup=F.V38.MarkerLookupCache,Performance={PeakPending=C.peakPending,Pending=C.pending,SegmentWrites=C.segmentWrites,SegmentBytes=C.segmentBytes,ScanBudgetSeconds=frameBudget(),MinScanBudgetSeconds=0.0015,MaxScanBudgetSeconds=0.007,SmoothedFrameSeconds=C.frameSeconds,PhysicsIntervalSeconds=3,RigIntervalSeconds=CONFIG.CaptureRigSampleSeconds,AnimationIntervalSeconds=CONFIG.CaptureAnimationSampleSeconds,MaxPendingRecords=CONFIG.CaptureMaxPendingRecords,MaxArchivedRecords=CONFIG.CaptureMaxArchivedRecords,AcceptedRecords=C.accepted,EstimatedAcceptedBytes=C.acceptedBytes,PeakEstimatedPendingBytes=C.peakPendingBytes,EstimatedPendingBytes=C.pendingBytes,MaxEstimatedPendingBytes=CONFIG.CaptureMaxPendingBytes,MaxEstimatedArchiveBytes=CONFIG.CaptureMaxArchiveBytes,SharedLifecycleSnapshots=true}})
    end
end

F.installCapture39()

function F.cleanupCompletedRecovery(files, manifestWriteOk)
    if not CONFIG.CleanupRecoveryOnSuccess or not recoveryState.Folder or not manifestWriteOk or recoveryFlushBusy or recoveryState.FailedWrites>0 then return false end
    for _,file in ipairs(files or {}) do if file.Success==false then return false end end
    if F.Capture39 and F.Capture39.buffers then
        for _,buffer in pairs(F.Capture39.buffers) do if buffer.Failed>0 then return false end end
    end
    if type(readfile)~="function" then return false end
    local ok,raw=pcall(readfile,MANIFEST_FILE)
    if not ok then return false end
    local decoded,manifest=pcall(HttpService.JSONDecode,HttpService,raw)
    if not decoded or type(manifest)~="table" or manifest.DumpId~=currentDumpId or manifest.Complete~=true then return false end
    local folder=recoveryState.Folder
    local removed=false
    if type(delfolder)=="function" then removed=pcall(delfolder,folder) end
    if not removed and type(delfile)=="function" then
        removed=true
        for stream,sequence in pairs(recoveryState.Sequences) do
            for i=1,sequence do
                local path=string.format("%s/%s_%06d.json",folder,string.lower(stream),i)
                if not pcall(delfile,path) then removed=false end
            end
        end
        for _,name in ipairs({"index.json","status.json"}) do pcall(delfile,folder.."/"..name) end
    end
    if removed and type(isfile)=="function" then
        for stream,sequence in pairs(recoveryState.Sequences) do
            if sequence>0 then
                local checked,exists=pcall(isfile,string.format("%s/%s_%06d.json",folder,string.lower(stream),sequence))
                if not checked or exists then removed=false; break end
            end
        end
    end
    if removed then
        recoveryState.Folder=nil
        F.log("Recovery: completed run checkpoints removed")
    end
    return removed
end

function F.run()
    if type(shared) == "table" then
        activeRegistry = shared
        if type(activeRegistry.__AverynDumperActive) == "table"
            and activeRegistry.__AverynDumperActive.JobId == tostring(game.JobId)
        then
            warn("GameStructureDump: a dump is already running in this server; duplicate execution ignored.")
            return
        end
        activeRegistryToken = { JobId = tostring(game.JobId), StartedAt = os.clock() }
        activeRegistry.__AverynDumperActive = activeRegistryToken
    end
    if not SELECTION.InteractionResearch then SELECTION.ClosureResearch = false end
    if not SELECTION.Runtime then
        SELECTION.OutgoingHook = false
        SELECTION.CallbackTrace = false
    end
    local chosen = {}
    for name, enabled in pairs(SELECTION) do
        if enabled then chosen[#chosen + 1] = name end
    end
    table.sort(chosen)
    F.log("Starting dump | " .. table.concat(chosen, ", "))
    F.log("Static snapshot first; bounded runtime capture and verified recovery cleanup enabled")
    CONFIG.GuiCapture = SELECTION.GUI
    CONFIG.VisualCapture = SELECTION.Visuals
    visualPerformanceStats = F.newVisualPerformanceSummary()
    CONFIG.RuntimeTrace = SELECTION.Runtime or SELECTION.InteractionResearch
    CONFIG.RuntimeTraceOutgoingRemotes = SELECTION.Runtime and SELECTION.OutgoingHook
    CONFIG.V38CaptureCallbackCalls = SELECTION.Runtime and SELECTION.CallbackTrace
    CONFIG.RuntimeTraceGui = SELECTION.Runtime and SELECTION.GUI
    CONFIG.DecompileLocalScripts = SELECTION.LocalSources
    CONFIG.DecompileModuleScripts = SELECTION.ModuleSources
    CONFIG.RuntimePrimeBeforeSnapshot = false
    clientDecompileStats.Enabled = CONFIG.DecompileLocalScripts
    moduleDecompileStats.Enabled = CONFIG.DecompileModuleScripts
    if not capabilities.writefile then
        warn("GameStructureDump: writefile is unavailable; dump aborted.")
        return
    end
    local folderOk, folderError = F.selectOutputFolder()
    if not folderOk then
        warn("GameStructureDump: " .. tostring(folderError))
        return
    end
    F.log("Output folder: " .. OUTPUT_FOLDER)

    local guidOk, guid = pcall(function()
        return HttpService:GenerateGUID(false)
    end)

    currentDumpId = guidOk and guid or string.format("%d-%d", os.time(), math.floor(os.clock() * 1000))
    if type(readfile) == "function" then
        F.ensureFolder(RECOVERY_FOLDER)
        local oldCrashOk, oldCrashText = pcall(readfile, CRASH_FILE)
        if oldCrashOk and type(oldCrashText) == "string" then
            local decodeOk, oldCrash = pcall(HttpService.JSONDecode, HttpService, oldCrashText)
            if decodeOk and type(oldCrash) == "table" and oldCrash.Status == "LuaException" then
                local archiveName = F.sanitizeFileComponent(oldCrash.DumpId or tostring(os.time()))
                F.writeSafe(RECOVERY_FOLDER .. "/crash_" .. archiveName .. ".json", oldCrashText)
            end
        end
        local previousOk, previousText = pcall(readfile, MANIFEST_FILE)
        if previousOk and type(previousText) == "string" then
            local decodedOk, previous = pcall(HttpService.JSONDecode, HttpService, previousText)
            if decodedOk and type(previous) == "table" and previous.Status == "InProgress" then
                local detailsOk, detailsText = pcall(readfile, DIAGNOSTICS_FILE)
                local details = nil
                if detailsOk and type(detailsText) == "string" then
                    local parsedOk, parsed = pcall(HttpService.JSONDecode, HttpService, detailsText)
                    if parsedOk then details = parsed end
                end
                local previousId = F.sanitizeFileComponent(previous.DumpId or tostring(os.time()))
                local previousReport = F.encodeJSON({
                    Status = "PreviousRunInterrupted",
                    Note = "An unfinished run was found; a native crash, teleport or manual stop cannot be distinguished here.",
                    DetectedAtUnix = os.time(),
                    PreviousManifest = previous, PreviousDiagnostics = details
                }, "previous_run_interrupted.json")
                F.writeSafe(RECOVERY_FOLDER .. "/previous_" .. previousId .. ".json", previousReport)
                F.writeSafe(PREVIOUS_RUN_FILE, previousReport)
            end
        end
    end
    initRecovery()
    F.writeSafe(CRASH_FILE, F.encodeJSON({
        DumpId = currentDumpId, Status = "NoLuaCrashRecorded",
        Note = "A native client crash cannot be caught by Luau; consult diagnostics.json and recovery/ if the run is interrupted."
    }, "crash_report.json"))
    snapshotBusy = true
    checkpointStage("static_start")
    runtimeStartedAt = os.clock()
    F.log("Startup: script discovery")
    F.startScriptDiscovery()
    F.Capture39.prepare()

    if SELECTION.AvatarInspection and not SELECTION.Structure and not SELECTION.GUI
        and not SELECTION.Remotes and not SELECTION.Scripts and not SELECTION.Values
        and not SELECTION.PlayersTools and not SELECTION.Visuals and not SELECTION.Runtime
        and not SELECTION.LocalSources and not SELECTION.ModuleSources then
        checkpointStage("avatar_inspection_only")
        snapshotBusy = false
        snapshotFinalized = true
        F.finishRuntimeTraceAfterSnapshot()
        local avatarWrittenFiles={}
        F.V38.export(avatarWrittenFiles)
        F.writeJSONDocument(INSTANCES_FILE, F.buildInstanceIndex(), "instances.json", avatarWrittenFiles, false)
        snapshotBusy = false
        snapshotFinalized = true
        F.writeSafe(ERRORS_FILE, F.encodeJSON(errors, "errors.json"))
        F.writeSafe(WARNINGS_FILE, F.encodeJSON(warnings, "warnings.json"))
        F.writeSafe(META_FILE, F.encodeJSON({
            Schema = SCHEMA_NAME, SchemaVersion = SCHEMA_VERSION,
            DumpId = currentDumpId, Mode = "AvatarInspectionOnly", Selection = SELECTION,
            GeneratedAtUnix = os.time(), ElapsedSeconds = os.clock() - started,
            AvatarInspectionFile = AVATAR_INSPECTION_FILE,
            AvatarRecords = #F.avatarInspection.Records, AvatarPlayers = F.avatarInspection.UniquePlayers,
            Errors = #errors, Warnings = #warnings
        }, "meta.json"))
        F.writeSafe(MANIFEST_FILE, F.encodeJSON({
            Schema = SCHEMA_NAME, SchemaVersion = SCHEMA_VERSION,
            DumpId = currentDumpId, Complete = true, Status = "Complete",
            Stage = "complete", Mode = "AvatarInspectionOnly", Selection = SELECTION,
            Folder = OUTPUT_FOLDER, Files = avatarWrittenFiles,
            GeneratedAtUnix = os.time()
        }, "manifest.json"))
        currentStage = "complete"
        if flushRecovery then flushRecovery(true) end
        F.cleanupCompletedRecovery(avatarWrittenFiles, true)
        if writeDiagnostics then writeDiagnostics("Complete") end
        F.stopScriptDiscovery()
        F.log("Avatar inspection finished:", AVATAR_INSPECTION_FILE)
        print("dump finished")
        return
    end

    if not SELECTION.Structure and not SELECTION.GUI and not SELECTION.Remotes
        and not SELECTION.Scripts and not SELECTION.Values and not SELECTION.PlayersTools
        and not SELECTION.Visuals and not SELECTION.LocalSources and not SELECTION.ModuleSources
        and not SELECTION.InteractionResearch then
        snapshotBusy = false
        snapshotFinalized = true
        checkpointStage("runtime_only")
        F.finishRuntimeTraceAfterSnapshot()
        local runtimeWrittenFiles={}
        F.V38.export(runtimeWrittenFiles)
        F.writeJSONDocument(INSTANCES_FILE, F.buildInstanceIndex(), "instances.json", runtimeWrittenFiles, false)
        if SELECTION.AvatarInspection then
            F.finishAvatarInspection()
        end
        F.writeSafe(ERRORS_FILE, F.encodeJSON(errors, "errors.json"))
        F.writeSafe(WARNINGS_FILE, F.encodeJSON(warnings, "warnings.json"))
        F.writeSafe(META_FILE, F.encodeJSON({
            Schema = SCHEMA_NAME, SchemaVersion = SCHEMA_VERSION,
            DumpId = currentDumpId, Mode = "RuntimeOnly", Selection = SELECTION,
            GeneratedAtUnix = os.time(), ElapsedSeconds = os.clock() - started,
            Events = #runtimeEventRecords, GuiChanges = #guiCapture.Records,
            RecoveryFolder = recoveryState.Folder, Errors = #errors, Warnings = #warnings,
            AvatarInspectionFile = SELECTION.AvatarInspection and AVATAR_INSPECTION_FILE or nil,
            AvatarRecords = SELECTION.AvatarInspection and #F.avatarInspection.Records or nil
        }, "meta.json"))
        F.writeSafe(MANIFEST_FILE, F.encodeJSON({
            Schema = SCHEMA_NAME, SchemaVersion = SCHEMA_VERSION,
            DumpId = currentDumpId, Complete = true, Status = "Complete",
            Stage = "complete", Mode = "RuntimeOnly", Selection = SELECTION,
            Folder = OUTPUT_FOLDER, Files=runtimeWrittenFiles, GeneratedAtUnix = os.time()
        }, "manifest.json"))
        currentStage = "complete"
        if flushRecovery then flushRecovery(true) end
        if recoveryState.Folder then
            F.writeSafe(recoveryState.Folder .. "/status.json", F.encodeJSON({
                DumpId = currentDumpId, Status = "Complete", Stage = currentStage,
                Saved = recoveryState.Saved
            }, "recovery_status.json"))
        end
        F.cleanupCompletedRecovery(runtimeWrittenFiles, true)
        if writeDiagnostics then writeDiagnostics("Complete") end
        F.stopScriptDiscovery()
        F.log("Runtime-only dump finished:", OUTPUT_FOLDER)
        return
    end

    checkpointStage("prepare_players")
    if SELECTION.PlayersTools or SELECTION.InteractionResearch then
        F.preparePlayerDescriptors()
    end
    checkpointStage("select_snapshot_nodes")
    F.prepareSelectedSnapshotNodes()

    checkpointStage("snapshot_traversal")
    local rootId = F.assignInstanceId(game)
    F.updateInstanceMeta(game, rootId, nil, "game", "DataModel", "game")

    local root = {
        Id = rootId,
        Name = "game",
        ClassName = "DataModel",
        Path = "game",
        Attributes = F.optionalMap(F.getAttributes(game)),
        Tags = F.getTags(game),
        Properties = {
            Name = F.sanitizeString(game.Name),
            PlaceId = game.PlaceId,
            GameId = game.GameId,
            JobId = F.sanitizeString(game.JobId)
        },
        Children = {}
    }

    if journalRecord then
        journalRecord("Snapshot", { Id = rootId, ParentId = nil, Name = "game",
            ClassName = "DataModel", Path = "game", Properties = root.Properties,
            Attributes = root.Attributes, Tags = root.Tags })
    end
    if flushRecovery then flushRecovery(true) end
    for _, service in ipairs(F.getSortedChildren(game)) do
        if selectedSnapshotNodes and not selectedSnapshotNodes[service] then continue end
        local serviceName = F.safeName(service)
        if CONFIG.SkipEngineInternals and (serviceName == "CorePackages" or serviceName == "CoreGui") then
            root.SkippedEngineServices = root.SkippedEngineServices or {}
            root.SkippedEngineServices[#root.SkippedEngineServices + 1] = serviceName
            continue
        end
        local ok, result, status = pcall(
            dumpNode,
            service,
            rootId,
            {
                InventorySource = nil,
                ToolState = nil,
                ParentObject = game
            }
        )

        if ok then
            if result then
                table.insert(root.Children, result)
            elseif status == nil then
                F.recordError("DumpRootChild", service, "dumpNode returned no data")
            end
        else
            F.recordError("DumpRootChild", service, result)
            table.insert(root.Children, F.makeFailedNode(service, rootId, result))
        end
    end

    F.logProgress(true, "snapshot complete")
    snapshotFinalized = true
    checkpointStage("finalize_indexes")
    F.finalizeIndexes()

    table.clear(traversedInstances)

    local snapshotElapsed = os.clock() - started
    local writtenFiles = {}

    checkpointStage("write_structure_text")
    if SELECTION.Structure then
        local treeLines = F.makeTree(root)
        F.writeTextDocument(TREE_FILE, table.concat(treeLines, "\n"), writtenFiles, true)
    end
    F.releaseTemporaryMemory()

    checkpointStage("write_visual_assets")
    if SELECTION.Visuals then
        F.writeJSONDocument(VISUAL_ASSETS_FILE,
            F.buildVisualDocument(visualSnapshotRecords, false),
            "visual_assets.json", writtenFiles, false)
    end
    table.clear(visualSnapshotRecords)

    checkpointStage("write_gui_index")
    if SELECTION.GUI then
        F.writeJSONDocument(GUI_FILE, {
            Total = #guiCapture.Snapshot,
            Omitted = guiCapture.SnapshotOmitted,
            Elements = guiCapture.Snapshot,
            IndexedPropertiesSource = SELECTION.Structure and CONFIG.CompactSecondaryIndexes and "structure.json" or nil
        }, "gui.json", writtenFiles, true)
    end
    table.clear(guiCapture.Snapshot)

    checkpointStage("write_structure_json")
    if SELECTION.Structure then
        F.writeJSONDocument(STRUCTURE_FILE, root, "structure.json", writtenFiles, true)
    end
    root = nil
    F.releaseTemporaryMemory()

    checkpointStage("build_instance_index")
    local instanceIndex = F.buildInstanceIndex()
    local instanceCount = #instanceIndex
    local pathStats = F.buildPathStats(instanceIndex)

    checkpointStage("prepare_instances")
    -- The final identity index is exported once, after dynamic discovery.

    checkpointStage("build_state_index")
    local stateDocument = F.buildStateIndex(instanceIndex)
    stateDocument.PathCollisions = pathStats
    stateDocument.PlayerReferenceCount = #playerReferences
    stateDocument.ValueRecordCount = #valueRecords

    checkpointStage("write_state")
    if SELECTION.Structure then
        F.writeJSONDocument(STATE_FILE, stateDocument, "state.json", writtenFiles, true)
    end
    stateDocument = nil
    instanceIndex = nil

    -- Resolve early references now and retain the identity index through the post-snapshot window.
    F.backfillRuntimeIds()
    -- Retain identity metadata until the dynamic capture is exported.
    F.releaseTemporaryMemory()

    checkpointStage("write_static_indexes")
    local inventory = F.buildInventory()
    local playerIndex = F.buildPlayerIndex()

    local remotesDocument = {
        Total = F.totalRemoteCount(),
        RemoteEvents = remoteIndex.RemoteEvents,
        UnreliableRemoteEvents = remoteIndex.UnreliableRemoteEvents,
        RemoteFunctions = remoteIndex.RemoteFunctions,
        BindableEvents = remoteIndex.BindableEvents,
        BindableFunctions = remoteIndex.BindableFunctions
    }

    local scriptsDocument = {
        Total = F.totalScriptCount(),
        LocalScripts = scriptIndex.LocalScripts,
        ModuleScripts = scriptIndex.ModuleScripts,
        Scripts = scriptIndex.Scripts,
        CoreScripts = scriptIndex.CoreScripts
    }

    local valuesDocument = {
        Total = #valueRecords,
        Values = valueRecords
    }

    local playerReferencesDocument = {
        Total = #playerReferences,
        References = playerReferences
    }

    if SELECTION.Structure then
    F.writeJSONDocument(TAGS_FILE, { Total = #tagRecords, Omitted = tagOmitted,
            Counts = tagCounts, TaggedInstances = tagRecords }, "tags.json", writtenFiles, false)
        F.writeJSONDocument(INTERACTIONS_FILE, { Total = #interactionRecords,
            Omitted = interactionOmitted, Interactions = interactionRecords,
            IndexedPropertiesSource = CONFIG.CompactSecondaryIndexes and "structure.json" or nil },
            "interactions.json", writtenFiles, false)
        F.writeJSONDocument(PHYSICS_FILE, { Total = #physicsRecords,
            Omitted = physicsOmitted, JointsAndConstraints = physicsRecords,
            IndexedPropertiesSource = CONFIG.CompactSecondaryIndexes and "structure.json" or nil },
            "physics.json", writtenFiles, false)
    end
    if SELECTION.Remotes then F.writeJSONDocument(REMOTES_FILE, remotesDocument, "remotes.json", writtenFiles, true) end
    if SELECTION.PlayersTools then
        F.writeJSONDocument(INVENTORY_FILE, inventory, "inventory.json", writtenFiles, true)
        F.writeJSONDocument(TOOLS_FILE, toolRecords, "tools.json", writtenFiles, true)
        F.writeJSONDocument(PLAYERS_FILE, playerIndex, "players.json", writtenFiles, true)
        F.writeJSONDocument(PLAYER_REFERENCES_FILE, playerReferencesDocument,
            "player_references.json", writtenFiles, true)
    end
    if SELECTION.Values then
        F.writeJSONDocument(ATTRIBUTES_FILE, attributeIndex, "attributes.json", writtenFiles, true)
        F.writeJSONDocument(VALUES_FILE, valuesDocument, "values.json", writtenFiles, true)
    end
    inventory = nil
    playerIndex = nil
    playerDescriptors = {}

    F.releaseTemporaryMemory()
    selectedSnapshotNodes = nil
    snapshotBusy = false

    checkpointStage("runtime_post_capture")
    F.finishRuntimeTraceAfterSnapshot()
    F.stopScriptDiscovery()
    scriptsDocument.Total = F.totalScriptCount()
    for _, bucket in pairs(scriptIndex) do F.sortRecordsByPath(bucket) end
    scriptsDocument.ActorContexts = F.exportActorContexts()
    scriptsDocument.Discovery = {
        Discovered = F.scriptDiscovery.Discovered,
        FirstRegisteredByAlternateSource = F.scriptDiscovery.Dynamic,
        DetachedAtDiscovery = F.scriptDiscovery.Detached,
        OutsideGameAtDiscovery = F.scriptDiscovery.OutsideGame,
        BytecodeCaptured = F.scriptDiscovery.CapturedBytecode,
        BytecodeWriteFailures = F.scriptDiscovery.CaptureFailures,
        Providers = F.scriptDiscovery.ProviderStats,
        AvailableAPIs = {
            getscripts = capabilities.getscripts,
            getrunningscripts = capabilities.getrunningscripts,
            getloadedmodules = capabilities.getloadedmodules,
            getnilinstances = capabilities.getnilinstances,
            getinstances = capabilities.getinstances
        }
    }
    if SELECTION.Scripts or SELECTION.LocalSources or SELECTION.ModuleSources then
        F.writeJSONDocument(SCRIPTS_FILE, scriptsDocument, "scripts_pre_decompile.json", nil, false)
    end
    checkpointStage("decompile_localscripts")
    F.decompileQueuedClientScripts(scriptsDocument)
    checkpointStage("decompile_modules")
    F.decompileQueuedModules(scriptsDocument)
    if SELECTION.Scripts or SELECTION.LocalSources or SELECTION.ModuleSources then
        F.writeJSONDocument(SCRIPTS_FILE, scriptsDocument, "scripts.json", writtenFiles, true)
        F.writeJSONDocument(SOURCE_COVERAGE_FILE, F.buildSourceCoverageDocument(),
            "source_coverage.json", writtenFiles, false)
    end
    if SELECTION.InteractionResearch then
        checkpointStage("interaction_research_export")
        local candidates = {}
        local normalizedCounts = {}
        for _, bucket in pairs(remoteIndex) do
            for _, entry in ipairs(bucket) do
                local normalized = F.normalizeComparisonPath(entry.Path)
                local key = entry.ClassName .. "|" .. normalized
                normalizedCounts[key] = (normalizedCounts[key] or 0) + 1
                candidates[#candidates + 1] = {
                    Path = entry.Path, NormalizedPath = normalized,
                    StableKey = key, Name = entry.Name, ClassName = entry.ClassName,
                    ParentId = entry.ParentId, Attributes = entry.Attributes,
                    Tags = entry.Tags, Client = entry.Client,
                    LooksSessionGenerated = normalized ~= entry.Path
                }
            end
        end
        table.sort(candidates, function(a, b)
            return a.StableKey < b.StableKey or
                (a.StableKey == b.StableKey and a.Path < b.Path)
        end)
        for _, entry in ipairs(candidates) do
            entry.NormalizedPathGroupCount = normalizedCounts[entry.StableKey]
            entry.NormalizedPathAmbiguous = normalizedCounts[entry.StableKey] > 1
        end
        local scripts = {}
        for _, bucket in pairs(scriptIndex) do
            for _, entry in ipairs(bucket) do
                scripts[#scripts + 1] = {
                    ClassName = entry.ClassName, Path = entry.Path,
                    StableKey = entry.ClassName .. "|" .. F.normalizeComparisonPath(entry.Path),
                    Decompile = entry.Decompile
                }
            end
        end
        table.sort(scripts, function(a, b) return a.StableKey < b.StableKey end)
        local tools = {}
        for _, entry in ipairs(toolRecords) do
            tools[#tools + 1] = {
                Name = entry.Name, Path = entry.Path,
                NormalizedPath = F.normalizeComparisonPath(entry.Path),
                InventorySource = entry.Source,
                Location = entry.Location,
                IsLocalPlayer = entry.IsLocalPlayer,
                Attributes = entry.Attributes, Properties = entry.Properties
            }
        end
        F.writeJSONDocument(INTERACTION_RESEARCH_FILE, {
            Schema = "Averyn.InteractionResearch", Version = 1,
            DumpId = currentDumpId,
            PlaceId = game.PlaceId, GameId = game.GameId, JobId = F.sanitizeString(game.JobId),
            Method = "Passive enumeration and interaction observation; optional source analysis and outbound trace",
            Caveats = {
                "Client observation cannot reveal server-only source or authoritative validation.",
                "Normalized high-entropy path components are patterns, not guaranteed identities.",
                "Instance IDs are dump-local, not stable across servers.",
                "A matching remote path does not prove identical argument schemas.",
                "Outgoing FireServer/InvokeServer activity requires the opt-in hook; without it, it is unobserved."
            },
            OutgoingHookEnabled = CONFIG.RuntimeTraceOutgoingRemotes,
            OutgoingHookInstalled = runtimeOutgoingHookInstalled,
            SourcesSucceeded = clientDecompileStats.Succeeded + moduleDecompileStats.Succeeded,
            SourceReferenceCount = #interactionSourceReferences,
            SourceReferenceRecordsDropped = interactionSourceRefsDropped,
            RemoteCount = #candidates, Remotes = candidates,
            Scripts = scripts, Tools = tools,
            RemoteUsageFile = SELECTION.Runtime and REMOTE_USAGE_FILE or nil,
            ToolObservations = interactionToolCounts,
            RemoteLifecycle = interactionRemoteLifecycleCounts,
            EventsSaved = #interactionEvents, EventsDropped = interactionDropped
        }, "interaction_research.json", writtenFiles, true)
        F.writeJSONDocument(INTERACTION_EVENTS_FILE, {
            DumpId = currentDumpId, Total = #interactionEvents, Dropped = interactionDropped,
            Description = "Client-observed tool and interaction events and remote lifecycle; server activity is not fully visible",
            Events = interactionEvents
        }, "interaction_events.json", writtenFiles, false)
        F.writeJSONDocument(SOURCE_REFERENCES_FILE, {
            DumpId = currentDumpId, Total = #interactionSourceReferences,
            Dropped = interactionSourceRefsDropped, Records = interactionSourceReferences
        }, "source_references.json", writtenFiles, false)
        F.writeJSONDocument(CONNECTION_RESEARCH_FILE, {
            DumpId = currentDumpId,
            Enabled = SELECTION.ClosureResearch,
            Total = #interactionConnectionRecords,
            Dropped = interactionConnectionDropped,
            Description = "Best-effort callback and upvalue inspection for supported native interaction signals. Snapshot-only evidence.",
            Records = interactionConnectionRecords
        }, "connection_research.json", writtenFiles, false)
    end
    if SELECTION.Runtime then F.writeJSONDocument(REMOTE_USAGE_FILE, {
        DumpId = currentDumpId, TotalUniqueRemotes = #remoteUsageRecords,
        OmittedRemotesDueToCap = remoteUsageOverflow,
        Coverage = "Observed incoming and outgoing calls for this run, cumulative (not just rolling window)",
        Remotes = remoteUsageRecords
    }, "remote_usage.json", writtenFiles, false) end

    if SELECTION.Runtime and SELECTION.Visuals then F.writeJSONDocument(
        RUNTIME_VISUAL_ASSETS_FILE,
        F.buildVisualDocument(visualDynamicRecords, true),
        "runtime_visual_assets.json", writtenFiles, false
    ) end

    if SELECTION.Runtime then
    local runtimeEventsDocument = F.makeRuntimeEventDocument(runtimeEventRecords, nil)
    runtimeEventsDocument.CategoryTotals = {
        RemoteEvent = #runtimeEventCategoryRecords.RemoteEvent,
        UnreliableRemoteEvent = #runtimeEventCategoryRecords.UnreliableRemoteEvent,
        RemoteFunction = #runtimeEventCategoryRecords.RemoteFunction,
        Other = #runtimeEventCategoryRecords.Other
    }
    runtimeEventsDocument.CategoryDroppedDueToCap = runtimeEventCategoryDropped

    F.writeJSONDocument(RUNTIME_FILES.Gui, {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeTraceGui,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Observed = guiCapture.ObservedCount,
        ObserverOmissions = guiCapture.OmittedObservers,
        Total = #guiCapture.Records,
        Changes = guiCapture.Records
    }, "runtime_gui.json", writtenFiles, false)

    local runtimeValuesDocument = {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeTrace,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Total = #runtimeValueRecords,
        Changes = runtimeValueRecords
    }

    local runtimeAttributesDocument = {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeTrace,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Total = #runtimeAttributeRecords,
        Changes = runtimeAttributeRecords
    }

    local runtimeCharacterDocument = {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeTraceCharacter,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        SampleInterval = CONFIG.RuntimeCharacterSampleInterval,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Total = #runtimeCharacterRecords,
        Records = runtimeCharacterRecords
    }

    local runtimeLogsDocument = {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeCaptureLogs,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Total = #runtimeLogRecords,
        Records = runtimeLogRecords
    }

    local runtimeTimelineDocument = {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeTrace,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Total = #runtimeTimelineRecords,
        Timeline = runtimeTimelineRecords
    }

    local runtimeDisconnectDocument = {
        DumpId = currentDumpId,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        ErrorMessages = runtimeErrorRecords
    }

    local runtimeHooksDocument = {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeTraceHookDiagnostics,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Total = #runtimeHookState.HookRecords,
        Records = runtimeHookState.HookRecords
    }

    local runtimeHookIntegrityDocument = {
        DumpId = currentDumpId,
        Enabled = CONFIG.RuntimeTraceHookDiagnostics,
        Active = runtimeTraceActive,
        Frozen = runtimeHookState.Frozen,
        FreezeInfo = runtimeHookState.FreezeInfo,
        RollingWindow = true,
        WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
        ElapsedSeconds = F.Capture39 and F.Capture39.captureElapsed or math.max(0, os.clock() - runtimeStartedAt),
        Baseline = runtimeHookState.HookIntegrityBaseline,
        LastSnapshot = runtimeHookState.HookIntegrityLast,
        Total = #runtimeHookState.HookIntegrityRecords,
        Records = runtimeHookState.HookIntegrityRecords
    }

    F.writeJSONDocument(
        RUNTIME_FILES.Events,
        runtimeEventsDocument,
        "runtime_events.json",
        writtenFiles,
        false
    )
    F.writeJSONDocument(
        RUNTIME_FILES.EventsRemoteEvent,
        F.makeRuntimeEventDocument(runtimeEventCategoryRecords.RemoteEvent, "RemoteEvent"),
        "runtime_events_remote_event.json",
        writtenFiles,
        false
    )
    F.writeJSONDocument(
        RUNTIME_FILES.EventsUnreliableRemoteEvent,
        F.makeRuntimeEventDocument(runtimeEventCategoryRecords.UnreliableRemoteEvent, "UnreliableRemoteEvent"),
        "runtime_events_unreliable_remote_event.json",
        writtenFiles,
        false
    )
    F.writeJSONDocument(
        RUNTIME_FILES.EventsRemoteFunction,
        F.makeRuntimeEventDocument(runtimeEventCategoryRecords.RemoteFunction, "RemoteFunction"),
        "runtime_events_remote_function.json",
        writtenFiles,
        false
    )
    F.writeJSONDocument(
        RUNTIME_FILES.EventsOther,
        F.makeRuntimeEventDocument(runtimeEventCategoryRecords.Other, "Other"),
        "runtime_events_other.json",
        writtenFiles,
        false
    )
    F.writeJSONDocument(
        RUNTIME_FILES.Values,
        runtimeValuesDocument,
        "runtime_values.json",
        writtenFiles,
        false
    )
    F.writeJSONDocument(
        RUNTIME_FILES.Attributes,
        runtimeAttributesDocument,
        "runtime_attributes.json",
        writtenFiles,
        false
    )
    F.writeJSONDocument(
        RUNTIME_FILES.Character,
        runtimeCharacterDocument,
        "runtime_character.json",
        writtenFiles,
        false
    )
    F.writeJSONDocument(
        RUNTIME_FILES.Logs,
        runtimeLogsDocument,
        "runtime_logs.json",
        writtenFiles,
        false
    )
    F.writeJSONDocument(
        RUNTIME_FILES.Timeline,
        runtimeTimelineDocument,
        "runtime_timeline.json",
        writtenFiles,
        false
    )
    F.writeJSONDocument(
        RUNTIME_FILES.Disconnect,
        runtimeDisconnectDocument,
        "runtime_disconnect.json",
        writtenFiles,
        false
    )
    F.writeJSONDocument(
        RUNTIME_FILES.Hooks,
        runtimeHooksDocument,
        "runtime_hooks.json",
        writtenFiles,
        false
    )
    F.writeJSONDocument(
        RUNTIME_FILES.HookIntegrity,
        runtimeHookIntegrityDocument,
        "runtime_hook_integrity.json",
        writtenFiles,
        false
    )

    end
    if SELECTION.AvatarInspection then
        F.finishAvatarInspection()
        F.writeJSONDocument(AVATAR_INSPECTION_FILE, F.avatarInspectionDocument(),
            "avatar_inspection.json", writtenFiles, true)
    end
    F.V38.export(writtenFiles)
    if SELECTION.Structure or SELECTION.Runtime or SELECTION.Scripts or SELECTION.LocalSources or SELECTION.ModuleSources then
        F.writeJSONDocument(INSTANCES_FILE, F.buildInstanceIndex(), "instances.json", writtenFiles, SELECTION.Structure)
    end
    F.writeJSONDocument(WARNINGS_FILE, warnings, "warnings.json", writtenFiles, true)

    local totalElapsed = os.clock() - started
    local meta = {
        Schema = SCHEMA_NAME,
        SchemaVersion = SCHEMA_VERSION,
        DumpId = currentDumpId,
        GeneratedAtUnix = os.time(),
        Recovery = { Folder = recoveryState.Folder, Sequences = recoveryState.Sequences,
            Saved = recoveryState.Saved, FailedWrites = recoveryState.FailedWrites },
        Selection = SELECTION,
        OutputFolder = OUTPUT_FOLDER,
        AvatarInspection = SELECTION.AvatarInspection and {
            File = AVATAR_INSPECTION_FILE,
            Records = #F.avatarInspection.Records,
            UniquePlayers = F.avatarInspection.UniquePlayers,
            CapturePeriodSeconds = CONFIG.RuntimeTracePostSeconds,
            ReadOnly = true
        } or nil,
        AdditionalIndexes = SELECTION.Structure and { TAGS_FILE, INTERACTIONS_FILE, PHYSICS_FILE } or {},
        IdSemantics = "Snapshot-local. IDs are stable only inside this dump.",
        PathSemantics = "Human-readable path. Paths are not guaranteed to be unique.",
        Game = {
            Name = F.sanitizeString(game.Name),
            PlaceId = game.PlaceId,
            GameId = game.GameId,
            JobId = F.sanitizeString(game.JobId),
            CreatorId = F.avatarRead(game, "CreatorId"),
            CreatorType = F.avatarRead(game, "CreatorType"),
            PlaceVersion = F.avatarRead(game, "PlaceVersion")
        },
        V38 = {
            CoverageFile = OUTPUT_FOLDER .. "/coverage.json",
            RigHierarchyFile = SELECTION.AvatarInspection and OUTPUT_FOLDER .. "/rig_hierarchy.json" or nil,
            RuntimeEventsFile = SELECTION.Runtime and OUTPUT_FOLDER .. "/runtime_v38_events.json" or nil,
            AssetCatalogueFile = (SELECTION.Visuals or SELECTION.AvatarInspection) and OUTPUT_FOLDER .. "/asset_catalogue.json" or nil,
            SourceGraphFile = (SELECTION.LocalSources or SELECTION.ModuleSources) and OUTPUT_FOLDER .. "/source_dependency_graph.json" or nil,
            Observers = F.V38.ObservedTotal or 0, RuntimeEvents = F.V38.EventTotal or 0,
            EventsOmitted = F.V38.EventOmitted
        },
        Player = LocalPlayer and {
            Name = F.safeName(LocalPlayer),
            UserId = LocalPlayer.UserId
        } or nil,
        Stats = {
            Instances = instanceCount,
            DescendantInstances = nodeCount,
            RegisteredIds = nextInstanceId,
            RemotesAndBindables = F.totalRemoteCount(),
            Scripts = F.totalScriptCount(),
            ClientRunContextScriptsQueued = clientDecompileStats.RunContextClientQueued,
            ClientRunContextScriptsDecompiled = clientDecompileStats.RunContextClientSucceeded,
            LocalScriptsQueuedForDecompile = clientDecompileStats.Queued - clientDecompileStats.RunContextClientQueued,
            LocalScriptsDecompiled = clientDecompileStats.Succeeded - clientDecompileStats.RunContextClientSucceeded,
            LocalScriptsDecompileFailed = clientDecompileStats.Failed - clientDecompileStats.RunContextClientFailed,
            LocalScriptsDecompileSkipped = clientDecompileStats.Skipped - clientDecompileStats.RunContextClientSkipped,
            ModuleScriptsQueuedForDecompile = moduleDecompileStats.Queued,
            ModuleScriptsDecompiled = moduleDecompileStats.Succeeded,
            ModuleScriptsDecompileFailed = moduleDecompileStats.Failed,
            ModuleScriptsDecompileSkipped = moduleDecompileStats.Skipped,
            ObjectsWithAttributes = #attributeIndex,
            ValueBaseRecords = #valueRecords,
            GuiElements = guiCapture.SnapshotSaved,
            GuiSnapshotOmitted = guiCapture.SnapshotOmitted,
            PlayerReferences = #playerReferences,
            Tools = #toolRecords,
            TaggedInstances = #tagRecords,
            Interactions = #interactionRecords,
            Physics = #physicsRecords,
            RemotesObservedWithCalls = #remoteUsageRecords,
            DuplicatePathGroups = pathStats.DuplicatePathGroups,
            InstancesInDuplicatePaths = pathStats.InstancesInDuplicatePaths,
            Errors = #errors,
            Warnings = #warnings,
            SanitizedInvalidUtf8UniqueStrings = invalidUtf8StringCount,
            InvalidClassNames = invalidClassNameCount,
            SnapshotSeconds = snapshotElapsed,
            ElapsedSeconds = totalElapsed
        },
        LocalScriptDecompiler = {
            Enabled = CONFIG.DecompileLocalScripts,
            CaptureClientRunContextScripts = CONFIG.CaptureClientRunContextScripts,
            ExecutorDecompilerFallback = CONFIG.UseExecutorDecompilerFallback and capabilities.decompile,
            SourceCoverageFile = (SELECTION.Scripts or SELECTION.LocalSources or SELECTION.ModuleSources) and SOURCE_COVERAGE_FILE or nil,
            Endpoint = CONFIG.ModuleDecompilerEndpoint,
            MaxScripts = CONFIG.LocalDecompilerMaxScripts,
            Workers = CONFIG.LocalDecompilerWorkers,
            TimeoutSeconds = CONFIG.LocalDecompilerTimeout,
            OutputFolder = currentClientSourcesFolder or CLIENT_SOURCES_FOLDER,
            Stats = clientDecompileStats
        },
        ModuleDecompiler = {
            Enabled = CONFIG.DecompileModuleScripts,
            ExecutorDecompilerFallback = CONFIG.UseExecutorDecompilerFallback and capabilities.decompile,
            Endpoint = CONFIG.ModuleDecompilerEndpoint,
            Workers = CONFIG.ModuleDecompilerWorkers,
            TimeoutSeconds = CONFIG.ModuleDecompilerTimeout,
            Ignore = CONFIG.ModuleDecompilerIgnore,
            RetryCount = CONFIG.ModuleDecompilerRetryCount,
            AbortAfterTimeouts = CONFIG.ModuleDecompilerAbortAfterTimeouts,
            OutputFolder = currentModuleSourcesFolder or MODULE_SOURCES_FOLDER,
            Stats = moduleDecompileStats
        },
        GuiCapture = {
            Enabled = CONFIG.GuiCapture,
            SnapshotCount = guiCapture.SnapshotSaved,
            SnapshotOmitted = guiCapture.SnapshotOmitted,
            RuntimeTraceEnabled = CONFIG.RuntimeTraceGui,
            ObservedObjects = guiCapture.ObservedCount,
            ObserverOmissions = guiCapture.OmittedObservers,
            RuntimeChanges = #guiCapture.Records,
            Files = { GUI_FILE, RUNTIME_FILES.Gui }
        },
        VisualCapture = {
            Enabled = CONFIG.VisualCapture,
            SnapshotCount = visualSnapshotSaved,
            DynamicCount = #visualDynamicRecords,
            SnapshotOmitted = visualSnapshotOmitted,
            DynamicOmitted = visualDynamicOmitted,
            EssentialOverflowSaved = visualEssentialOverflowSaved,
            AnimationPlaybackCount = #visualAnimationPlaybackRecords,
            AnimationPlaybackOmitted = visualAnimationPlaybackOmitted,
            TrackedAnimators = visualTrackedAnimatorCount,
            Files = { VISUAL_ASSETS_FILE, RUNTIME_VISUAL_ASSETS_FILE }
        },
        RuntimeTrace = {
            Enabled = SELECTION.Runtime,
            InteractionObserversEnabled = CONFIG.RuntimeTrace and SELECTION.InteractionResearch,
            Frozen = runtimeHookState.Frozen,
            FreezeInfo = runtimeHookState.FreezeInfo,
            PostSeconds = CONFIG.RuntimeTracePostSeconds,
            RingWindowSeconds = CONFIG.RuntimeRingWindowSeconds,
            IncomingRemotes = CONFIG.RuntimeTraceIncomingRemotes,
            OutgoingRemotes = CONFIG.RuntimeTraceOutgoingRemotes,
            OutgoingRemoteObservationMode = "PostCallPassive",
            DynamicRemotes = CONFIG.RuntimeTraceDynamicRemotes,
            ToolAttributes = CONFIG.RuntimeTraceToolAttributes,
            AllAttributes = CONFIG.RuntimeTraceAllAttributes,
            AllValues = CONFIG.RuntimeTraceAllValues,
            CaptureCaller = CONFIG.RuntimeCaptureCaller,
            CaptureCallerStack = CONFIG.RuntimeCaptureCallerStack,
            CallerStackDepth = CONFIG.RuntimeCallerStackDepth,
            CaptureInvokeReturns = CONFIG.RuntimeCaptureInvokeReturns,
            CaptureBuffers = CONFIG.RuntimeCaptureBuffers,
            MaxBufferBytes = CONFIG.RuntimeMaxBufferBytes,
            MaxSerializedTableItems = CONFIG.RuntimeMaxSerializedTableItems,
            MaxSerializedStringBytes = CONFIG.RuntimeMaxSerializedStringBytes,
            TraceCharacter = CONFIG.RuntimeTraceCharacter,
            CharacterSampleInterval = CONFIG.RuntimeCharacterSampleInterval,
            CaptureLogs = CONFIG.RuntimeCaptureLogs,
            TraceGui = CONFIG.RuntimeTraceGui,
            MaxObservedGui = CONFIG.RuntimeMaxObservedGui,
            MaxGuiChanges = CONFIG.RuntimeMaxGuiChanges,
            MaxLogRecords = CONFIG.RuntimeMaxLogRecords,
            TraceHookDiagnostics = CONFIG.RuntimeTraceHookDiagnostics,
            HookIntegrityInterval = CONFIG.RuntimeHookIntegrityInterval,
            MaxHookRecords = CONFIG.RuntimeMaxHookRecords,
            MaxHookIntegrityRecords = CONFIG.RuntimeMaxHookIntegrityRecords,
            FreezeOnDisconnectError = CONFIG.RuntimeFreezeOnDisconnectError,
            MaxEvents = CONFIG.RuntimeMaxEvents,
            MaxEventsPerCategory = CONFIG.RuntimeMaxEventsPerCategory,
            MaxValueChanges = CONFIG.RuntimeMaxValueChanges,
            MaxAttributeChanges = CONFIG.RuntimeMaxAttributeChanges,
            ObserverCaps = {
                Remotes = CONFIG.RuntimeMaxObservedRemotes,
                Attributes = CONFIG.RuntimeMaxObservedAttributes,
                Values = CONFIG.RuntimeMaxObservedValues
            },
            ObservedObjects = runtimeObserverCounts,
            MaxCharacterRecords = CONFIG.RuntimeMaxCharacterRecords,
            MaxTimelineRecords = CONFIG.RuntimeMaxTimelineRecords,
            Recorded = {
                Events = #runtimeEventRecords,
                RemoteEventEvents = #runtimeEventCategoryRecords.RemoteEvent,
                UnreliableRemoteEventEvents = #runtimeEventCategoryRecords.UnreliableRemoteEvent,
                RemoteFunctionEvents = #runtimeEventCategoryRecords.RemoteFunction,
                OtherEvents = #runtimeEventCategoryRecords.Other,
                ValueChanges = #runtimeValueRecords,
                AttributeChanges = #runtimeAttributeRecords,
                CharacterRecords = #runtimeCharacterRecords,
                GuiChanges = #guiCapture.Records,
                LogRecords = #runtimeLogRecords,
                TimelineRecords = #runtimeTimelineRecords,
                ErrorMessages = #runtimeErrorRecords,
                HookObservations = #runtimeHookState.HookRecords,
                HookIntegrityRecords = #runtimeHookState.HookIntegrityRecords
            },
            CategoryDroppedDueToCap = runtimeEventCategoryDropped
        },
        InteractionResearch = {
            Enabled = SELECTION.InteractionResearch,
            RemoteCount = F.totalRemoteCount(),
            ToolEvents = #interactionEvents,
            ToolEventsDropped = interactionDropped,
            SourceReferences = #interactionSourceReferences,
            SourceReferencesDropped = interactionSourceRefsDropped,
            ClosureResearchEnabled = SELECTION.ClosureResearch,
            ClosureSnapshots = #interactionConnectionRecords,
            Files = SELECTION.InteractionResearch and {
                INTERACTION_RESEARCH_FILE, INTERACTION_EVENTS_FILE, SOURCE_REFERENCES_FILE,
                CONNECTION_RESEARCH_FILE
            } or nil
        },
        Capabilities = capabilities
    }

    F.writeTextDocument(
        SUMMARY_FILE,
        F.buildSummary(totalElapsed, pathStats),
        writtenFiles,
        true
    )

    meta.Stats.Errors = #errors
    meta.Stats.Warnings = #warnings
    meta.Stats.ElapsedSeconds = os.clock() - started
    F.writeJSONDocument(META_FILE, meta, "meta.json", writtenFiles, true)

    F.writeJSONDocument(ERRORS_FILE, errors, "errors.json", writtenFiles, true)

    local complete = true
    for _, file in ipairs(writtenFiles) do
        if file.Required and not file.Success then
            complete = false
            break
        end
    end

    local manifest = {
        Schema = SCHEMA_NAME,
        SchemaVersion = SCHEMA_VERSION,
        DumpId = currentDumpId,
        Selection = SELECTION,
        OutputFolder = OUTPUT_FOLDER,
        Complete = complete,
        Status = complete and "Complete" or "Incomplete",
        Stage = "complete",
        HasErrors = #errors > 0,
        HasWarnings = #warnings > 0,
        GeneratedAtUnix = os.time(),
        IdSemantics = "Snapshot-local",
        Files = writtenFiles,
        Stats = {
            Instances = instanceCount,
            DescendantInstances = nodeCount,
            RegisteredIds = nextInstanceId,
            GuiElements = guiCapture.SnapshotSaved,
            GuiChanges = #guiCapture.Records,
            ClientRunContextScriptsQueued = clientDecompileStats.RunContextClientQueued,
            ClientRunContextScriptsDecompiled = clientDecompileStats.RunContextClientSucceeded,
            LocalScriptsQueuedForDecompile = clientDecompileStats.Queued - clientDecompileStats.RunContextClientQueued,
            LocalScriptsDecompiled = clientDecompileStats.Succeeded - clientDecompileStats.RunContextClientSucceeded,
            LocalScriptsDecompileFailed = clientDecompileStats.Failed - clientDecompileStats.RunContextClientFailed,
            LocalScriptsDecompileSkipped = clientDecompileStats.Skipped - clientDecompileStats.RunContextClientSkipped,
            ModuleScriptsQueuedForDecompile = moduleDecompileStats.Queued,
            ModuleScriptsDecompiled = moduleDecompileStats.Succeeded,
            ModuleScriptsDecompileFailed = moduleDecompileStats.Failed,
            ModuleScriptsDecompileSkipped = moduleDecompileStats.Skipped,
            Errors = #errors,
            Warnings = #warnings
        },
        RuntimeTrace = {
            Enabled = SELECTION.Runtime,
            InteractionObserversEnabled = CONFIG.RuntimeTrace and SELECTION.InteractionResearch,
            FilesAreAuxiliary = true,
            RollingWindow = true,
            WindowSeconds = CONFIG.RuntimeRingWindowSeconds,
            Frozen = runtimeHookState.Frozen,
            FreezeInfo = runtimeHookState.FreezeInfo,
            Events = #runtimeEventRecords,
            RemoteEventEvents = #runtimeEventCategoryRecords.RemoteEvent,
            UnreliableRemoteEventEvents = #runtimeEventCategoryRecords.UnreliableRemoteEvent,
            RemoteFunctionEvents = #runtimeEventCategoryRecords.RemoteFunction,
            OtherEvents = #runtimeEventCategoryRecords.Other,
            ValueChanges = #runtimeValueRecords,
            AttributeChanges = #runtimeAttributeRecords,
            CharacterRecords = #runtimeCharacterRecords,
            GuiChanges = #guiCapture.Records,
            LogRecords = #runtimeLogRecords,
            TimelineRecords = #runtimeTimelineRecords,
            ErrorMessages = #runtimeErrorRecords,
            HookObservations = #runtimeHookState.HookRecords,
            HookIntegrityRecords = #runtimeHookState.HookIntegrityRecords,
            CategoryDroppedDueToCap = runtimeEventCategoryDropped
        }
    }

    local manifestEncoded, manifestEncodeOk = F.encodeJSON(manifest, "manifest.json")
    local manifestWriteOk = F.writeSafe(MANIFEST_FILE, manifestEncoded)
    if not manifestEncodeOk or not manifestWriteOk then
        warn("GameStructureDump: manifest.json could not be completed.")
    end

    currentStage = "complete"
    if flushRecovery then flushRecovery(true) end
    if recoveryState.Folder then
        F.writeSafe(recoveryState.Folder .. "/status.json", F.encodeJSON({
            DumpId = currentDumpId, Status = "Complete", Stage = currentStage,
            Saved = recoveryState.Saved
        }, "recovery_status.json"))
    end
    if complete and manifestEncodeOk and manifestWriteOk then F.cleanupCompletedRecovery(writtenFiles, true) end
    if writeDiagnostics then writeDiagnostics(complete and "Complete" or "Incomplete") end
    F.log("All exports finished, finalizing statistics")
    print("dump finished")
    print("DumpId:", currentDumpId)
    print("Serialized instance records:", instanceCount)
    print("Traversed descendants:", nodeCount)
    print("Registered IDs:", nextInstanceId)
    print("Remotes / Bindables:", F.totalRemoteCount())
    print("Scripts:", F.totalScriptCount())
    print("RunContext Client Scripts queued:", clientDecompileStats.RunContextClientQueued)
    print("RunContext Client Scripts decompiled:", clientDecompileStats.RunContextClientSucceeded)
    print("All client-executable scripts queued:", clientDecompileStats.Queued)
    print("LocalScripts queued:", clientDecompileStats.Queued - clientDecompileStats.RunContextClientQueued)
    print("LocalScripts decompiled:", clientDecompileStats.Succeeded - clientDecompileStats.RunContextClientSucceeded)
    print("LocalScripts decompile failed:", clientDecompileStats.Failed - clientDecompileStats.RunContextClientFailed)
    print("ModuleScripts queued for decompile:", moduleDecompileStats.Queued)
    print("ModuleScripts decompiled:", moduleDecompileStats.Succeeded)
    print("ModuleScripts decompile failed:", moduleDecompileStats.Failed)
    print("ModuleScripts decompile skipped:", moduleDecompileStats.Skipped)
    print("Module decompile time:", string.format("%.2fs", moduleDecompileStats.ElapsedSeconds))
    print("Attributes:", #attributeIndex)
    print("Values:", #valueRecords)
    print("GUI elements captured:", guiCapture.SnapshotSaved)
    print("GUI entries omitted by snapshot cap:", guiCapture.SnapshotOmitted)
    print("GUI dynamic changes:", #guiCapture.Records)
    print("Player references:", #playerReferences)
    print("Visual assets in snapshot:", visualSnapshotSaved)
    print("Visual assets seen during runtime:", #visualDynamicRecords)
    print("Visual assets omitted by cap:", visualSnapshotOmitted + visualDynamicOmitted)
    print("Tools:", #toolRecords)
    print("Duplicate path groups:", pathStats.DuplicatePathGroups)
    print("Errors:", #errors)
    print("Warnings:", #warnings)
    print("Hook observations:", #runtimeHookState.HookRecords)
    print("Hook integrity records:", #runtimeHookState.HookIntegrityRecords)
    print("Sanitized invalid UTF-8 unique strings:", invalidUtf8StringCount)
    print("Time:", string.format("%.2fs", totalElapsed))
    print("Folder:", OUTPUT_FOLDER)

end

function F.formatFatalError(err)
    local message = F.sanitizeString(err)
    if debug and type(debug.traceback) == "function" then
        local ok, trace = pcall(debug.traceback, message, 2)
        if ok and type(trace) == "string" then
            return F.sanitizeString(trace)
        end
    end
    return message
end

function F.executeDump()
    local runOk, runError = xpcall(F.run, F.formatFatalError)
if activeRegistry and activeRegistryToken
    and activeRegistry.__AverynDumperActive == activeRegistryToken
then
    activeRegistry.__AverynDumperActive = nil
end
if not runOk then
    snapshotBusy = false
    F.recordError("FatalRun", nil, runError, currentStage)
    pcall(function()
        if flushRecovery then flushRecovery(true) end
        if writeDiagnostics then writeDiagnostics("Crashed", { StackTrace = runError }) end
        if recoveryState.Folder then
            F.writeSafe(recoveryState.Folder .. "/status.json", F.encodeJSON({
                DumpId = currentDumpId, Status = "LuaException", Stage = currentStage,
                LastObjectPath = recoveryLastPath, Error = F.sanitizeString(runError)
            }, "recovery_status.json"))
        end
        F.writeSafe(CRASH_FILE, F.encodeJSON({
            DumpId = currentDumpId, Status = "LuaException", Stage = currentStage,
            LastObjectPath = recoveryLastPath, LastObjectClass = recoveryLastClass,
            StackTrace = F.sanitizeString(runError),
            NodeCount = nodeCount, Memory = collectgarbage("count"),
            GeneratedAtUnix = os.time(), RecoveryFolder = recoveryState.Folder
        }, "crash_report.json"))
    end)

    pcall(function()
        if runtimeTraceActive or runtimeHookState.Active then F.stopRuntimeTrace() end
        F.Capture39.stop()
    end)
    pcall(function()
        F.scriptDiscovery.Active = false
        F.disconnectConnections(F.scriptDiscovery.Connections)
    end)

    pcall(function()
        F.writeSafe(ERRORS_FILE, F.encodeJSON(errors, "errors.json"))
        F.writeSafe(WARNINGS_FILE, F.encodeJSON(warnings, "warnings.json"))

        local crashManifest = {
            Schema = SCHEMA_NAME,
            SchemaVersion = SCHEMA_VERSION,
            DumpId = currentDumpId,
            Complete = false,
            Status = "Crashed",
            Stage = currentStage,
            GeneratedAtUnix = os.time(),
            Stats = {
                TraversedDescendants = nodeCount,
                RegisteredIds = nextInstanceId,
                Errors = #errors,
                Warnings = #warnings
            },
            FatalError = F.sanitizeString(runError)
        }

        F.writeSafe(MANIFEST_FILE, F.encodeJSON(crashManifest, "manifest.json"))
    end)

    F.log("Crash report saved, last object:", recoveryLastPath)
    warn("GameStructureDump crashed during stage:", currentStage)
    warn(runError)
end


    F.log("Dump finished with status:", runOk and currentStage == "complete" and "COMPLETE" or "FAILED",
        "elapsed:", string.format("%.2fs", os.clock() - started), "folder:", OUTPUT_FOLDER)
    dumpRunning = false
    if selectionStartButton and selectionStartButton.Parent then
        selectionStartButton.Text = runOk and currentStage == "complete" and "CAPTURE COMPLETE" or "CAPTURE FAILED"
    end
    if selectionStatus and selectionStatus.Parent then
        selectionStatus.Text = runOk and currentStage == "complete"
            and ("Saved to " .. OUTPUT_FOLDER)
            or ("Failed: " .. tostring(runError or currentStage))
        selectionStatus.TextColor3 = runOk and currentStage == "complete"
            and Color3.fromRGB(215, 215, 215) or Color3.fromRGB(226, 160, 160)
    end
    if selectionCaptureFinished then
        selectionCaptureFinished(runOk and currentStage == "complete")
    end
end

function F.showSelectionWindow()
    local UserInputService = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")
    local accent = Color3.fromRGB(226, 228, 234)
    local mainColor = Color3.fromRGB(14, 15, 18)
    local surfaceColor = Color3.fromRGB(26, 27, 31)
    local selectedSurfaceColor = Color3.fromRGB(40, 42, 47)
    local surfaceHover = Color3.fromRGB(34, 36, 41)
    local lightText = Color3.fromRGB(246, 246, 248)
    local subtleColor = Color3.fromRGB(150, 153, 162)
    local darkBorder = Color3.fromRGB(64, 66, 73)
    local iconIds = {
        ["activity"] = "rbxassetid://94212016861936",
        ["check"] = "rbxassetid://93898873302694",
        ["chevron-down"] = "rbxassetid://134243273101015",
        ["chevron-up"] = "rbxassetid://122444883127455",
        ["circle-alert"] = "rbxassetid://83898160590116",
        ["circle-check"] = "rbxassetid://85262178816537",
        ["clock-3"] = "rbxassetid://136385631189327",
        ["code-xml"] = "rbxassetid://130150477351734",
        ["database"] = "rbxassetid://126791525623846",
        ["file-code"] = "rbxassetid://130978036895504",
        ["folder-tree"] = "rbxassetid://85577554337861",
        ["folder-open"] = "rbxassetid://76018996254888",
        ["loader-circle"] = "rbxassetid://116535712789945",
        ["monitor"] = "rbxassetid://72664649203050",
        ["mouse-pointer-click"] = "rbxassetid://107150227368485",
        ["palette"] = "rbxassetid://86350350950064",
        ["play"] = "rbxassetid://135609604299893",
        ["radio-tower"] = "rbxassetid://93958663130054",
        ["scan-search"] = "rbxassetid://80009010551347",
        ["settings-2"] = "rbxassetid://135684703553372",
        ["shield-check"] = "rbxassetid://87354736164608",
        ["terminal"] = "rbxassetid://106783148545356",
        ["users"] = "rbxassetid://115398113982385",
        ["x"] = "rbxassetid://110786993356448"
    }
    local quick = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local smooth = TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local function tween(object, properties, info)
        if object and object.Parent then
            local animation = TweenService:Create(object, info or quick, properties)
            animation:Play()
            return animation
        end
    end
    local function create(class, props, parent)
        local object = Instance.new(class)
        for property, value in pairs(props or {}) do object[property] = value end
        if parent then object.Parent = parent end
        return object
    end
    local function round(object, radius)
        create("UICorner", { CornerRadius = UDim.new(0, radius) }, object)
        return object
    end
    local function stroke(object, color, transparency, thickness)
        return create("UIStroke", {
            Color = color or darkBorder, Transparency = transparency or 0.5,
            Thickness = thickness or 1
        }, object)
    end
    local function label(parent, value, size, color, font)
        return create("TextLabel", {
            BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
            Text = value, Font = font or Enum.Font.Gotham,
            TextColor3 = color or lightText, TextSize = size or 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center
        }, parent)
    end
    local function icon(parent, name, size, color)
        return create("ImageLabel", {
            Name = "Icon_" .. name, BackgroundTransparency = 1,
            Size = UDim2.fromOffset(size, size), Image = iconIds[name] or "",
            ImageColor3 = color or lightText, ScaleType = Enum.ScaleType.Fit
        }, parent)
    end

    local root = create("ScreenGui", {
        Name = "AverynDumperPicker", ResetOnSpawn = false,
        IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 2147483000
    })
    local parent
    if type(gethui) == "function" then
        local ok, gui = pcall(gethui)
        if ok and typeof(gui) == "Instance" then parent = gui end
    end
    if not parent then
        local ok, core = pcall(game.GetService, game, "CoreGui")
        if ok then parent = core end
    end
    if not parent and LocalPlayer then
        parent = LocalPlayer:FindFirstChildOfClass("PlayerGui")
            or LocalPlayer:WaitForChild("PlayerGui", 10)
    end
    if not parent then
        warn("GameStructureDump: cannot attach the configuration UI (no GUI parent).")
        root:Destroy()
        return
    end
    local previous = parent:FindFirstChild("AverynDumperPicker")
    if previous then previous:Destroy() end
    root.Parent = parent
    selectionGui = root

    local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(460, 750)
    local mobile = UserInputService.TouchEnabled and (not UserInputService.MouseEnabled or not UserInputService.KeyboardEnabled) or viewport.X < 700
    local width = mobile and math.min(410, math.max(250, math.floor(viewport.X * 0.90)))
        or math.min(458, math.max(260, viewport.X - 22))
    local height = mobile and math.min(640, math.max(350, viewport.Y - 40))
        or math.min(676, math.max(350, viewport.Y - 26))
    local compact = width < 355

    local backdrop = create("Frame", {
        Name = "Backdrop", BackgroundTransparency = 1,
        BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
        Active = false, Interactable = false
    }, root)
    local panel = create("CanvasGroup", {
        Name = "AverynPanel", GroupTransparency = 1,
        BackgroundColor3 = mainColor, BorderSizePixel = 0,
        Size = UDim2.fromOffset(width, height), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 13), Active = true
    }, root)
    round(panel, 17)
    stroke(panel, Color3.fromRGB(84, 87, 94), 0.48)
    local panelScale = create("UIScale", { Scale = 0.95 }, panel)
    local topAccent = create("Frame", {
        Name = "TopEdge", BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(126, 129, 139),
        Position = UDim2.new(0, 19, 0, 0), Size = UDim2.new(1, -38, 0, 2),
        BackgroundTransparency = 0.30
    }, panel)
    create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.48, 0.2),
            NumberSequenceKeypoint.new(1, 1)
        })
    }, topAccent)

    local header = create("Frame", {
        Name = "Header", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(18, 16), Size = UDim2.new(1, -36, 0, 81), Active = true
    }, panel)
    local brand = round(create("Frame", {
        BackgroundColor3 = Color3.fromRGB(43, 45, 51), BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 5), Size = UDim2.fromOffset(46, 46)
    }, header), 12)
    stroke(brand, Color3.fromRGB(101, 103, 114), 0.48)
    local brandIcon = icon(brand, "scan-search", 25, accent)
    brandIcon.Position = UDim2.new(0.5, -12.5, 0.5, -12.5)
    local headerTitle = label(header, "AVERYN", 20, lightText, Enum.Font.GothamBold)
    headerTitle.Position = UDim2.fromOffset(60, 5)
    headerTitle.Size = UDim2.new(1, -107, 0, 27)
    local headerSubtitle = label(header, "D U M P E R   /   " .. string.format("%.1f", SCHEMA_VERSION), 10, subtleColor, Enum.Font.GothamMedium)
    headerSubtitle.Position = UDim2.fromOffset(61, 30)
    headerSubtitle.Size = UDim2.new(1, -110, 0, 20)
    local description = label(header, "Client inspection & runtime research", compact and 10 or 11, subtleColor)
    description.Position = UDim2.fromOffset(1, 60)
    description.Size = UDim2.new(1, -8, 0, 18)

    local closeButton = round(create("TextButton", {
        Name = "Close", Text = "", AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(32, 33, 37), BorderSizePixel = 0,
        Position = UDim2.new(1, -31, 0, 3), Size = UDim2.fromOffset(31, 31)
    }, header), 8)
    local closeIcon = icon(closeButton, "x", 16, subtleColor)
    closeIcon.Position = UDim2.new(0.5, -8, 0.5, -8)
    closeButton.MouseEnter:Connect(function()
        tween(closeButton, { BackgroundColor3 = Color3.fromRGB(65, 48, 51) })
        tween(closeIcon, { ImageColor3 = lightText })
    end)
    closeButton.MouseLeave:Connect(function()
        tween(closeButton, { BackgroundColor3 = Color3.fromRGB(32, 33, 37) })
        tween(closeIcon, { ImageColor3 = subtleColor })
    end)
    local closing = false
    local function closeWindow()
        if closing then return end
        closing = true
        tween(backdrop, { BackgroundTransparency = 1 }, TweenInfo.new(0.2, Enum.EasingStyle.Quad))
        tween(panelScale, { Scale = 0.96 }, TweenInfo.new(0.18, Enum.EasingStyle.Quad))
        local endTween = tween(panel, { GroupTransparency = 1 }, TweenInfo.new(0.2, Enum.EasingStyle.Quad))
        if endTween then
            endTween.Completed:Once(function()
                if root.Parent then root:Destroy() end
            end)
        else
            root:Destroy()
        end
    end
    closeButton.MouseButton1Click:Connect(closeWindow)

    create("Frame", {
        BackgroundColor3 = Color3.fromRGB(58, 60, 67), BackgroundTransparency = 0.45,
        BorderSizePixel = 0, Position = UDim2.fromOffset(18, 104),
        Size = UDim2.new(1, -36, 0, 1)
    }, panel)
    local sectionLabel = label(panel, "CAPTURE MODULES", 10, Color3.fromRGB(181, 183, 191), Enum.Font.GothamBold)
    sectionLabel.Position = UDim2.fromOffset(20, 114)
    sectionLabel.Size = UDim2.new(1, -124, 0, 20)
    local countBadge = round(create("Frame", {
        Name = "SelectedCount", BackgroundColor3 = Color3.fromRGB(40, 42, 47),
        BorderSizePixel = 0, Position = UDim2.new(1, -98, 0, 114),
        Size = UDim2.fromOffset(78, 21)
    }, panel), 7)
    local countLabel = label(countBadge, "0 / 9", 10, lightText, Enum.Font.GothamBold)
    countLabel.TextXAlignment = Enum.TextXAlignment.Center

    local body = create("ScrollingFrame", {
        Name = "Categories", BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromRGB(106, 108, 118),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset(18, 143),
        Size = UDim2.new(1, -36, 1, -288),
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
    }, panel)
    create("UIListLayout", {
        Padding = UDim.new(0, mobile and 10 or 7), SortOrder = Enum.SortOrder.LayoutOrder
    }, body)
    local optionRowHeight = mobile and 112 or (compact and 86 or 77)
    local advancedRowHeight = mobile and 70 or (compact and 65 or 57)
    local categories = {
        { Key = "Structure", Icon = "folder-tree", Title = "World Structure", Description = "Instances, properties, physics, constraints and tags.", Flags = { "Structure" } },
        { Key = "GUI", Icon = "monitor", Title = "Interface Analysis", Description = "ScreenGuis, layouts, controls and UI properties.", Flags = { "GUI" } },
        { Key = "Remotes", Icon = "radio-tower", Title = "Remote Registry", Description = "RemoteEvents, RemoteFunctions and bindable paths.", Flags = { "Remotes" } },
        { Key = "Scripts", Icon = "file-code", Title = "Script Analysis", Description = "Index scripts and optionally recover their source.", Flags = { "Scripts" }, Advanced = {
            { Key = "LocalSources", Icon = "code-xml", Title = "LocalScript recovery", Description = "Save decompiled client LocalScripts as Luau files." },
            { Key = "ModuleSources", Icon = "terminal", Title = "ModuleScript recovery", Description = "Save accessible decompiled ModuleScripts." }
        } },
        { Key = "Values", Icon = "database", Title = "Values & Attributes", Description = "Record ValueBase contents and instance attributes.", Flags = { "Values" } },
        { Key = "Players", Icon = "users", Title = "Players & Characters", Description = "Inventories, accessories, joints, tools and rigs.", Flags = { "PlayersTools", "AvatarInspection" } },
        { Key = "Visuals", Icon = "palette", Title = "Asset Inspection", Description = "Animations, sounds, meshes, particles and effects.", Flags = { "Visuals" } },
        { Key = "Runtime", Icon = "activity", Title = "Runtime Monitoring", Description = "Remote traffic, state changes, UI activity and logs.", Flags = { "Runtime" }, Advanced = {
            { Key = "OutgoingHook", Icon = "radio-tower", Title = "Outgoing remote interception", Description = "Hook FireServer / InvokeServer (opt-in)." },
            { Key = "CallbackTrace", Icon = "code-xml", Title = "Callback monitoring", Description = "Wrap accessible OnInvoke / OnClientInvoke callbacks." }
        } },
        { Key = "InteractionResearch", Icon = "mouse-pointer-click", Title = "Interaction Analysis", Description = "Track tool activity, prompts, clicks and relationships.", Flags = { "InteractionResearch" }, Advanced = {
            { Key = "ClosureResearch", Icon = "scan-search", Title = "Callback & upvalue inspection", Description = "Best-effort inspection of signals and closures." }
        } }
    }
    local categoryActive = {}
    local advancedActive = {}
    local cards = {}
    local categoryCount = 0
    local status
    for _, category in ipairs(categories) do
        categoryActive[category.Key] = false
        for _, detail in ipairs(category.Advanced or {}) do
            advancedActive[detail.Key] = false
        end
    end
    local function syncSelection()
        for key in pairs(SELECTION) do SELECTION[key] = false end
        for _, category in ipairs(categories) do
            if categoryActive[category.Key] then
                for _, flag in ipairs(category.Flags) do SELECTION[flag] = true end
                for _, detail in ipairs(category.Advanced or {}) do
                    SELECTION[detail.Key] = advancedActive[detail.Key] == true
                end
            end
        end
    end
    local function refreshCategory(category)
        local card = cards[category.Key]
        if not card then return end
        local selected = categoryActive[category.Key]
        local hovered = card.Hovered
        tween(card.Row, { BackgroundColor3 = selected and selectedSurfaceColor or (hovered and surfaceHover or surfaceColor) })
        tween(card.IconBackground, { BackgroundColor3 = selected and Color3.fromRGB(73, 76, 85) or Color3.fromRGB(41, 43, 49) })
        tween(card.CategoryIcon, { ImageColor3 = selected and lightText or Color3.fromRGB(183, 185, 194), Rotation = hovered and -5 or 0 })
        tween(card.Check, { BackgroundColor3 = selected and accent or Color3.fromRGB(34, 35, 40) })
        tween(card.RowStroke, { Color = selected and Color3.fromRGB(166, 171, 184) or darkBorder, Transparency = selected and 0.30 or (hovered and 0.30 or 0.67) })
        tween(card.SideAccent, { BackgroundTransparency = selected and 0.03 or 1 })
        card.Tick.Visible = selected
        for _, detail in ipairs(category.Advanced or {}) do
            local option = card.Details[detail.Key]
            if option then
                local active = advancedActive[detail.Key]
                tween(option.Row, { BackgroundColor3 = active and Color3.fromRGB(55, 57, 63) or Color3.fromRGB(32, 34, 39) })
                tween(option.Check, { BackgroundColor3 = active and accent or Color3.fromRGB(29, 30, 34) })
                option.Tick.Visible = active
            end
        end
    end
    local function refreshCount()
        local count = 0
        for _, category in ipairs(categories) do
            if categoryActive[category.Key] then count = count + 1 end
            refreshCategory(category)
        end
        categoryCount = count
        syncSelection()
        countLabel.Text = string.format("%d / %d", count, #categories)
        tween(countBadge, { BackgroundColor3 = count > 0 and Color3.fromRGB(63, 66, 74) or Color3.fromRGB(40, 42, 47) })
        if status and not dumpRunning then
            status.Text = count == 0 and "Select a module to begin" or string.format("%d module%s ready for capture", count, count == 1 and "" or "s")
            status.TextColor3 = subtleColor
        end
    end
    local currentMobileRow
    local currentMobileRowInfo
    for order, category in ipairs(categories) do
        local cardParent = body
        local cardRowInfo
        if mobile then
            if (order - 1) % 2 == 0 then
                currentMobileRow = create("Frame", {
                    Name = "ModuleRow_" .. tostring(math.ceil(order / 2)),
                    BackgroundTransparency = 1, BorderSizePixel = 0,
                    ClipsDescendants = false,
                    Size = UDim2.new(1, -5, 0, optionRowHeight),
                    LayoutOrder = math.ceil(order / 2)
                }, body)
                create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Left,
                    VerticalAlignment = Enum.VerticalAlignment.Top,
                    Padding = UDim.new(0, 10),
                    SortOrder = Enum.SortOrder.LayoutOrder
                }, currentMobileRow)
                currentMobileRowInfo = { Instance = currentMobileRow, Cards = {}, Heights = {} }
            end
            cardParent = currentMobileRow
            cardRowInfo = currentMobileRowInfo
        end
        local card = create("Frame", {
            Name = category.Key, BackgroundTransparency = 1, BorderSizePixel = 0,
            ClipsDescendants = true,
            Size = mobile and UDim2.new(0.5, -5, 0, optionRowHeight) or UDim2.new(1, -5, 0, optionRowHeight),
            LayoutOrder = mobile and ((order - 1) % 2 + 1) or order
        }, cardParent)
        if mobile then
            cardRowInfo.Heights[card] = optionRowHeight
            table.insert(cardRowInfo.Cards, card)
        end
        local main = round(create("TextButton", {
            Name = "Select", Text = "", BackgroundColor3 = surfaceColor,
            AutoButtonColor = false, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, optionRowHeight)
        }, card), 10)
        local mainStroke = stroke(main, darkBorder, 0.67)
        local side = round(create("Frame", {
            BackgroundColor3 = accent, BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = mobile and UDim2.fromOffset(0, 10) or UDim2.fromOffset(0, 14),
            Size = mobile and UDim2.fromOffset(3, optionRowHeight - 20) or UDim2.fromOffset(3, optionRowHeight - 28)
        }, main), 2)
        local iconBackground = round(create("Frame", {
            BackgroundColor3 = Color3.fromRGB(41, 43, 49), BorderSizePixel = 0,
            Position = mobile and UDim2.fromOffset(10, 10) or UDim2.fromOffset(12, 13),
            Size = mobile and UDim2.fromOffset(31, 31) or UDim2.fromOffset(39, 39)
        }, main), 10)
        local categoryIcon = icon(iconBackground, category.Icon, mobile and 17 or 21, Color3.fromRGB(183, 185, 194))
        categoryIcon.Position = UDim2.new(0.5, mobile and -8.5 or -10.5, 0.5, mobile and -8.5 or -10.5)
        local title = label(main, category.Title, mobile and 10 or (compact and 11 or 13), lightText, Enum.Font.GothamBold)
        title.Position = mobile and UDim2.fromOffset(10, 47) or UDim2.fromOffset(62, 11)
        title.Size = mobile and UDim2.new(1, -20, 0, 18) or UDim2.new(1, category.Advanced and -152 or -110, 0, 22)
        title.TextTruncate = Enum.TextTruncate.AtEnd
        local descriptionText = label(main, category.Description, mobile and 9 or (compact and 10 or 11), subtleColor)
        descriptionText.Position = mobile and UDim2.fromOffset(10, 67) or UDim2.fromOffset(62, 34)
        descriptionText.Size = mobile and UDim2.new(1, -20, 0, 38) or UDim2.new(1, -103, 0, compact and 44 or 33)
        descriptionText.TextWrapped = true
        descriptionText.TextYAlignment = Enum.TextYAlignment.Top
        local checkbox = round(create("Frame", {
            Name = "Checkbox", BackgroundColor3 = Color3.fromRGB(34, 35, 40),
            BorderSizePixel = 0,
            Position = mobile and UDim2.new(1, -31, 0, 14) or UDim2.new(1, -37, 0, 16),
            Size = mobile and UDim2.fromOffset(21, 21) or UDim2.fromOffset(23, 23)
        }, main), 7)
        stroke(checkbox, Color3.fromRGB(102, 104, 112), 0.55)
        local tick = icon(checkbox, "check", mobile and 13 or 15, Color3.fromRGB(18, 19, 22))
        tick.Position = UDim2.new(0.5, mobile and -6.5 or -7.5, 0.5, mobile and -6.5 or -7.5)
        tick.Visible = false
        cards[category.Key] = {
            Row = main, RowStroke = mainStroke, SideAccent = side,
            Check = checkbox, Tick = tick, IconBackground = iconBackground,
            CategoryIcon = categoryIcon, Details = {}, Hovered = false
        }
        main.MouseEnter:Connect(function()
            cards[category.Key].Hovered = true
            refreshCategory(category)
        end)
        main.MouseLeave:Connect(function()
            cards[category.Key].Hovered = false
            refreshCategory(category)
        end)
        main.MouseButton1Click:Connect(function()
            if dumpRunning then return end
            categoryActive[category.Key] = not categoryActive[category.Key]
            refreshCount()
        end)

        if category.Advanced then
            local detailHeight = #category.Advanced * advancedRowHeight + 7
            local expanded = false
            local expansionVersion = 0
            local settingsButton = round(create("TextButton", {
                Name = "Configure", Text = "", AutoButtonColor = false,
                BackgroundColor3 = Color3.fromRGB(45, 47, 53), BorderSizePixel = 0,
                Position = mobile and UDim2.new(1, -61, 0, 11) or UDim2.new(1, -72, 0, 13),
                Size = mobile and UDim2.fromOffset(25, 25) or UDim2.fromOffset(28, 28),
                ZIndex = 5
            }, card), 8)
            local settingsIcon = icon(settingsButton, "settings-2", mobile and 15 or 16, Color3.fromRGB(185, 187, 194))
            settingsIcon.Position = UDim2.new(0.5, mobile and -7.5 or -8, 0.5, mobile and -7.5 or -8)
            settingsIcon.ZIndex = 6
            settingsButton.MouseEnter:Connect(function()
                tween(settingsButton, { BackgroundColor3 = Color3.fromRGB(67, 70, 77) })
            end)
            settingsButton.MouseLeave:Connect(function()
                tween(settingsButton, { BackgroundColor3 = expanded and Color3.fromRGB(73, 75, 82) or Color3.fromRGB(45, 47, 53) })
            end)
            local detailsFrame = round(create("Frame", {
                Name = "Advanced", BackgroundColor3 = Color3.fromRGB(22, 23, 27),
                BorderSizePixel = 0, ClipsDescendants = true, Visible = false,
                Position = UDim2.fromOffset(0, optionRowHeight + 5),
                Size = UDim2.new(1, 0, 0, 0)
            }, card), 9)
            for index, detail in ipairs(category.Advanced) do
                local row = round(create("TextButton", {
                    Name = detail.Key, Text = "", BackgroundColor3 = Color3.fromRGB(32, 34, 39),
                    AutoButtonColor = false, BorderSizePixel = 0,
                    Size = UDim2.new(1, -10, 0, advancedRowHeight - 5),
                    Position = UDim2.fromOffset(5, 5 + (index - 1) * advancedRowHeight)
                }, detailsFrame), 7)
                local detailIcon = icon(row, detail.Icon, mobile and 15 or 17, subtleColor)
                detailIcon.Position = mobile and UDim2.fromOffset(8, 10) or UDim2.fromOffset(11, 13)
                local extraTitle = label(row, detail.Title, mobile and 10 or 11, lightText, Enum.Font.GothamMedium)
                extraTitle.Position = mobile and UDim2.fromOffset(29, 6) or UDim2.fromOffset(37, 7)
                extraTitle.Size = mobile and UDim2.new(1, -58, 0, 16) or UDim2.new(1, -70, 0, 16)
                extraTitle.TextTruncate = Enum.TextTruncate.AtEnd
                local extraDescription = label(row, detail.Description, mobile and 9 or 10, subtleColor)
                extraDescription.Position = mobile and UDim2.fromOffset(29, 22) or UDim2.fromOffset(37, 25)
                extraDescription.Size = mobile and UDim2.new(1, -58, 0, advancedRowHeight - 26) or UDim2.new(1, -70, 0, advancedRowHeight - 31)
                extraDescription.TextWrapped = true
                extraDescription.TextYAlignment = Enum.TextYAlignment.Top
                local extraCheck = round(create("Frame", {
                    BackgroundColor3 = Color3.fromRGB(29, 30, 34), BorderSizePixel = 0,
                    Position = mobile and UDim2.new(1, -25, 0, 9) or UDim2.new(1, -29, 0, 13),
                    Size = mobile and UDim2.fromOffset(16, 16) or UDim2.fromOffset(18, 18)
                }, row), 5)
                stroke(extraCheck, Color3.fromRGB(99, 100, 109), 0.5)
                local extraTick = icon(extraCheck, "check", mobile and 10 or 12, Color3.fromRGB(18, 19, 22))
                extraTick.Position = UDim2.new(0.5, mobile and -5 or -6, 0.5, mobile and -5 or -6)
                extraTick.Visible = false
                cards[category.Key].Details[detail.Key] = { Row = row, Check = extraCheck, Tick = extraTick }
                row.MouseButton1Click:Connect(function()
                    if dumpRunning then return end
                    advancedActive[detail.Key] = not advancedActive[detail.Key]
                    if advancedActive[detail.Key] then categoryActive[category.Key] = true end
                    refreshCount()
                end)
            end
            settingsButton.MouseButton1Click:Connect(function()
                if dumpRunning then return end
                expanded = not expanded
                expansionVersion = expansionVersion + 1
                local version = expansionVersion
                if expanded then detailsFrame.Visible = true end
                tween(settingsButton, { BackgroundColor3 = expanded and Color3.fromRGB(73, 75, 82) or Color3.fromRGB(45, 47, 53) })
                tween(settingsIcon, { Rotation = expanded and 90 or 0, ImageColor3 = expanded and accent or subtleColor }, smooth)
                local targetHeight = optionRowHeight + (expanded and detailHeight + 5 or 0)
                if mobile then
                    cardRowInfo.Heights[card] = targetHeight
                    tween(card, { Size = UDim2.new(0.5, -5, 0, targetHeight) }, smooth)
                    local rowHeight = optionRowHeight
                    for _, sibling in ipairs(cardRowInfo.Cards) do
                        rowHeight = math.max(rowHeight, cardRowInfo.Heights[sibling] or optionRowHeight)
                    end
                    tween(cardRowInfo.Instance, { Size = UDim2.new(1, -5, 0, rowHeight) }, smooth)
                else
                    tween(card, { Size = UDim2.new(1, -5, 0, targetHeight) }, smooth)
                end
                local animation = tween(detailsFrame, { Size = UDim2.new(1, 0, 0, expanded and detailHeight or 0) }, smooth)
                if animation and not expanded then
                    animation.Completed:Once(function()
                        if expansionVersion == version and not expanded and detailsFrame.Parent then
                            detailsFrame.Visible = false
                        end
                    end)
                end
            end)
        end
    end

    local footer = create("Frame", {
        Name = "Footer", BackgroundTransparency = 1,
        Position = UDim2.new(0, 18, 1, -136),
        Size = UDim2.new(1, -36, 0, 126)
    }, panel)
    create("Frame", {
        BackgroundColor3 = Color3.fromRGB(58, 60, 67), BackgroundTransparency = 0.5,
        BorderSizePixel = 0, Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 1)
    }, footer)
    local timerIcon = icon(footer, "clock-3", 15, subtleColor)
    timerIcon.Position = UDim2.fromOffset(1, 12)
    local runtimeTitle = label(footer, "Observation window", 11, subtleColor, Enum.Font.GothamMedium)
    runtimeTitle.Position = UDim2.fromOffset(24, 7)
    runtimeTitle.Size = UDim2.new(1, -117, 0, 27)
    local runtimeBox = round(create("TextBox", {
        Name = "RuntimeSeconds", Text = tostring(CONFIG.RuntimeTracePostSeconds),
        PlaceholderText = "90", Font = Enum.Font.GothamMedium,
        TextSize = 12, TextColor3 = lightText, PlaceholderColor3 = subtleColor,
        BackgroundColor3 = surfaceColor, BorderSizePixel = 0,
        ClearTextOnFocus = false, Size = UDim2.fromOffset(67, 28),
        Position = UDim2.new(1, -67, 0, 6),
        TextXAlignment = Enum.TextXAlignment.Center
    }, footer), 7)
    stroke(runtimeBox, darkBorder, 0.57)
    local start = round(create("TextButton", {
        Name = "StartCapture", Text = "BEGIN CAPTURE", Font = Enum.Font.GothamBold,
        TextSize = 13, TextColor3 = Color3.fromRGB(21, 22, 26),
        BackgroundColor3 = accent, BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 43), Size = UDim2.new(1, 0, 0, 43),
        AutoButtonColor = false
    }, footer), 10)
    selectionStartButton = start
    local startIcon = icon(start, "play", 16, Color3.fromRGB(21, 22, 26))
    startIcon.Position = UDim2.new(0.5, -89, 0.5, -8)
    start.MouseEnter:Connect(function()
        if not dumpRunning then tween(start, { BackgroundColor3 = Color3.fromRGB(245, 246, 249) }) end
    end)
    start.MouseLeave:Connect(function()
        if not dumpRunning then tween(start, { BackgroundColor3 = accent }) end
    end)
    local statusIcon = icon(footer, "shield-check", 14, subtleColor)
    statusIcon.Position = UDim2.fromOffset(1, 95)
    status = label(footer, "Select a module to begin", 10, subtleColor)
    status.Position = UDim2.fromOffset(21, 91)
    status.Size = UDim2.new(1, -24, 0, 23)
    status.TextTruncate = Enum.TextTruncate.AtEnd
    selectionStatus = status
    local progressTrack = round(create("Frame", {
        Name = "ActivityTrack", BackgroundColor3 = Color3.fromRGB(45, 47, 52),
        BorderSizePixel = 0, Position = UDim2.fromOffset(0, 122),
        Size = UDim2.new(1, 0, 0, 3), ClipsDescendants = true,
        Visible = false
    }, footer), 2)
    local progressStrip = round(create("Frame", {
        Name = "ActivityIndicator", BackgroundColor3 = accent, BorderSizePixel = 0,
        Position = UDim2.fromScale(-0.33, 0), Size = UDim2.fromScale(0.33, 1)
    }, progressTrack), 2)
    local spinnerTween
    local progressTween
    local function stopActivity()
        if spinnerTween then spinnerTween:Cancel() spinnerTween = nil end
        if progressTween then progressTween:Cancel() progressTween = nil end
        startIcon.Rotation = 0
        progressTrack.Visible = false
    end
    local captureHud
    local captureHudTitle
    local captureHudStatus
    local function enterGameplayCaptureMode()
        local focused = UserInputService:GetFocusedTextBox()
        if focused and focused:IsDescendantOf(root) then
            focused:ReleaseFocus()
        end

        backdrop.Visible = false
        panel.Visible = false
        panel.Active = false
        stopActivity()

        captureHud = round(create("Frame", {
            Name = "CaptureStatus", BackgroundColor3 = mainColor,
            BackgroundTransparency = 0.22, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -12, 0, 12),
            Size = UDim2.fromOffset(238, 54),
            Active = false, Interactable = false
        }, root), 10)
        stroke(captureHud, darkBorder, 0.55)

        captureHudTitle = label(captureHud, "AVERYN  /  LIVE CAPTURE", 10, lightText, Enum.Font.GothamBold)
        captureHudTitle.Position = UDim2.fromOffset(12, 7)
        captureHudTitle.Size = UDim2.new(1, -24, 0, 18)
        captureHudTitle.Active = false
        captureHudTitle.Interactable = false

        captureHudStatus = label(captureHud, "Play, move and use tools normally", 10, subtleColor)
        captureHudStatus.Position = UDim2.fromOffset(12, 27)
        captureHudStatus.Size = UDim2.new(1, -24, 0, 18)
        captureHudStatus.TextTruncate = Enum.TextTruncate.AtEnd
        captureHudStatus.Active = false
        captureHudStatus.Interactable = false

        selectionStatus = captureHudStatus
        selectionStartButton = nil
    end

    selectionCaptureFinished = function(success)
        if not root.Parent then return end
        stopActivity()
        if captureHud and captureHud.Parent then
            captureHudTitle.Text = success and "AVERYN  /  CAPTURE COMPLETE" or "AVERYN  /  CAPTURE FAILED"
            captureHudTitle.TextColor3 = success and Color3.fromRGB(180, 221, 189) or Color3.fromRGB(230, 162, 162)
            captureHudStatus.Text = success and ("Saved to " .. OUTPUT_FOLDER) or "See console for details"
            captureHudStatus.TextColor3 = subtleColor
            task.delay(15, function()
                if root.Parent and not dumpRunning then
                    root:Destroy()
                end
            end)
            return
        end
        startIcon.Image = success and iconIds["circle-check"] or iconIds["circle-alert"]
        startIcon.ImageColor3 = Color3.fromRGB(21, 22, 26)
        tween(start, { BackgroundColor3 = success and Color3.fromRGB(223, 229, 224) or Color3.fromRGB(230, 207, 207) })
        statusIcon.Image = success and iconIds["circle-check"] or iconIds["circle-alert"]
        statusIcon.ImageColor3 = success and Color3.fromRGB(160, 199, 171) or Color3.fromRGB(221, 160, 160)
    end
    refreshCount()

    start.MouseButton1Click:Connect(function()
        if dumpRunning then return end
        if categoryCount == 0 then
            status.Text = "Select at least one capture module."
            status.TextColor3 = Color3.fromRGB(230, 172, 172)
            statusIcon.Image = iconIds["circle-alert"]
            statusIcon.ImageColor3 = status.TextColor3
            return
        end
        if SELECTION.Runtime or SELECTION.AvatarInspection or SELECTION.InteractionResearch then
            local seconds = tonumber(runtimeBox.Text)
            if not seconds or seconds < 0 or seconds > 600 then
                status.Text = "Enter an observation time from 0 to 600 seconds."
                status.TextColor3 = Color3.fromRGB(230, 172, 172)
                statusIcon.Image = iconIds["circle-alert"]
                statusIcon.ImageColor3 = status.TextColor3
                return
            end
            CONFIG.RuntimeTracePostSeconds = seconds
        end
        dumpRunning = true
        started = os.clock()
        start.Text = "CAPTURING..."
        start.AutoButtonColor = false
        startIcon.Image = iconIds["loader-circle"]
        startIcon.Rotation = 0
        spinnerTween = TweenService:Create(startIcon, TweenInfo.new(1.0, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 })
        spinnerTween:Play()
        statusIcon.Image = iconIds["activity"]
        statusIcon.ImageColor3 = subtleColor
        status.TextColor3 = subtleColor
        status.Text = "Preparing output folder..."
        progressTrack.Visible = true
        progressStrip.Position = UDim2.fromScale(-0.33, 0)
        progressTween = TweenService:Create(progressStrip, TweenInfo.new(1.18, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1), { Position = UDim2.fromScale(1.04, 0) })
        progressTween:Play()
        tween(start, { BackgroundColor3 = Color3.fromRGB(202, 205, 212) })
        progressLastLoggedAt = os.clock()
        progressLastCount = 0
        progressLastStage = nil
        lastTraversalYield = os.clock()
        lastSelectionYield = os.clock()
        F.log("Capture started. Check the console for progress.")
        enterGameplayCaptureMode()
        task.spawn(F.executeDump)
    end)

    local dragging, dragOrigin, startPosition
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = input
            dragOrigin = input.Position
            startPosition = panel.Position
        end
    end)
    local moveConnection = UserInputService.InputChanged:Connect(function(input)
        if dragging and (input == dragging
            or (dragging.UserInputType == Enum.UserInputType.MouseButton1
                and input.UserInputType == Enum.UserInputType.MouseMovement)) then
            local delta = input.Position - dragOrigin
            panel.Position = UDim2.new(startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end)
    local endedConnection = UserInputService.InputEnded:Connect(function(input)
        if input == dragging then dragging = nil end
    end)
    root.Destroying:Connect(function()
        dragging = nil
        moveConnection:Disconnect()
        endedConnection:Disconnect()
        stopActivity()
        selectionCaptureFinished = nil
        if selectionGui == root then
            selectionGui = nil
            selectionStatus = nil
            selectionStartButton = nil
        end
    end)
    tween(panelScale, { Scale = 1 }, TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
    tween(panel, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) }, TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
end

F.showSelectionWindow()
