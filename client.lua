local QBCore = exports['qb-core']:GetCoreObject()
local packageWaypointSet = false
local missionTimer = 0

local function hasItem(name, amount)
    amount = amount or 1
    return (exports.ox_inventory:Search('count', name) or 0) >= amount
end

local function toVec3(loc)
    if not loc then return nil end
    return vector3(loc.x, loc.y, loc.z)
end

local function loadModel(model)
    if type(model) == 'number' then
        model = model
    else
        model = GetHashKey(model)
    end
    while not HasModelLoaded(model) do
        RequestModel(model)
        Wait(0)
    end
end

local function loadAnimDict(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(5)
    end
end

CreateThread(function()
    loadModel(`g_m_m_armboss_01`)
    local keyPed = CreatePed(2, `g_m_m_armboss_01`, Config.PedLoc, false, false)
    SetPedFleeAttributes(keyPed, 0, 0)
    SetPedDiesWhenInjured(keyPed, false)
    TaskStartScenarioInPlace(keyPed, "WORLD_HUMAN_STAND_IMPATIENT", 0, true)
    SetPedKeepTask(keyPed, true)
    SetBlockingOfNonTemporaryEvents(keyPed, true)
    SetEntityInvincible(keyPed, true)
    FreezeEntityPosition(keyPed, true)

    local missionTarget = toVec3(Config.PedTargetLoc) or toVec3(Config.PedLoc)
    if missionTarget then
        exports.ox_target:addBoxZone({
            coords = missionTarget,
            size = vector3(1, 1, 2),
            rotation = 0,
            debug = false,
            options = {
                {
                    event = "takenncs_methlabors:client:PedirMissao",
                    icon = "fas fa-box",
                    label = "Räägi Jasoniga",
                    distance = 1.5
                },
            },
        })
    end

    local packageTarget = toVec3(Config.PackageLoc)
    if packageTarget then
        exports.ox_target:addBoxZone({
            coords = packageTarget,
            size = vector3(1.5, 1.5, 2),
            rotation = 0,
            debug = false,
            options = {
                {
                    event = "takenncs_methlabors:client:AbrirCaixa",
                    icon = "fas fa-box",
                    label = "Otsi Kaste",
                    item = "meth_jobrecive",
                    distance = 1.5
                },
            },
        })
    end
end)

CreateThread(function()
    loadModel(`a_m_y_soucent_03`)
    local shopPed = CreatePed(2, `a_m_y_soucent_03`, Config.ShopPedLoc, false, false)
    SetPedFleeAttributes(shopPed, 0, 0)
    SetPedDiesWhenInjured(shopPed, false)
    TaskStartScenarioInPlace(shopPed, "WORLD_HUMAN_STAND_IMPATIENT", 0, true)
    SetPedKeepTask(shopPed, true)
    SetBlockingOfNonTemporaryEvents(shopPed, true)
    SetEntityInvincible(shopPed, true)
    FreezeEntityPosition(shopPed, true)

    exports.ox_target:addBoxZone({
        coords = toVec3(Config.ShopPedTargetLoc) or toVec3(Config.ShopPedLoc),
        size = vector3(1, 1, 2),
        rotation = 0,
        debug = false,
        options = {
            {
                event = "takenncs_methlabors:client:Loja",
                icon = "fas fa-mask",
                label = "Räägi Kelviniga",
                distance = 1.5
            },
        },
    })
end)

local jasonGuards = {
    npcguards = {}
}

local function SpawnGuards()
    for k, v in pairs(jasonGuards.npcguards) do
        if DoesEntityExist(v) then
            DeleteEntity(v)
        end
    end
    jasonGuards.npcguards = {}

    local playerPed = PlayerPedId()
    SetPedRelationshipGroupHash(playerPed, `PLAYER`)
    AddRelationshipGroup('npcguards')

    for k, v in pairs(Config.jasonGuards.npcguards) do
        loadModel(v.model)
        local guard = CreatePed(26, GetHashKey(v.model), v.coords, v.heading, true, true)
        NetworkRegisterEntityAsNetworked(guard)
        local netId = NetworkGetNetworkIdFromEntity(guard)
        SetNetworkIdCanMigrate(netId, true)
        SetNetworkIdExistsOnAllMachines(netId, true)
        SetPedRandomComponentVariation(guard, 0)
        SetPedRandomProps(guard)
        SetEntityAsMissionEntity(guard)
        SetEntityVisible(guard, true)
        SetPedRelationshipGroupHash(guard, `npcguards`)
        SetPedAccuracy(guard, 75)
        SetPedArmour(guard, 100)
        SetPedCanSwitchWeapon(guard, true)
        SetPedDropsWeaponsWhenDead(guard, false)
        SetPedFleeAttributes(guard, 0, false)
        SetPedCombatAttributes(guard, 46, true)
        SetPedCombatAttributes(guard, 5, true)
        SetPedCombatRange(guard, 2)
        SetPedCombatMovement(guard, 2)
        SetPedSeeingRange(guard, 100.0)
        SetPedHearingRange(guard, 100.0)
        GiveWeaponToPed(guard, `WEAPON_PISTOL`, 255, false, false)
        TaskCombatHatedTargetsAroundPed(guard, 100.0, 0)
        TaskGoToEntity(guard, playerPed, -1, 1.0, 10.0, 1073741824.0, 0)
        local random = math.random(1, 2)
        if random == 2 then
            TaskGuardCurrentPosition(guard, 10.0, 10.0, 1)
        end
        jasonGuards.npcguards[k] = guard
    end

    SetRelationshipBetweenGroups(0, `npcguards`, `npcguards`)
    SetRelationshipBetweenGroups(5, `npcguards`, `PLAYER`)
    SetRelationshipBetweenGroups(5, `PLAYER`, `npcguards`)
end

local function CleanupGuards()
    for k, v in pairs(jasonGuards.npcguards) do
        if DoesEntityExist(v) then
            DeleteEntity(v)
        end
    end
    jasonGuards.npcguards = {}
end

RegisterNetEvent('takenncs_methlabors:client:PedirMissao', function()
    if hasItem('meth_jobrecive') or hasItem('meth_key') then
        QBCore.Functions.Notify('Sul on juba tööots või võti.', 'error', 5000)
        return
    end

    QBCore.Functions.TriggerCallback('takenncs_methlabors:server:checkCooldown', function(canStart)
        if not canStart then
            QBCore.Functions.Notify('Jasonil ei ole hetkel rääkimistuju.', 'error', 5000)
            return
        end

        QBCore.Functions.Progressbar('name_here', 'Räägid Jasoniga...', 15000, false, true, {
            disableMovement = true,
            disableCarMovement = true,
            disableMouse = false,
            disableCombat = true,
            disableInventory = true,
        }, {
            animDict = 'misscarsteal4@actor',
            anim = 'actor_berating_loop',
            flags = 16,
        }, {}, {}, function()
            ClearPedTasks(PlayerPedId())
            QBCore.Functions.Notify('Jason andis sulle tööotsa.', 'primary', 7000)
            TriggerServerEvent('takenncs_methlabors:server:primeiroitem')
            SetNewWaypoint(Config.PackageLoc)
            Wait(5000)
            SpawnGuards()
        end, function()
            ClearPedTasks(PlayerPedId())
            QBCore.Functions.Notify('Tegevus tühistatud', 'error', 5000)
        end)
    end)
end)

RegisterNetEvent('takenncs_methlabors:client:AbrirCaixa', function()
    if not hasItem('meth_jobrecive') then
        QBCore.Functions.Notify('Sul on vaja tööotsa paberit.', 'error', 3000)
        return
    end
    if missionTimer > 0 and GetGameTimer() > missionTimer then
        QBCore.Functions.Notify('Aeg sai läbi.', 'error', 5000)
        return
    end
    QBCore.Functions.Progressbar('name_here', 'Otsid kaste...', 5000, false, true, {
        disableMovement = true,
        disableCarMovement = true,
        disableMouse = false,
        disableCombat = true,
        disableInventory = true,
    }, {
        animDict = 'mini@repair',
        anim = 'fixing_a_ped',
        flags = 16,
    }, {}, {}, function()
        ClearPedTasks(PlayerPedId())
        missionTimer = 0
        CleanupGuards()
        TriggerServerEvent('takenncs_methlabors:server:DarChaves')
    end, function()
        ClearPedTasks(PlayerPedId())
        QBCore.Functions.Notify('Tegevus tühistatud', 'error', 3500)
    end)
end)

RegisterNetEvent('takenncs_methlabors:client:Loja', function()
    exports['qb-menu']:openMenu({
        { header = "Kemikalide Pood", isMenuHeader = true },
        { header = "< Sulge menüü", txt = "", params = { event = "qb-menu:closeMenu" } },
        { header = "Osta vesinikkloriidhapet", txt = "Hind: 300$ / tk", params = { event = "takenncs_methlabors:client:ComprarAcido1" } },
        { header = "Osta naatriumhüdroksiidi", txt = "Hind: 300$ / tk", params = { event = "takenncs_methlabors:client:ComprarAcido2" } },
        { header = "Osta väävelhapet", txt = "Hind: 450$ / tk", params = { event = "takenncs_methlabors:client:ComprarAcido3" } },
        { header = "Osta grippkott", txt = "Hind: 15$ / tk", params = { event = "takenncs_methlabors:client:ComprarSacosVazios" } },
        { header = "Osta kaal", txt = "Hind: 5000$ / tk", params = { event = "takenncs_methlabors:client:scale" } },
        { header = "Osta väetis", txt = "Hind: 200$ / tk", params = { event = "takenncs_methlabors:client:fertilizer" } },
        { header = "Osta kuivatuslaud", txt = "Hind: 15000$ / tk", params = { event = "takenncs_methlabors:client:dryingrack" } },
        { header = "Osta täiustatud kuivatuslaud", txt = "Hind: 35000$ / tk", params = { event = "takenncs_methlabors:client:dryingrackadvanced" } },
    })
end)

RegisterNetEvent('takenncs_methlabors:client:ComprarAcido1', function()
    TriggerServerEvent('takenncs_methlabors:server:ComprarAcido1')
    TriggerEvent('takenncs_methlabors:client:Loja')
end)
RegisterNetEvent('takenncs_methlabors:client:ComprarAcido2', function()
    TriggerServerEvent('takenncs_methlabors:server:ComprarAcido2')
    TriggerEvent('takenncs_methlabors:client:Loja')
end)
RegisterNetEvent('takenncs_methlabors:client:ComprarAcido3', function()
    TriggerServerEvent('takenncs_methlabors:server:ComprarAcido3')
    TriggerEvent('takenncs_methlabors:client:Loja')
end)
RegisterNetEvent('takenncs_methlabors:client:ComprarSacosVazios', function()
    TriggerServerEvent('takenncs_methlabors:server:ComprarSacosVazios')
    TriggerEvent('takenncs_methlabors:client:Loja')
end)
RegisterNetEvent('takenncs_methlabors:client:scale', function()
    TriggerServerEvent('takenncs_methlabors:server:scale')
    TriggerEvent('takenncs_methlabors:client:Loja')
end)
RegisterNetEvent('takenncs_methlabors:client:fertilizer', function()
    TriggerServerEvent('takenncs_methlabors:server:fertilizer')
    TriggerEvent('takenncs_methlabors:client:Loja')
end)
RegisterNetEvent('takenncs_methlabors:client:dryingrack', function()
    TriggerServerEvent('takenncs_methlabors:server:dryingrack')
    TriggerEvent('takenncs_methlabors:client:Loja')
end)
RegisterNetEvent('takenncs_methlabors:client:dryingrackadvanced', function()
    TriggerServerEvent('takenncs_methlabors:server:dryingrackadvanced')
    TriggerEvent('takenncs_methlabors:client:Loja')
end)

RegisterNetEvent('takenncs_methlabors:client:EntrarLab', function()
    if not hasItem('meth_key') then
        QBCore.Functions.Notify('Sul on vaja võtit. Vihjeks: Jason', 'error', 4000)
        return
    end
    loadAnimDict('anim@heists@keycard@')
    TaskPlayAnim(PlayerPedId(), 'anim@heists@keycard@', 'exit', 5.0, 1.0, -1, 16, 0, 0, 0, 0)
    Wait(400)
    ClearPedTasks(PlayerPedId())
    TriggerServerEvent('InteractSound_SV:PlayOnSource', 'houses_door_open', 0.25)
    SetEntityCoords(PlayerPedId(), Config.LabsExitLoc)
end)

RegisterNetEvent('takenncs_methlabors:client:SairLab', function()
    loadAnimDict('anim@heists@keycard@')
    TaskPlayAnim(PlayerPedId(), 'anim@heists@keycard@', 'exit', 5.0, 1.0, -1, 16, 0, 0, 0, 0)
    Wait(400)
    ClearPedTasks(PlayerPedId())
    TriggerServerEvent('InteractSound_SV:PlayOnSource', 'houses_door_open', 0.25)
    SetEntityCoords(PlayerPedId(), Config.LabsEntranceLoc.x - 0.5, Config.LabsEntranceLoc.y, Config.LabsEntranceLoc.z)
end)

CreateThread(function()
    exports.ox_target:addBoxZone({
        coords = toVec3(Config.LabsEntranceLoc),
        size = vector3(1, 1, 2),
        rotation = 0,
        debug = false,
        drawSprite = false,
        options = {
            {
                event = "takenncs_methlabors:client:EntrarLab",
                icon = "fas fa-door-open",
                label = "Sisene hoonesse",
                item = "meth_key",
                distance = 1.0
            },
        },
    })

    exports.ox_target:addBoxZone({
        coords = Config.LabsExitLoc,
        size = vector3(1, 1, 4),
        rotation = 0,
        debug = false,
        drawSprite = false,
        options = {
            {
                event = "takenncs_methlabors:client:SairLab",
                icon = "fas fa-door-open",
                label = "Välju laborist",
                distance = 1.0
            },
        },
    })

    exports.ox_target:addBoxZone({
        coords = vector3(986.79, -140.47, -49.0),
        size = vector3(3, 1, 1),
        rotation = 0,
        debug = false,
        drawSprite = false,
        options = {
            {
                event = "takenncs_methlabors:client:MenuProcesso",
                icon = "fas fa-box",
                label = "Kasuta amfetamiini tegemise lauda",
                distance = 2.5
            },
        },
    })
end)

RegisterNetEvent('takenncs_methlabors:client:MenuProcesso', function()
    exports['qb-menu']:openMenu({
        { header = "AMFETAMIIN", isMenuHeader = true },
        { header = "< Tagasi", txt = "", params = { event = "qb-menu:closeMenu" } },
        { header = "Tee amfetamiini", txt = "Vajad: <br> 1x Vesinikkloriidhape <br> 1x Naatriumhüdroksiid <br> 1x Väävelhape", params = { event = "takenncs_methlabors:client:FazerMeta" } },
        { header = "Paki amfetamiini", txt = "Vajad: <br> 1x Tühja grippkotti <br> 2x Amfetamiini", params = { event = "takenncs_methlabors:client:EmpacotarMeta" } },
    })
end)

RegisterNetEvent('takenncs_methlabors:client:FazerMeta', function()
    if not (hasItem('hydrochloric_acid') and hasItem('sodium_hydroxide') and hasItem('sulfuric_acid')) then
        QBCore.Functions.Notify('Sul puuduvad vajalikud kemikaalid.', 'error', 5000)
        return
    end
    TaskStartScenarioInPlace(PlayerPedId(), "PROP_HUMAN_PARKING_METER", 20000, false)
    QBCore.Functions.Progressbar('name_here', 'Valmistad Amfetamiini...', 15000, false, true, {
        disableMovement = true,
        disableCarMovement = true,
        disableMouse = false,
        disableCombat = true,
        disableInventory = true,
    }, {}, {}, {}, function()
        ClearPedTasks(PlayerPedId())
        TriggerServerEvent('takenncs_methlabors:server:FazerMeta')
    end, function()
        ClearPedTasks(PlayerPedId())
        QBCore.Functions.Notify('Tegevus tühistatud', 'error', 3500)
    end)
end)

RegisterNetEvent('takenncs_methlabors:client:EmpacotarMeta', function()
    if not (hasItem('meth', 2) and hasItem('empty_weed_bag')) then
        QBCore.Functions.Notify('Sul puuduvad vajalikud esemed.', 'error', 5000)
        return
    end
    TaskStartScenarioInPlace(PlayerPedId(), "PROP_HUMAN_PARKING_METER", 35000, false)
    QBCore.Functions.Progressbar('name_here', 'Pakendad Amfetamiini...', 25000, false, true, {
        disableMovement = true,
        disableCarMovement = true,
        disableMouse = false,
        disableCombat = true,
        disableInventory = true,
    }, {}, {}, {}, function()
        ClearPedTasks(PlayerPedId())
        TriggerServerEvent('takenncs_methlabors:server:EmpacotarMeta')
    end, function()
        ClearPedTasks(PlayerPedId())
        QBCore.Functions.Notify('Tegevus tühistatud', 'error', 3500)
    end)
end)

RegisterNetEvent('takenncs_methlabors:client:MarkPackage', function()
    if packageWaypointSet then
        DeleteWaypoint()
        packageWaypointSet = false
        QBCore.Functions.Notify('Asukoht peidetud.', 'error', 5000)
        return
    end
    SetNewWaypoint(Config.PackageLoc)
    packageWaypointSet = true
    QBCore.Functions.Notify('Asukoht märgitud kaardile.', 'primary', 5000)
end)

RegisterNetEvent('ox_inventory:usedItem', function(item)
    if item.name ~= 'meth_jobrecive' then
        return
    end
    TriggerEvent('takenncs_methlabors:client:MarkPackage')
end)

RegisterNetEvent('takenncs_methlabors:client:StartTimer', function(seconds)
    missionTimer = GetGameTimer() + (seconds * 1000)
    local minutes = math.floor(seconds / 60)
    QBCore.Functions.Notify('Sul on ' .. minutes .. ' minutit aega!', 'primary', 7000)

    CreateThread(function()
        while missionTimer > 0 and missionTimer > GetGameTimer() do
            Wait(60000)
            if missionTimer == 0 then
                break
            end
            local remaining = math.floor((missionTimer - GetGameTimer()) / 1000 / 60)
            if remaining == 5 then
                QBCore.Functions.Notify('Sul on 5 minutit aega jäänud!', 'error', 5000)
            elseif remaining == 1 then
                QBCore.Functions.Notify('Sul on 1 minut aega jäänud!', 'error', 5000)
            end
        end
        if missionTimer > 0 then
            QBCore.Functions.Notify('Aeg sai läbi!', 'error', 7000)
            CleanupGuards()
            TriggerServerEvent('takenncs_methlabors:server:RemoveJobItem')
        end
        missionTimer = 0
    end)
end)
