-- Daily Challenge: today's game (its first tiles and the sequence of new
-- tiles) is the same for everyone (DailySeed), a different one tomorrow,
-- Undo cannot fish for another tile, a game started today comes back as it
-- was left, and reaching 2048 is reported to the Dashboard as the Daily
-- Challenge solved.
local DIR = debug.getinfo(1, "S").source:sub(2):match("(.*[/\\])") or "./"
local H = dofile(DIR .. "test_screen_harness.lua")

describe("2048 Daily Challenge", function()
    local Board

    setup(function()
        H.setup(DIR)
        Board = require("board")
    end)
    teardown(function() H.teardown() end)
    before_each(function() H.stats_rows = {} end)

    local DAY = 2026343
    local MOVES = { "left", "up", "right", "down", "left", "left", "up", "down",
                    "right", "up", "left", "down", "up", "right", "left", "down" }

    local function gridOf(b)
        local t = {}
        for r = 1, b.n do for c = 1, b.n do t[#t + 1] = b.grid[r][c] end end
        return table.concat(t, ",")
    end

    -- The grids seen along MOVES (moves that do not move are skipped, as on
    -- screen).
    local function playOut(s)
        local seen = { gridOf(s.board) }
        for _round = 1, 4 do
            for _, m in ipairs(MOVES) do
                s:onSlide(m)
                seen[#seen + 1] = gridOf(s.board)
            end
        end
        return table.concat(seen, "|")
    end

    it("deals the same game all day, a different one the next day", function()
        local a, b, c
        H.onDay(DAY, function() a = H.screen("2048"); a:onDailyGame() end)
        H.onDay(DAY, function() b = H.screen("2048"); b:onDailyGame() end)
        H.onDay(DAY + 1, function() c = H.screen("2048"); c:onDailyGame() end)
        assert.are.equal(DAY, a.board.daily)
        assert.are.equal(4, a.board.n)
        local pa, pb, pc
        H.onDay(DAY, function() pa = playOut(a); pb = playOut(b) end)
        H.onDay(DAY + 1, function() pc = playOut(c) end)
        assert.are.equal(pa, pb)
        assert.are_not.equal(pa, pc)
    end)

    it("does not depend on math.random once dealt", function()
        local a, b
        H.onDay(DAY, function() a = H.screen("2048"); a:onDailyGame() end)
        H.onDay(DAY, function() b = H.screen("2048"); b:onDailyGame() end)
        math.randomseed(1); local pa = playOut(a)
        math.randomseed(2); local pb = playOut(b)
        assert.are.equal(pa, pb)
    end)

    it("is 4×4 whatever the player's size, which it keeps", function()
        H.onDay(DAY, function()
            local s, _, store = H.screen("2048")
            store.grid_n = 6
            s:onDailyGame()
            assert.are.equal(4, s.board.n)
            s:onNewGame()
            assert.are.equal(6, s.board.n)
            assert.is_nil(s.board.daily)
        end)
    end)

    it("Undo then the same move brings the same tile", function()
        H.onDay(DAY, function()
            local s = H.screen("2048")
            s:onDailyGame()
            s:onSlide("left"); s:onSlide("up")
            local after = gridOf(s.board)
            s:onUndo()
            s:onSlide("up")
            assert.are.equal(after, gridOf(s.board))
        end)
    end)

    it("survives a save and reload (the generator is in the save)", function()
        H.onDay(DAY, function()
            local s, p, store = H.screen("2048")
            s:onDailyGame()
            s:onSlide("left"); s:onSlide("up")
            local s2 = H.screen("2048", p, store)
            assert.are.equal(DAY, s2.board.daily)
            s:onSlide("right"); s2:onSlide("right")
            assert.are.equal(gridOf(s.board), gridOf(s2.board))
        end)
    end)

    it("comes back as it was left after another game, and is not dealt again", function()
        H.onDay(DAY, function()
            local s = H.screen("2048")
            s:onDailyGame()
            s:onSlide("left"); s:onSlide("down")
            local before = gridOf(s.board)
            s:onNewGame()
            assert.is_nil(s.board.daily)
            s:onDailyGame()
            assert.are.equal(before, gridOf(s.board))
            local same = s.board
            s:onDailyGame()
            assert.are.equal(same, s.board)
        end)
    end)

    it("reports reaching 2048 in today's game as the Daily Challenge solved, once", function()
        H.onDay(DAY, function()
            local s, _, store = H.screen("2048")
            s:onDailyGame()
            local b = s.board
            for r = 1, 4 do for c = 1, 4 do b.grid[r][c] = 0 end end
            b.grid[1][1], b.grid[1][2] = 1024, 1024
            s:onSlide("left")
            assert.is_true(b.win)
            local PuzzleStats = require("puzzle_stats")
            assert.are.equal(1, store.puzzle_records.daily)
            assert.are.equal(PuzzleStats.dayOfSeed(DAY), H.stats_rows["2048"].daily_day)
            assert.is_truthy(s:solveRecord().daily)
            s:onSlide("right")
            s:onNewGame()
            s:onDailyGame()
            s:onSlide("left")
            assert.are.equal(1, store.puzzle_records.solved)
        end)
    end)

    it("an ordinary game reaching 2048 counts, but not as a daily", function()
        local s, _, store = H.screen("2048")
        s:onNewGame()
        local b = s.board
        for r = 1, 4 do for c = 1, 4 do b.grid[r][c] = 0 end end
        b.grid[2][1], b.grid[2][2] = 1024, 1024
        s:onSlide("left")
        assert.are.equal(1, store.puzzle_records.solved)
        assert.is_nil(store.puzzle_records.daily)
        assert.is_false(s:solveRecord().daily)
        assert.is_nil(H.stats_rows["2048"])
    end)

    it("an ordinary game still draws from math.random", function()
        math.randomseed(5)
        local a = Board:new{ n = 4 }
        math.randomseed(5)
        local b = Board:new{ n = 4 }
        assert.is_nil(a.rng)
        assert.are.equal(gridOf(a), gridOf(b))
    end)
end)
