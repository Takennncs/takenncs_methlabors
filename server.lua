local QBCore = exports['qb-core']:GetCoreObject()
local globalCooldown = 0

local function hasItem(source, name, amount)
    amount = amount or 1
    return (exports.ox_inventory:Search(source, 'count', name) or 0) >= amount
end

QBCore.Functions.CreateCallback('takenncs_methlabors:server:checkCooldown', function(source, cb)
    local currentTime = os.time()
    if currentTime < globalCooldown then
        cb(false)
    else
        cb(true)
    end
end)

RegisterNetEvent('takenncs_methlabors:server:primeiroitem', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        exports.ox_inventory:AddItem(src, 'meth_jobrecive', 1)
        globalCooldown = os.time() + (Config.GlobalCooldown * 60)
        TriggerClientEvent('takenncs_methlabors:client:StartTimer', src, Config.MissionTime * 60)
    end
end)

RegisterNetEvent('takenncs_methlabors:server:DarChaves', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        exports.ox_inventory:RemoveItem(src, 'meth_jobrecive', 1)
        exports.ox_inventory:AddItem(src, 'meth_key', 1)
    end
end)

RegisterNetEvent('takenncs_methlabors:server:RemoveJobItem', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        exports.ox_inventory:RemoveItem(src, 'meth_jobrecive', 1)
    end
end)

RegisterNetEvent('takenncs_methlabors:server:ComprarAcido1', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        if Player.PlayerData.money.cash >= 300 then
            Player.Functions.RemoveMoney('cash', 300)
            exports.ox_inventory:AddItem(src, 'hydrochloric_acid', 1)
        else
            TriggerClientEvent('QBCore:Notify', src, 'Pole piisavalt raha', 'error', 5000)
        end
    end
end)

RegisterNetEvent('takenncs_methlabors:server:ComprarAcido2', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        if Player.PlayerData.money.cash >= 300 then
            Player.Functions.RemoveMoney('cash', 300)
            exports.ox_inventory:AddItem(src, 'sodium_hydroxide', 1)
        else
            TriggerClientEvent('QBCore:Notify', src, 'Pole piisavalt raha', 'error', 5000)
        end
    end
end)

RegisterNetEvent('takenncs_methlabors:server:ComprarAcido3', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        if Player.PlayerData.money.cash >= 450 then
            Player.Functions.RemoveMoney('cash', 450)
            exports.ox_inventory:AddItem(src, 'sulfuric_acid', 1)
        else
            TriggerClientEvent('QBCore:Notify', src, 'Pole piisavalt raha', 'error', 5000)
        end
    end
end)

RegisterNetEvent('takenncs_methlabors:server:ComprarSacosVazios', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        if Player.PlayerData.money.cash >= 15 then
            Player.Functions.RemoveMoney('cash', 15)
            exports.ox_inventory:AddItem(src, 'empty_weed_bag', 1)
        else
            TriggerClientEvent('QBCore:Notify', src, 'Pole piisavalt raha', 'error', 5000)
        end
    end
end)

RegisterNetEvent('takenncs_methlabors:server:scale', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        if Player.PlayerData.money.cash >= 5000 then
            Player.Functions.RemoveMoney('cash', 5000)
            exports.ox_inventory:AddItem(src, 'scale', 1)
        else
            TriggerClientEvent('QBCore:Notify', src, 'Pole piisavalt raha', 'error', 5000)
        end
    end
end)

RegisterNetEvent('takenncs_methlabors:server:fertilizer', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        if Player.PlayerData.money.cash >= 200 then
            Player.Functions.RemoveMoney('cash', 200)
            exports.ox_inventory:AddItem(src, 'fertilizer', 1)
        else
            TriggerClientEvent('QBCore:Notify', src, 'Pole piisavalt raha', 'error', 5000)
        end
    end
end)

RegisterNetEvent('takenncs_methlabors:server:dryingrack', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        if Player.PlayerData.money.cash >= 15000 then
            Player.Functions.RemoveMoney('cash', 15000)
            exports.ox_inventory:AddItem(src, 'drying_rack', 1)
        else
            TriggerClientEvent('QBCore:Notify', src, 'Pole piisavalt raha', 'error', 5000)
        end
    end
end)

RegisterNetEvent('takenncs_methlabors:server:dryingrackadvanced', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        if Player.PlayerData.money.cash >= 35000 then
            Player.Functions.RemoveMoney('cash', 35000)
            exports.ox_inventory:AddItem(src, 'drying_rack_advanced', 1)
        else
            TriggerClientEvent('QBCore:Notify', src, 'Pole piisavalt raha', 'error', 5000)
        end
    end
end)

RegisterNetEvent('takenncs_methlabors:server:FazerMeta', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        if hasItem(src, 'hydrochloric_acid') and hasItem(src, 'sodium_hydroxide') and hasItem(src, 'sulfuric_acid') then
            exports.ox_inventory:RemoveItem(src, 'hydrochloric_acid', 1)
            exports.ox_inventory:RemoveItem(src, 'sodium_hydroxide', 1)
            exports.ox_inventory:RemoveItem(src, 'sulfuric_acid', 1)
            exports.ox_inventory:AddItem(src, 'meth', 2)
            TriggerClientEvent('QBCore:Notify', src, 'Sa tegi amfetamiini', 'primary', 5000)
        else
            TriggerClientEvent('QBCore:Notify', src, 'Sul puuduvad vajalikud kemikaalid', 'error', 5000)
        end
    end
end)

RegisterNetEvent('takenncs_methlabors:server:EmpacotarMeta', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        if hasItem(src, 'meth', 2) and hasItem(src, 'empty_weed_bag') then
            exports.ox_inventory:RemoveItem(src, 'meth', 2)
            exports.ox_inventory:RemoveItem(src, 'empty_weed_bag', 1)
            exports.ox_inventory:AddItem(src, 'meth_bag', 1)
            TriggerClientEvent('QBCore:Notify', src, 'Sa pakkisid amfetamiini', 'primary', 5000)
        else
            TriggerClientEvent('QBCore:Notify', src, 'Sul puuduvad vajalikud esemed', 'error', 5000)
        end
    end
end)
