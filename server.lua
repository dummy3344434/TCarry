local carryRequests = {}

-- Send carry request
RegisterNetEvent("carry:request")
AddEventHandler("carry:request", function(target)
    local src = source
    carryRequests[target] = src

    TriggerClientEvent("carry:request", target, src)
end)

-- Accept carry
RegisterNetEvent("carry:accept")
AddEventHandler("carry:accept", function()
    local target = source
    local src = carryRequests[target]

    if src then
        TriggerClientEvent("carry:start", target, src)
        carryRequests[target] = nil
    end
end)

-- Admin force carry
RegisterNetEvent("carry:admin")
AddEventHandler("carry:admin", function(target)
    local src = source
    TriggerClientEvent("carry:start", target, src)
end)

-- Stop carry
RegisterNetEvent("carry:stop")
AddEventHandler("carry:stop", function(target)
    TriggerClientEvent("carry:stop", target)
end)