
local BaseModel = Drequire('game.PVE2023.PVEBuild.Model.PVEBuildBaseModel')
local PVEBuildFightModel = class("PVEBuildFightModel", BaseModel)
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()

function PVEBuildFightModel:getTileBtnFuns()
    return  {"game.PVE2023.PVEMapPoint.PVEMonsterPopView",
             "game.PVE2023.PVEMapPoint.PVEMonsterRankView"}
end

function PVEBuildFightModel:getFunsExtParams()
    return  {nil,{showType=1}}
end

return PVEBuildFightModel