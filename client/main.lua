local ESX = exports['es_extended']:getSharedObject()
local spawnedTables = {}
local myTableId = nil
local inGame = false
local cam = nil


RegisterNetEvent('bd_uno:spawnTable', function()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local heading = GetEntityHeading(playerPed)
    local forward = GetEntityForwardVector(playerPed)
    local spawnCoords = coords + forward * 1.5


    local model = GetHashKey("prop_table_03_chr")
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end

    local tableEntity = CreateObject(model, spawnCoords.x, spawnCoords.y, spawnCoords.z, true, false, false)
    PlaceObjectOnGroundProperly(tableEntity)
    SetEntityHeading(tableEntity, heading)

    TriggerServerEvent('bd_uno:registerTable', GetEntityCoords(tableEntity))
end)


RegisterNetEvent('bd_uno:tableRegistered', function(tableId, coords)

end)

RegisterNetEvent('bd_uno:syncTable', function(tableId, coords)
    exports.ox_target:addSphereZone({
        coords = coords,
        radius = 1.5,
        debug = false,
        options = {
            {
                name = 'join_uno_'..tableId,
                icon = 'fas fa-gamepad',
                label = 'Jouer au Uno',
                onSelect = function()
                    TriggerServerEvent('bd_uno:joinTable', tableId)
                end
            }
        }
    })
end)

RegisterNetEvent('bd_uno:joinedTable', function(tableId, players)
    myTableId = tableId
    SendNUIMessage({ action = 'showLobby', players = players })
    SetNuiFocus(true, true)
    

    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(cam, coords.x, coords.y, coords.z + 0.8)
    SetCamRot(cam, -45.0, 0.0, GetEntityHeading(playerPed), 2)
    RenderScriptCams(true, false, 0, true, true)
end)

RegisterNetEvent('bd_uno:updateLobby', function(players)
    SendNUIMessage({ action = 'updateLobby', players = players })
end)

RegisterNetEvent('bd_uno:gameStarted', function(data)
    inGame = true
    SendNUIMessage({
        action = 'startGame',
        players = data.players,
        turn = data.turn,
        discardPile = data.discardPile,
        activeColor = data.activeColor,
        myServerId = GetPlayerServerId(PlayerId())
    })
end)

RegisterNetEvent('bd_uno:updateGame', function(data)
    SendNUIMessage({
        action = 'updateGame',
        turn = data.turn,
        discardPile = data.discardPile,
        activeColor = data.activeColor
    })
end)

RegisterNetEvent('bd_uno:updateHand', function(hand)
    SendNUIMessage({ action = 'updateHand', hand = hand })
end)

RegisterNetEvent('bd_uno:gameEnded', function(winnerId)
    inGame = false
    SendNUIMessage({ action = 'gameEnded', winner = winnerId })
    SetNuiFocus(false, false)
    RenderScriptCams(false, false, 0, true, true)
    DestroyCam(cam, false)
    cam = nil
    myTableId = nil
end)


RegisterNUICallback('startGame', function(data, cb)
    TriggerServerEvent('bd_uno:startGame', myTableId)
    cb('ok')
end)

RegisterNUICallback('playCard', function(data, cb)
    TriggerServerEvent('bd_uno:playCard', myTableId, data.index, data.newColor)
    cb('ok')
end)

RegisterNUICallback('drawCard', function(data, cb)
    TriggerServerEvent('bd_uno:drawCard', myTableId)
    cb('ok')
end)

RegisterNUICallback('leaveTable', function(data, cb)
    TriggerServerEvent('bd_uno:leaveTable', myTableId)
    SetNuiFocus(false, false)
    if cam then
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(cam, false)
        cam = nil
    end
    myTableId = nil
    cb('ok')
end)
