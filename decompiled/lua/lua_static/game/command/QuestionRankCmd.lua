local QuestionRankCmd = class("QuestionRankCmd", LuaCommandBase)
function QuestionRankCmd.create()
    MyPrint("QuestionRankCmd.create")
    local ret = QuestionRankCmd.new()
    -- ret:initWithName("question.compete.rank")
    ret:initWithName('questionCompetition.compete.rank')
    return ret
end

function QuestionRankCmd:handleReceive(dict)
    MyPrint("QuestionRankCmd:handleReceive")
    local arca = require("game.command.AllRankCommandAux")
    return arca:playerHandleReceive(self, dict, "serverRanking", true)
    -- CCSafeNotificationCenter:postNotification(GLOBAL_RANK)
    -- return true
end

return QuestionRankCmd