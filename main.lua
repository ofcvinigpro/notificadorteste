-- =====================================
-- 🔐 TELEGRAM (SEUS DADOS)
-- =====================================
local TELEGRAM_TOKEN = "7876904259:AAFFzeYkNCam75i3b-1TDyMkr8DV7Z5Yvys"
local TELEGRAM_CHAT_ID = "7388756277"

-- =====================================
-- SERVIÇOS
-- =====================================
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- =====================================
-- HTTP (EXECUTOR)
-- =====================================
local function httpPost(url, data)
    local payload = {
        Url = url,
        Method = "POST",
        Headers = {["Content-Type"] = "application/json"},
        Body = HttpService:JSONEncode(data)
    }

    if syn and syn.request then
        syn.request(payload)
    elseif http_request then
        http_request(payload)
    end
end

local function httpGet(url)
    if syn and syn.request then
        return syn.request({Url = url, Method = "GET"}).Body
    elseif http_request then
        return http_request({Url = url, Method = "GET"}).Body
    end
end

-- =====================================
-- UI
-- =====================================
local gui = Instance.new("ScreenGui")
gui.Name = "BrainrotHub"
gui.Parent = player:WaitForChild("PlayerGui")

local yPos = 50
local received = {}

local function createButton(nome, rate, placeId, jobId)
    if received[jobId] then return end
    received[jobId] = true

    local btn = Instance.new("TextButton", gui)
    btn.Size = UDim2.new(0, 540, 0, 60)
    btn.Position = UDim2.new(0, 20, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(25,25,25)
    btn.TextColor3 = Color3.fromRGB(0,255,150)
    btn.TextWrapped = true
    btn.TextSize = 16
    btn.Text = "🧠 "..nome.." | "..rate.."\nClique para entrar no servidor"

    btn.MouseButton1Click:Connect(function()
        TeleportService:TeleportToPlaceInstance(
            tonumber(placeId),
            jobId,
            player
        )
    end)

    yPos += 70
end

-- =====================================
-- 🧠 SCANNER (O SEU — SEM ALTERAÇÃO)
-- =====================================
local plots = workspace:WaitForChild("Plots")

local raridades = {
    Common = true,
    Rare = true,
    Epic = true,
    Legendary = true,
    Mythic = true
}

for _, base in pairs(plots:GetChildren()) do
    if not base:IsA("Model") then continue end

    for _, guiObj in pairs(base:GetDescendants()) do
        if guiObj:IsA("BillboardGui") or guiObj:IsA("SurfaceGui") then
            for _, rateLabel in pairs(guiObj:GetDescendants()) do
                if rateLabel:IsA("TextLabel") then
                    local rate = string.match(rateLabel.Text, "%$[%d%.]+[KMB]?/s")
                    if rate then
                        local nome
                        local menorDist = math.huge

                        for _, nameLabel in pairs(guiObj:GetDescendants()) do
                            if nameLabel:IsA("TextLabel") then
                                local txt = nameLabel.Text
                                if txt ~= ""
                                and not txt:find("%$")
                                and not txt:find("/s")
                                and not raridades[txt] then

                                    local dist = math.abs(
                                        nameLabel.AbsolutePosition.Y - rateLabel.AbsolutePosition.Y
                                    )

                                    if dist < menorDist then
                                        menorDist = dist
                                        nome = txt
                                    end
                                end
                            end
                        end

                        if nome then
                            local msg =
                                "BRAINROT|"..
                                nome.."|"..
                                rate.."|"..
                                game.PlaceId.."|"..
                                game.JobId

                            httpPost(
                                "https://api.telegram.org/bot"..TELEGRAM_TOKEN.."/sendMessage",
                                {
                                    chat_id = TELEGRAM_CHAT_ID,
                                    text = msg
                                }
                            )
                        end
                    end
                end
            end
        end
    end
end

-- =====================================
-- 📡 LEITOR DO TELEGRAM (HUB)
-- =====================================
task.spawn(function()
    local lastUpdate = 0

    while true do
        task.wait(8)

        local body = httpGet(
            "https://api.telegram.org/bot"..TELEGRAM_TOKEN.."/getUpdates?offset="..lastUpdate
        )
        if not body then continue end

        local data = HttpService:JSONDecode(body)

        for _, update in ipairs(data.result) do
            lastUpdate = update.update_id + 1

            if update.message and update.message.text then
                local t = update.message.text
                if t:sub(1,8) == "BRAINROT" then
                    local _, nome, rate, placeId, jobId =
                        string.match(t, "(BRAINROT)|([^|]+)|([^|]+)|([^|]+)|(.+)")

                    if nome and jobId then
                        createButton(nome, rate, placeId, jobId)
                    end
                end
            end
        end
    end
end)

print("✅ Brainrot HUB sincronizado com Telegram")
