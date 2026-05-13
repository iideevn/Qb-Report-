local QBCore = exports['qb-core']:GetCoreObject()
local cooldowns = {}

local function getIdentifier(src, prefix)
    for _, identifier in ipairs(GetPlayerIdentifiers(src)) do
        if identifier:sub(1, #prefix) == prefix then
            return identifier
        end
    end
    return 'Not Found'
end

local function sanitize(text, maxLength)
    text = tostring(text or '')
    text = text:gsub('[\r\n]+', ' ')
    text = text:gsub('@everyone', '@ everyone')
    text = text:gsub('@here', '@ here')
    text = text:sub(1, maxLength)
    return text
end

local function sendDiscordReport(src, report)
    if not Config.Webhook or Config.Webhook == '' or Config.Webhook == 'PUT_DISCORD_WEBHOOK_HERE' then
        print('[qb-report-nui] Webhook is missing in config.lua')
        TriggerClientEvent('qb-report-nui:client:notify', src, 'Webhook is not configured.', 'error')
        return
    end

    local playerName = GetPlayerName(src) or 'Unknown'
    local player = QBCore.Functions.GetPlayer(src)
    local citizenId = player and player.PlayerData and player.PlayerData.citizenid or 'Not Found'
    local license = getIdentifier(src, 'license:')
    local discord = getIdentifier(src, 'discord:')

    local coordsText = 'X: ' .. report.coords.x .. ' | Y: ' .. report.coords.y .. ' | Z: ' .. report.coords.z

    local embed = {
        {
            title = 'New Player Report',
            color = Config.EmbedColor,
            thumbnail = { url = Config.ServerLogo },
            image = { url = Config.ServerBanner },
            fields = {
                { name = 'Report Title', value = report.title, inline = false },
                { name = 'Report Description', value = report.description, inline = false },
                { name = 'Player Name', value = playerName, inline = true },
                { name = 'Server ID', value = tostring(src), inline = true },
                { name = 'Citizen ID', value = citizenId, inline = true },
                { name = 'License ID', value = license, inline = false },
                { name = 'Discord ID', value = discord, inline = false },
                { name = 'Last Location', value = report.location, inline = false },
                { name = 'Coordinates', value = coordsText, inline = false }
            },
            footer = {
                text = Config.ServerName .. ' • Report System'
            },
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ')
        }
    }

    PerformHttpRequest(Config.Webhook, function(err)
        if err ~= 200 and err ~= 204 then
            print(('[qb-report-nui] Discord webhook error: %s'):format(err))
        end
    end, 'POST', json.encode({
        username = Config.ServerName .. ' Reports',
        avatar_url = Config.ServerLogo,
        embeds = embed
    }), { ['Content-Type'] = 'application/json' })
end

RegisterNetEvent('qb-report-nui:server:sendReport', function(data)
    local src = source
    local now = os.time()

    if cooldowns[src] and now - cooldowns[src] < Config.CooldownSeconds then
        local left = Config.CooldownSeconds - (now - cooldowns[src])
        TriggerClientEvent('qb-report-nui:client:notify', src, 'Please wait ' .. left .. ' seconds before sending another report.', 'error')
        return
    end

    local rawTitle = tostring(data.title or '')
    local rawDescription = tostring(data.description or '')

    if #rawTitle > Config.MaxTitleLength then
        TriggerClientEvent('qb-report-nui:client:notify', src, 'Report title cannot exceed ' .. Config.MaxTitleLength .. ' characters.', 'error')
        return
    end

    local title = sanitize(rawTitle, Config.MaxTitleLength)
    local description = sanitize(rawDescription, Config.MaxDescriptionLength)

    if title == '' then
        TriggerClientEvent('qb-report-nui:client:notify', src, 'Report title is required.', 'error')
        return
    end

    if description == '' then
        TriggerClientEvent('qb-report-nui:client:notify', src, 'Report description is required.', 'error')
        return
    end

    local coords = data.coords or {}
    local report = {
        title = title,
        description = description,
        location = sanitize(data.location or 'Unknown', 120),
        coords = {
            x = tonumber(coords.x) or 0.0,
            y = tonumber(coords.y) or 0.0,
            z = tonumber(coords.z) or 0.0
        }
    }

    cooldowns[src] = now
    sendDiscordReport(src, report)
    TriggerClientEvent('qb-report-nui:client:notify', src, 'Report submitted successfully.', 'success')
end)

AddEventHandler('playerDropped', function()
    cooldowns[source] = nil
end)
