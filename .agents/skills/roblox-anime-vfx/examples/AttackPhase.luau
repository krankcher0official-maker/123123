--!strict
-- Pure timing helper. Server supplies elapsed time; never trust remote values.
local M = {}
export type Timing = {activeStart: number, activeEnd: number, finish: number, cancelStart: number, cancelEnd: number}
export type Phase = "Anticipation" | "Active" | "Recovery" | "Finished" | "Invalid"
local function finite(n: number): boolean
    return n == n and math.abs(n) < math.huge
end
function M.Valid(t: Timing): boolean
    return finite(t.activeStart) and finite(t.activeEnd) and finite(t.finish)
        and finite(t.cancelStart) and finite(t.cancelEnd)
        and 0 <= t.activeStart and t.activeStart < t.activeEnd
        and t.activeEnd <= t.finish and t.activeEnd <= t.cancelStart
        and t.cancelStart <= t.cancelEnd and t.cancelEnd <= t.finish
end
function M.Phase(t: Timing, elapsed: number): Phase
    if not M.Valid(t) or not finite(elapsed) or elapsed < 0 then return "Invalid" end
    if elapsed < t.activeStart then return "Anticipation" end
    if elapsed < t.activeEnd then return "Active" end
    if elapsed < t.finish then return "Recovery" end
    return "Finished"
end
function M.CanCancel(t: Timing, elapsed: number): boolean
    return M.Phase(t, elapsed) == "Recovery"
        and elapsed >= t.cancelStart and elapsed < t.cancelEnd
end
return M
