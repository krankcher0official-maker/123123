--!strict
-- Client-only visual choreography. Connect before AnimationTrack:Play().
local RunService = game:GetService("RunService")
assert(RunService:IsClient(), "Client only")
local M = {}
export type Handler = (string) -> ()
function M.Bind(track: AnimationTrack, character: Model, handlers: {[string]: Handler}): () -> ()
    local alive = true
    local connections: {RBXScriptConnection} = {}
    local function cancel()
        if not alive then return end
        alive = false
        for _, connection in connections do connection:Disconnect() end
        table.clear(connections)
    end
    for name, handler in handlers do
        table.insert(connections, track:GetMarkerReachedSignal(name):Connect(function(value)
            if not alive then return end
            -- Handlers must not yield; separately cancel any effects they start.
            local ok, err = pcall(handler, value)
            if not ok then warn("VFX marker failed", name, err); cancel() end
        end))
    end
    table.insert(connections, track.Stopped:Connect(cancel))
    table.insert(connections, track.Destroying:Connect(cancel))
    table.insert(connections, character.Destroying:Connect(cancel))
    table.insert(connections, character.AncestryChanged:Connect(function()
        if not character:IsDescendantOf(workspace) then cancel() end
    end))
    if not character:IsDescendantOf(workspace) then cancel() end
    return cancel
end
return M
