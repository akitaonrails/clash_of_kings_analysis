
local BaseModel = Drequire('game.PVE2023.PVEBuild.Model.PVEBuildBaseModel')
local PVEBuildDonateModel = class("PVEBuildDonateModel", BaseModel)
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()

function PVEBuildDonateModel:getTileBtnFuns()
    return  {"game.PVE2023.PVEBuild.View.PVEBuildCommonView"}
end

return PVEBuildDonateModel