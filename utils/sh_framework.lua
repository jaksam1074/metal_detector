-- Framework-Abstraktionsschicht für ESX, QBCore und QBX
-- Initialisiert das jeweilige Framework-Objekt (ESX, QBCore, QBX)
-- basierend auf config.framework.

config = config or {}

Framework = {}
Framework.name = config.framework

-- Gibt das Core-Objekt (QBCore oder QBX) zurück
local function getCoreObject()
    if Framework.name == 'qbcore' then
        return QBCore
    elseif Framework.name == 'qbx' then
        return QBX
    end
    return nil
end

-- Framework-Objekt initialisieren (läuft sowohl auf Client als auch auf Server)
Framework.loaded = false

Citizen.CreateThread(function()
    if Framework.name == 'esx' then
        if IsDuplicityVersion() then
            -- Server-Seite: ESX per exports
            ESX = exports['es_extended']:getSharedObject()
        else
            -- Client-Seite: ESX per Event
            while not ESX do
                TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
                Citizen.Wait(0)
            end
        end
    elseif Framework.name == 'qbcore' then
        while not QBCore do
            QBCore = exports['qb-core']:GetCoreObject()
            Citizen.Wait(0)
        end
    elseif Framework.name == 'qbx' then
        while not QBX do
            QBX = exports['qbx_core']:GetCoreObject()
            Citizen.Wait(0)
        end
    end

    Framework.loaded = true
end)

-- Wartet, bis das Framework-Objekt initialisiert ist
function Framework:WaitUntilReady()
    while not Framework.loaded do
        Citizen.Wait(100)
    end
end

-- Server-seitige Hilfsfunktionen (nur auf Server sicher aufrufbar)
if IsDuplicityVersion() then
    -- Gibt den Spieler-Objekt zurück (ESX: xPlayer, QBCore/QBX: Player)
    function Framework:GetPlayer(source)
        if self.name == 'esx' then
            return ESX.GetPlayerFromId(source)
        elseif self.name == 'qbcore' or self.name == 'qbx' then
            return getCoreObject().Functions.GetPlayer(source)
        end
        return nil
    end

    -- Gibt die Anzahl eines Items im Inventar zurück
    function Framework:GetItemCount(player, itemName)
        if self.name == 'esx' then
            local item = player and player.getInventoryItem(itemName) or nil
            return item and item.count or 0
        elseif self.name == 'qbcore' or self.name == 'qbx' then
            local item = player and player.Functions.GetItemByName(itemName) or nil
            return item and item.amount or 0
        end
        return 0
    end

    -- Gibt alle Waffen-Namen des Spielers zurück (Loadout)
    function Framework:GetLoadoutNames(player)
        if self.name == 'esx' then
            local names = {}
            if player and player.getLoadout then
                for k, weapon in pairs(player.getLoadout()) do
                    if weapon and weapon.name then
                        table.insert(names, weapon.name)
                    end
                end
            end
            return names
        elseif self.name == 'qbcore' or self.name == 'qbx' then
            -- Bei QBCore/QBX sind Waffen normale Items im Inventar
            local names = {}
            local playerData = player and player.PlayerData or nil
            if playerData and playerData.items then
                for k, item in pairs(playerData.items) do
                    if item and item.name then
                        table.insert(names, item.name)
                    end
                end
            end
            return names
        end
        return {}
    end

    -- Gibt alle Item-Namen des Spielers zurück (Inventar)
    function Framework:GetInventoryNames(player)
        if self.name == 'esx' then
            local names = {}
            if player and player.getInventory then
                for k, item in pairs(player.getInventory()) do
                    if item and item.name then
                        table.insert(names, item.name)
                    end
                end
            end
            return names
        elseif self.name == 'qbcore' or self.name == 'qbx' then
            local names = {}
            local playerData = player and player.PlayerData or nil
            if playerData and playerData.items then
                for k, item in pairs(playerData.items) do
                    if item and item.name then
                        table.insert(names, item.name)
                    end
                end
            end
            return names
        end
        return {}
    end
end
