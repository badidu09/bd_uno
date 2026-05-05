local ESX = exports['es_extended']:getSharedObject()
local Tables = {}
local activeGames = {}


local function GenerateDeck()
    local deck = {}

    for r = 0, 3 do

        table.insert(deck, { row = r, col = 0, type = 'number', val = 0, color = r })

        for c = 1, 9 do
            table.insert(deck, { row = r, col = c, type = 'number', val = c, color = r })
            table.insert(deck, { row = r + 4, col = c, type = 'number', val = c, color = r })
        end

        for c = 10, 12 do
            local t = (c == 10) and 'skip' or (c == 11 and 'reverse' or 'draw2')
            table.insert(deck, { row = r, col = c, type = t, color = r })
            table.insert(deck, { row = r + 4, col = c, type = t, color = r })
        end

        table.insert(deck, { row = r, col = 13, type = 'wild', color = 'wild' })

        table.insert(deck, { row = r + 4, col = 13, type = 'wild4', color = 'wild' })
    end
    

    for i = #deck, 2, -1 do
        local j = math.random(i)
        deck[i], deck[j] = deck[j], deck[i]
    end
    return deck
end


exports('useUnoItem', function(event, item, inventory, slot, data)
    if event == 'usingItem' then
        local src = inventory.id
        TriggerClientEvent('bd_uno:spawnTable', src)
        return false
    end
end)



RegisterNetEvent('bd_uno:registerTable', function(coords)
    local src = source
    local tableId = #Tables + 1
    Tables[tableId] = {
        host = src,
        coords = coords,
        players = {src},
        hands = {},
        deck = {},
        discardPile = {},
        turn = 1,
        direction = 1,
        inGame = false,
        activeColor = nil
    }
    TriggerClientEvent('bd_uno:tableRegistered', src, tableId, coords)

    TriggerClientEvent('bd_uno:syncTable', -1, tableId, coords)
end)

RegisterNetEvent('bd_uno:joinTable', function(tableId)
    local src = source
    if Tables[tableId] and not Tables[tableId].inGame then
        if #Tables[tableId].players < 4 then
            table.insert(Tables[tableId].players, src)
            TriggerClientEvent('bd_uno:joinedTable', src, tableId, Tables[tableId].players)

            for _, p in ipairs(Tables[tableId].players) do
                TriggerClientEvent('bd_uno:updateLobby', p, Tables[tableId].players)
            end
        else
            TriggerClientEvent('ox_lib:notify', src, {type = 'error', description = 'Table full!'})
        end
    end
end)

local function GetNextPlayer(tableId)
    local t = Tables[tableId]
    t.turn = t.turn + t.direction
    if t.turn > #t.players then t.turn = 1 end
    if t.turn < 1 then t.turn = #t.players end
    return t.turn
end

local function DealCards(tableId)
    local t = Tables[tableId]
    for _, p in ipairs(t.players) do
        t.hands[p] = {}
        for i = 1, 7 do
            table.insert(t.hands[p], table.remove(t.deck))
        end
        TriggerClientEvent('bd_uno:updateHand', p, t.hands[p])
    end

    local firstCard = table.remove(t.deck)
    while firstCard.type == 'wild' or firstCard.type == 'wild4' do
        table.insert(t.deck, firstCard)
        firstCard = table.remove(t.deck)
    end
    table.insert(t.discardPile, firstCard)
    t.activeColor = firstCard.color

    for _, p in ipairs(t.players) do
        TriggerClientEvent('bd_uno:gameStarted', p, {
            players = t.players,
            turn = t.players[t.turn],
            discardPile = t.discardPile,
            activeColor = t.activeColor
        })
    end
end

RegisterNetEvent('bd_uno:startGame', function(tableId)
    local src = source
    if Tables[tableId] and Tables[tableId].host == src and not Tables[tableId].inGame then
        if #Tables[tableId].players >= 2 then
            Tables[tableId].inGame = true
            Tables[tableId].deck = GenerateDeck()
            Tables[tableId].turn = 1
            Tables[tableId].direction = 1
            DealCards(tableId)
        else
            TriggerClientEvent('ox_lib:notify', src, {type = 'error', description = 'Not enough players'})
        end
    end
end)

