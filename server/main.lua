-- Framework-spezifische Registrierungen
local function setupFrameworkStuff()
    if config.framework == 'esx' then
        -- ESX Registrierungen
        ESX.RegisterUsableItem(config.metalDetectorItem, function(playerId)
            TriggerClientEvent('metal_detector:activateDetector', playerId)
        end)

        ESX.RegisterServerCallback('metal_detector:checkIfPlayerGetsDetected', function(playerId, cb, targetId)
            local xPlayer = ESX.GetPlayerFromId(playerId)

            local metalDetectorItem = xPlayer.getInventoryItem(config.metalDetectorItem)

            if(metalDetectorItem and metalDetectorItem.count > 0) then
                local xTarget = ESX.GetPlayerFromId(targetId)

                if(xTarget) then
                    if(config.detectWeapons) then
                        for k, weapon in pairs(xTarget.getLoadout()) do
                            if(config.detectableWeapons[weapon.name]) then
                                cb(true)
                                return
                            end
                        end
                    end

                    if(config.detectItems) then
                        for k, item in pairs(xTarget.getInventory()) do
                            if(item.count > 0 and config.detectableItemList[item.name]) then
                                cb(true)
                                return
                            end
                        end
                    end
                end
            end

            cb(false)
        end)
    elseif config.framework == 'qbcore' or config.framework == 'qbx' then
        -- QBCore / QBX Registrierungen
        local core = config.framework == 'qbcore' and QBCore or QBX

        core.Functions.CreateUseableItem(config.metalDetectorItem, function(source, item)
            TriggerClientEvent('metal_detector:activateDetector', source)
        end)

        core.Functions.CreateCallback('metal_detector:checkIfPlayerGetsDetected', function(source, cb, targetId)
            local player = core.Functions.GetPlayer(source)
            local metalDetectorItem = player and player.Functions.GetItemByName(config.metalDetectorItem) or nil

            if(metalDetectorItem and metalDetectorItem.amount > 0) then
                local target = core.Functions.GetPlayer(targetId)
                if(target) then
                    if(config.detectWeapons) then
                        -- Bei QBCore/QBX sind Waffen normale Items im Inventar
                        for k, item in pairs(target.PlayerData.items) do
                            if(config.detectableWeapons[item.name]) then
                                cb(true)
                                return
                            end
                        end
                    end

                    if(config.detectItems) then
                        for k, item in pairs(target.PlayerData.items) do
                            if(item.amount > 0 and config.detectableItemList[item.name]) then
                                cb(true)
                                return
                            end
                        end
                    end
                end
            end

            cb(false)
        end)
    end
end

Citizen.CreateThread(function()
    Framework:WaitUntilReady()
    setupFrameworkStuff()
end)
