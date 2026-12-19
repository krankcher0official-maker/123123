--!strict
-- Shared admission controller. Reservations are estimates, not GPU measurements.
local RunService = game:GetService("RunService")
assert(RunService:IsClient(), "Client only")
local M = {}
export type Cost = {parts: number, beams: number, particles: number, lights: number, trails: number?}
local limits: Cost = {parts=120, beams=80, particles=240, lights=4, trails=32}
local used: Cost = {parts=0, beams=0, particles=0, lights=0, trails=0}
local function valid(n: number): boolean
    return n >= 0 and n < math.huge and n % 1 == 0
end
function M.Reserve(cost: Cost): (() -> ())?
    local p,b,e,l,t = cost.parts,cost.beams,cost.particles,cost.lights,cost.trails or 0
    if not (valid(p) and valid(b) and valid(e) and valid(l) and valid(t)) then return nil end
    if used.parts+p > limits.parts or used.beams+b > limits.beams or used.particles+e > limits.particles or used.lights+l > limits.lights or (used.trails or 0)+t > (limits.trails or 0) then return nil end
    used.parts += p; used.beams += b; used.particles += e; used.lights += l; used.trails = (used.trails or 0)+t
    local released = false
    return function()
        if released then return end
        released = true
        used.parts -= p; used.beams -= b; used.particles -= e; used.lights -= l; used.trails = (used.trails or 0)-t
    end
end
function M.Stats(): Cost
    return table.clone(used)
end
return M
