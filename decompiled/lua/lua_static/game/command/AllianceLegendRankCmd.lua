local AllianceLegendRankCmd = class("AllianceLegendRankCmd", LuaCommandBase) -- 一键升级协议
function AllianceLegendRankCmd.create(typee)
    MyPrint("AllianceLegendRankCmd.create", typee)
    local ret = AllianceLegendRankCmd.new()
    if typee == 1 then 
        ret:initWithName("alliancebounty.openrank")
    else
        ret:initWithName("alliancebounty.openrankallserver")
    end
    return ret
end

function AllianceLegendRankCmd:handleReceive(dict)
    MyPrint("AllianceLegendRankCmd.handleReceive")
    local arca = require("game.command.AllRankCommandAux")
    return arca:allianceHandleReceive(self, dict, "allianceRanking")
end

return AllianceLegendRankCmd