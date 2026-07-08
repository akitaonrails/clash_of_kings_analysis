KingdomThroneQuestManager = KingdomThroneQuestManager or {}

--------------------------- 发送查找请求 Start ---------------------------
local KingdomThroneGetQuestCmd = class("KingdomThroneGetQuestCmd", LuaCommandBase)
function KingdomThroneGetQuestCmd:create()
    local ret = KingdomThroneGetQuestCmd.new()
    ret:initWithName("expedition.task.show")
    return ret
end

function KingdomThroneGetQuestCmd:handleReceive(dict)

    MyPrint("KingdomThroneGetQuestCmd:handleReceive0 ")
    MyPrint("KingdomThroneGetQuestCmd:handleReceive1 ")

    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "expedition.task.show" then
        return false
    end

    MyPrint("KingdomThroneGetQuestCmd:handleReceive2")

    local params = dictToLuaTable(dict)
    if nil ~= params.errorCode and params.errorCode ~= "" then
        dump("HeroBuyFragmentCmd.create errorCode...")
        LuaController:flyHint("", "", getLang(params.errorCode))
        return true
    end
    -- dump(params,"KingdomThroneGetQuestCmd params: ")
    -- dump(params.params.taskArray,"KingdomThroneGetQuestCmd taskArray: ")

    KingdomThroneQuestManager.QuestOtherScore = params.params.otherScore
    
    KingdomThroneQuestManager.refreshQuestInfo(params.params.taskArray)

    return true
end
--------------------------- 发送查找请求 End ---------------------------

function KingdomThroneQuestManager.getQuestInfo( )
    MyPrint("KingdomThroneQuestManager.getQuestInfo")

    local KingdomThroneGetQuestCmd = KingdomThroneGetQuestCmd:create()
    KingdomThroneGetQuestCmd:send()
end

function KingdomThroneQuestManager.refreshQuestInfo(params)
    if params == nil then
        MyPrint("kingdom manager params is nil")
        return 
    end
    if KingdomThroneQuestManager.QuestInfo == nil then
        MyPrint("kingdom manager QuestInfo is nil")
        return 
    end

    for i,v in ipairs(params) do
        local questId = tostring(v.type)
        for a,b in pairs(KingdomThroneQuestManager.QuestInfo) do
            if type(b) ~= "number" and b.reward then
                if tonumber(b.type) == tonumber(v.type) then
                    b.currentCount = v.currentCount
                    b.maxCount = v.maxCount
                end
            end
        end
    end

    CCSafeNotificationCenter:call("postNotification", "kingdom_quest_refresh")
    dump(KingdomThroneQuestManager.QuestInfo,"KingdomThroneQuestManager refreshQuestInfo: ")
end

function KingdomThroneQuestManager.initQuestInfoFromXML()
    if KingdomThroneQuestManager.QuestInfo ~= nil then
        return
    end
    MyPrint("KingdomThroneQuestManager::initHeroInfoFromXML Begin!")
    local QuestTable = {}
    QuestTable = CCCommonUtilsForLua:getGroupByKey("wk_quest")
    
    KingdomThroneQuestManager.QuestInfo = QuestTable
    -- dump(KingdomThroneQuestManager.QuestInfo, "QuestInfo table from XML = ")
end

return KingdomThroneQuestManager




