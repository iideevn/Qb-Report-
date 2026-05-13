local QBCore = exports['qb-core']:GetCoreObject()
local nuiOpen = false

local function openReportUi()
    if nuiOpen then return end
    nuiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open' })
end

local function closeReportUi()
    if not nuiOpen then return end
    nuiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

RegisterCommand('report', function()
    openReportUi()
end, false)

RegisterNUICallback('close', function(_, cb)
    closeReportUi()
    cb({ ok = true })
end)

RegisterNUICallback('submitReport', function(data, cb)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local streetHash, crossingHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local streetName = GetStreetNameFromHashKey(streetHash)
    local crossingName = GetStreetNameFromHashKey(crossingHash)
    local zoneName = GetLabelText(GetNameOfZone(coords.x, coords.y, coords.z))

    local locationText = streetName
    if crossingName and crossingName ~= '' then
        locationText = locationText .. ' / ' .. crossingName
    end
    if zoneName and zoneName ~= 'NULL' then
        locationText = locationText .. ' - ' .. zoneName
    end

    TriggerServerEvent('qb-report-nui:server:sendReport', {
        title = tostring(data.title or ''),
        description = tostring(data.description or ''),
        coords = {
            x = tonumber(string.format('%.2f', coords.x)),
            y = tonumber(string.format('%.2f', coords.y)),
            z = tonumber(string.format('%.2f', coords.z))
        },
        location = locationText
    })

    closeReportUi()
    cb({ ok = true })
end)

RegisterNetEvent('qb-report-nui:client:notify', function(message, notifyType)
    QBCore.Functions.Notify(message, notifyType or 'primary')
end)

RegisterKeyMapping('report', 'Open report menu', 'keyboard', '')
