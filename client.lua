local carrying = false
local carriedPlayer = nil
local carryRequester = nil

-- Normal carry (request)
RegisterCommand("carry", function()
    if carrying then
        carrying = false
        TriggerServerEvent("carry:stop", GetPlayerServerId(carriedPlayer))
        ClearPedTasks(PlayerPedId())
        carriedPlayer = nil
        return
    end

    local closestPlayer, distance = GetClosestPlayer()

    if closestPlayer ~= -1 and distance <= 2.0 then
        TriggerServerEvent("carry:request", GetPlayerServerId(closestPlayer))
        Notify("Carry request sent")
    else
        Notify("No player nearby")
    end
end)

-- Admin carry (instant)
RegisterCommand("carryadmin", function()
    local closestPlayer, distance = GetClosestPlayer()

    if closestPlayer ~= -1 and distance <= 2.0 then
        carrying = true
        carriedPlayer = closestPlayer
        TriggerServerEvent("carry:admin", GetPlayerServerId(closestPlayer))
    else
        Notify("No player nearby")
    end
end)

-- Accept carry
RegisterCommand("carryaccept", function()
    if carryRequester then
        TriggerServerEvent("carry:accept")
        carryRequester = nil
    else
        Notify("No carry request")
    end
end)

-- Receive carry request
RegisterNetEvent("carry:request")
AddEventHandler("carry:request", function(sourceId)
    carryRequester = sourceId
    Notify("Carry request received. Type /carryaccept")
end)

-- Start carry (target)
RegisterNetEvent("carry:start")
AddEventHandler("carry:start", function(sourceId)
    local targetPed = PlayerPedId()
    local carrierPed = GetPlayerPed(GetPlayerFromServerId(sourceId))

    RequestAnimDict("missfinale_c2mcs_1")
    while not HasAnimDictLoaded("missfinale_c2mcs_1") do
        Wait(10)
    end

    AttachEntityToEntity(
        targetPed,
        carrierPed,
        0,
        0.27, 0.15, 0.63,
        0.5, 0.5, 180.0,
        false, false, false, false, 2, false
    )

    TaskPlayAnim(
        targetPed,
        "missfinale_c2mcs_1",
        "fin_c2_mcs_1_camman",
        8.0, -8.0, -1, 33, 0, false, false, false
    )
end)

-- Stop carry
RegisterNetEvent("carry:stop")
AddEventHandler("carry:stop", function()
    DetachEntity(PlayerPedId(), true, false)
    ClearPedTasks(PlayerPedId())
end)

-- Helpers
function GetClosestPlayer()
    local players = GetActivePlayers()
    local closestDistance = -1
    local closestPlayer = -1
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)

    for _, player in ipairs(players) do
        local targetPed = GetPlayerPed(player)
        if targetPed ~= playerPed then
            local targetCoords = GetEntityCoords(targetPed)
            local distance = #(playerCoords - targetCoords)

            if closestDistance == -1 or distance < closestDistance then
                closestPlayer = player
                closestDistance = distance
            end
        end
    end

    return closestPlayer, closestDistance
end

function Notify(msg)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(msg)
    DrawNotification(false, false)
end