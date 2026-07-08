
local BaseModel = Drequire('game.PVE2023.PVEBuild.Model.PVEBuildBaseModel')
local PVEBuildEventModel = class("PVEBuildEventModel", BaseModel)
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()

function PVEBuildEventModel:getTileBtnFuns()
    return  {"game.PVE2023.PVEBuild.View.PVEBuildCommonView"}
end

return PVEBuildEventModel