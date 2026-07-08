local QuestionDetailCmd = class("QuestionDetailCmd", LuaCommandBase)
function QuestionDetailCmd.create()
    MyPrint("QuestionDetailCmd.create")
    local ret = QuestionDetailCmd.new()
    ret:initWithName("questionCompetition.details")
    return ret
end

function QuestionDetailCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    flag = dictToLuaTable(dict)
    Dprint("QuestionDetailCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    
    CCSafeNotificationCenter:postNotification("question_answer_detail", params)
    return true
end

return QuestionDetailCmd

-- local AllianceLegendListCmd = class("AllianceLegendListCmd", LuaCommandBase)
-- function AllianceLegendListCmd.create(name)
--     MyPrint("AllianceLegendListCmd.create")
--     local ret = AllianceLegendListCmd.new()
--     ret:initWithName("alliancebounty.openUI")
--     return ret
-- end

-- function AllianceLegendListCmd:handleReceive(dict)
--     local flag, params = self:parseMsg(dict)
--     Dprint("AllianceLegendListCmd:handleReceive | parse flag=", flag)
--     if (type(flag) == "boolean") then
--         return flag
--     end
    
--     CCSafeNotificationCenter:postNotification("alliance_legend_quest_refresh", params)
--     return true
-- end


-- return AllianceLegendListCmd