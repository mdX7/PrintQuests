PrintQuests = {}

PrintQuestsSavedData = {
    completedQuests = {
    },
    firstRun = true
}

local frame = CreateFrame("Frame")

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("CRITERIA_UPDATE")
frame:RegisterEvent("QUEST_ACCEPTED")
frame:RegisterEvent("QUEST_TURNED_IN")
frame:RegisterEvent("QUEST_REMOVED")
frame:RegisterEvent("QUEST_WATCH_UPDATE")
frame:RegisterEvent("QUEST_LOG_UPDATE")

local function PrintQuest(printType, questID)
    local questName = C_QuestLog.GetTitleForQuestID(questID)
    
    -- dont print quests which are spammed since 12.0.0
    if (questID == 94713 or 
        questID == 94714 or 
        questID == 94717 or 
        questID == 94718 or 
        questID == 94720 or 
        questID == 94721 or 
        questID == 95003 or 
        questID == 94763 or 
        questID == 94761 or 
        questID == 94758 or 
        questID == 94757 or 
        questID == 94753 or 
        questID == 94752 or 
        questID == 94751 or 
        questID == 94731 or 
        questID == 94725 or 
        questID == 94722 or 
        questID == 94719 or 
        questID == 94711 or 
        questID == 94708 or 
        questID == 94728 or 
        questID == 92857 or -- Ta'readon's Mount Voucher
        questID == 94759 or 
        questID == 94760 or 
        questID == 94762 or 
        questID == 95044) then
        return
    end
    
    if questName then
        print("Quest ".. printType ..": |cFF00FF00" .. questName .. "|r (ID: " .. questID .. ")")
    elseif PrintQuests.ConfidentlyNamedTrackingQuests[questID] then
        print("Quest ".. printType ..": |cFF00FF00TRACKING " .. PrintQuests.ConfidentlyNamedTrackingQuests[questID] .. "|r (ID: " .. questID .. ")")
    elseif PrintQuests.UnsurelyNamedTrackingQuests[questID] then
        print("Quest ".. printType ..": |cFFFFFF00TRACKING " .. PrintQuests.UnsurelyNamedTrackingQuests[questID] .. "|r (ID: " .. questID .. ")")
    else
        print("Quest ".. printType .." |cFFFF0000(Tracking)|r: (ID: " .. questID .. ")")
    end
end

local function QueryCompletedQuests(suppressOutput)
    local currentCompletedQuests = {}
    local completedQuestIDs = C_QuestLog.GetAllCompletedQuestIDs()
    if completedQuestIDs then
        for _, questID in ipairs(completedQuestIDs) do
            currentCompletedQuests[questID] = true
            if not suppressOutput then
                if not PrintQuestsSavedData.completedQuests[questID] then
                    PrintQuest("rewarded", questID)
                end
            end
        end
    end
    if not suppressOutput then
        for questID, _ in pairs(PrintQuestsSavedData.completedQuests) do
            if not currentCompletedQuests[questID] then
                PrintQuest("reverted", questID)
            end
        end
    end
    PrintQuestsSavedData.completedQuests = currentCompletedQuests
end

local isReady = false
local lastQueryTime = 0
local QUERY_THROTTLE_INTERVAL = 0.25 -- in seconds
local function ThrottledQueryCompletedQuests()
    if not isReady then
        return 
    end
    local currentTime = GetTime()
    if currentTime - lastQueryTime > QUERY_THROTTLE_INTERVAL then
        QueryCompletedQuests(false)
        lastQueryTime = currentTime
    end
end

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_ENTERING_WORLD" then
        QueryCompletedQuests(PrintQuestsSavedData.firstRun)
        PrintQuestsSavedData.firstRun = false
        isReady = true
    elseif event == "CRITERIA_UPDATE" or event == "QUEST_LOG_UPDATE" then
        ThrottledQueryCompletedQuests()
    elseif event == "QUEST_ACCEPTED" then
        local questID = ...
        PrintQuest("accepted", questID)
        ThrottledQueryCompletedQuests()
    elseif event == "QUEST_TURNED_IN" then
        local questID = ...
        PrintQuest("turned in", questID)
        ThrottledQueryCompletedQuests()
    elseif event == "QUEST_REMOVED" then
        local questID = ...
        PrintQuest("removed", questID)
        ThrottledQueryCompletedQuests()
    elseif event == "QUEST_WATCH_UPDATE" then
        local questID = ...
        C_Timer.After(0.1, function()
            if C_QuestLog.ReadyForTurnIn(questID) then
                PrintQuest("completed", questID)
                ThrottledQueryCompletedQuests()
            end
        end)
    end
end)
