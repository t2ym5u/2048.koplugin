-- test_screen_harness.lua -- loads this plugin's screen.lua outside KOReader
-- for the specs (not a spec itself, never shipped: test_* files are left out
-- of the zips).
--
-- Every KOReader module the screen pulls in is a permissive stub; the
-- game-common modules (screen_base, puzzle_stats, daily_seed, timer...) are
-- the real ones, from common/. A screen is built without its layout
-- (buildLayout does nothing) and its board widget only counts refreshes, so
-- a spec drives the screen's own methods: onNewGame, onDailyGame, moves,
-- onHint, and reads what the records stored.
--
--   local H = dofile(DIR .. "test_screen_harness.lua")
--   H.setup(DIR)            -- in setup()
--   H.teardown()            -- in teardown()
--   local s, p, store = H.screen()          -- a fresh screen and plugin
--   H.stats_rows             -- game_stats.lua rows written (Daily Challenge)

local H = {}

local saved

local function stub()
    return setmetatable({}, {
        __index = function(t, k) local s = stub(); rawset(t, k, s); return s end,
        __call  = function(_, a, b) if b ~= nil then return b end return a end,
    })
end

local function stubSearcher(name)
    return function() return stub() end, name
end

local function class(base)
    base = base or {}
    base.__index = base
    function base:extend(t) t = t or {}; t.__index = t; return setmetatable(t, self) end
    function base:new(o)
        o = setmetatable(o or {}, self)
        if o.init then o:init() end
        return o
    end
    return base
end

function H.setup(dir)
    saved = { path = package.path, loaded = {} }
    package.path = dir .. "?.lua;" .. dir .. "common/?.lua;" .. package.path
    for k, v in pairs(package.loaded) do saved.loaded[k] = v end
    for _, m in ipairs({ "screen_base", "puzzle_stats", "daily_seed", "timer", "hint",
                         "menu_helper", "grid_utils", "grid_topology" }) do
        package.loaded[m] = nil
    end
    package.loaded["device"] = {
        screen  = {
            getWidth  = function() return 758 end,
            getHeight = function() return 1024 end,
            scaleBySize = function(_, v) return v end,
        },
        hasKeys = function() return false end,
    }
    package.loaded["ui/widget/container/inputcontainer"] = class()
    package.loaded["ui/widget/container/widgetcontainer"] = class()
    package.loaded["ui/widget/widget"] = class()
    package.loaded["ui/uimanager"] = setmetatable({}, { __index = function() return function() end end })
    package.loaded["i18n"] = setmetatable({ lang = function() return "en" end, extend = function() end },
        { __call = function(_, s) return s end })
    package.loaded["gettext"] = package.loaded["i18n"]
    package.loaded["ffi/util"] = { template = function(s, ...)
        local args = { ... }
        return (tostring(s):gsub("%%(%d)", function(i) return tostring(args[tonumber(i)]) end))
    end }
    H.stats_rows = {}
    package.loaded["stats_exporter"] = {
        get = function(_, id) return H.stats_rows[id] end,
        record = function(_, id, data)
            local row = H.stats_rows[id] or {}
            for k, v in pairs(data) do row[k] = v end
            H.stats_rows[id] = row
        end,
    }
    local searchers = package.searchers or package.loaders
    searchers[#searchers + 1] = stubSearcher
    H.Screen = assert(loadfile(dir .. "screen.lua"))()
end

function H.teardown()
    local searchers = package.searchers or package.loaders
    for i = #searchers, 1, -1 do
        if searchers[i] == stubSearcher then table.remove(searchers, i) end
    end
    for k in pairs(package.loaded) do
        if saved.loaded[k] == nil then package.loaded[k] = nil end
    end
    for k, v in pairs(saved.loaded) do package.loaded[k] = v end
    package.path = saved.path
end

-- A plugin whose settings live in `store`.
function H.plugin(id)
    local store = {}
    local p = {
        name        = id,
        launch_mode = "solo",
        menu_text   = id,
        getPluginId = function() return id end,
        getSetting  = function(_, k, default)
            local v = store[k]
            if v == nil then return default end
            return v
        end,
        saveSetting = function(_, k, v) store[k] = v end,
        loadState   = function(_, k) return store[k or "state"] end,
        saveState   = function(_, data, k) store[k or "state"] = data end,
        ensureSettings = function() end,
        _requestFlush  = function() end,
    }
    p.settings = {
        readSetting = function(_, k) return store[k] end,
        saveSetting = function(_, k, v) store[k] = v end,
        delSetting  = function(_, k) store[k] = nil end,
    }
    return p, store
end

-- A screen of this plugin, through its own init (layout left out).
function H.screen(id, p, store)
    if not p then p, store = H.plugin(id or "game") end
    local s = setmetatable({ plugin = p }, { __index = H.Screen })
    s.buildLayout = function(self) self:updateStatus() end
    s.board_widget = { refresh = function() end }
    H.Screen.init(s)
    return s, p, store
end

-- Runs fn with DailySeed.today() returning `day` (a DailySeed day number,
-- year * 1000 + day of the year).
function H.onDay(day, fn)
    local DailySeed = require("daily_seed")
    local today = DailySeed.today
    DailySeed.today = function() return day end
    local ok, err = pcall(fn)
    DailySeed.today = today
    if not ok then error(err, 0) end
end

return H
