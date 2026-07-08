local TreasureFamRankCmd = class("TreasureFamRankCmd", LuaCommandBase) 
function TreasureFamRankCmd.create(type)
    MyPrint("TreasureFamRankCmd.create", type)
    local ret = TreasureFamRankCmd.new()
    ret:initWithName("get.treasureFam.rank")
    ret:putParam("type", CCInteger:create(type))
    return ret
end

function TreasureFamRankCmd:handleReceive(dict)
    dump(dictToLuaTable(dict),"TreasureFamRankCmd.handleReceive")
    local arca = require("game.command.AllRankCommandAux")
    return arca:playerHandleReceive(self, dict, "serverRanking", true)
end

return TreasureFamRankCmd