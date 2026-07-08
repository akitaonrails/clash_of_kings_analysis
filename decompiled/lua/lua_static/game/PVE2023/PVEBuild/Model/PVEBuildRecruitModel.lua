
local BaseModel = Drequire('game.PVE2023.PVEBuild.Model.PVEBuildBaseModel')
local PVEBuildRecruitModel = class("PVEBuildRecruitModel", BaseModel)
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()

function PVEBuildRecruitModel:getTileBtnFuns()
    return  {"game.PVE2023.PVEBuild.View.PVEBuildCommonView",
             "game.PVE2023.PVEMapPoint.PVERecruitmentLogView"}
end

return PVEBuildRecruitModel