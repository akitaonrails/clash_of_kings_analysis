
local BaseModel = Drequire('game.PVE2023.PVEBuild.Model.PVEBuildBaseModel')
local PVEBuildTreatModel = class("PVEBuildTreatModel", BaseModel)
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()

function PVEBuildTreatModel:getTileBtnFuns()
    return  {"game.PVE2023.PVEBuild.View.PVEBuildCommonView"}
end

return PVEBuildTreatModel