RegisterNetEvent('bd_uno:playCard', function(tableId, cardIndex, newColor)
    local src = source
    local t = Tables[tableId]
    
    if t and t.inGame and t.players[t.turn] == src then
        local card = t.hands[src][cardIndex]
        local topCard = t.discardPile[#t.discardPile]
        

        local valid = false
        if card.type == 'wild' or card.type == 'wild4' then
            valid = true
        elseif card.color == t.activeColor then
            valid = true
        elseif card.type == 'number' and topCard.type == 'number' and card.val == topCard.val then
            valid = true
        elseif card.type == topCard.type and card.type ~= 'number' then
            valid = true
        end
        
        if valid then
            table.remove(t.hands[src], cardIndex)
            table.insert(t.discardPile, card)
            t.activeColor = card.color
            if card.type == 'wild' or card.type == 'wild4' then
                t.activeColor = newColor
            end
            

            local skipNext = false
            if card.type == 'reverse' then
                if #t.players == 2 then skipNext = true else t.direction = t.direction * -1 end
            elseif card.type == 'skip' then
                skipNext = true
            elseif card.type == 'draw2' then
                local nextP = t.players[GetNextPlayer(tableId)]
                for i=1,2 do table.insert(t.hands[nextP], table.remove(t.deck)) end
                TriggerClientEvent('bd_uno:updateHand', nextP, t.hands[nextP])
                skipNext = true
            elseif card.type == 'wild4' then
                local nextP = t.players[GetNextPlayer(tableId)]
                for i=1,4 do table.insert(t.hands[nextP], table.remove(t.deck)) end
                TriggerClientEvent('bd_uno:updateHand', nextP, t.hands[nextP])
                skipNext = true
            end
            
            if skipNext then GetNextPlayer(tableId) end
            GetNextPlayer(tableId)
            if #t.hands[src] == 0 then
                for _, p in ipairs(t.players) do
                    TriggerClientEvent('bd_uno:gameEnded', p, src)
                end
                t.inGame = false
                return
            end


            for _, p in ipairs(t.players) do
                TriggerClientEvent('bd_uno:updateGame', p, {
                    turn = t.players[t.turn],
                    discardPile = t.discardPile,
                    activeColor = t.activeColor,
                    handsCounts = t.hands
                })
            end
            TriggerClientEvent('bd_uno:updateHand', src, t.hands[src])
        end
    end
end)

RegisterNetEvent('bd_uno:drawCard', function(tableId)
    local src = source
    local t = Tables[tableId]
    if t and t.inGame and t.players[t.turn] == src then
        if #t.deck == 0 then
            for i = 1, #t.discardPile - 1 do
                table.insert(t.deck, table.remove(t.discardPile, 1))
            end
            for i = #t.deck, 2, -1 do
                local j = math.random(i)
                t.deck[i], t.deck[j] = t.deck[j], t.deck[i]
            end
        end
        local card = table.remove(t.deck)
        if card then
            table.insert(t.hands[src], card)
            TriggerClientEvent('bd_uno:updateHand', src, t.hands[src])
        end
        
        GetNextPlayer(tableId)

        for _, p in ipairs(t.players) do
            TriggerClientEvent('bd_uno:updateGame', p, {
                turn = t.players[t.turn],
                discardPile = t.discardPile,
                activeColor = t.activeColor
            })
        end
    end
end)

RegisterNetEvent('bd_uno:leaveTable', function(tableId)
    local src = source
    local t = Tables[tableId]
    if t then
        for i, p in ipairs(t.players) do
            if p == src then
                table.remove(t.players, i)
                break
            end
        end
        if #t.players == 0 then
            Tables[tableId] = nil
        else
            if t.host == src then t.host = t.players[1] end
        end
    end
end)
