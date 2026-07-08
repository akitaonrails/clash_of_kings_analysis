
local BaseModel = Drequire('game.PVE2023.PVEBuild.Model.PVEBuildBaseModel')
local PVEBuildPayItemModel = class("PVEBuildPayItemModel", BaseModel)
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()

function PVEBuildPayItemModel:getTileBtnFuns()
    return  {"game.PVE2023.PVEBuild.View.PVEBuildCommonView"}
end

function PVEBuildPayItemModel:getConsumeArr()
    return self:getConsumeArrByString(self.buildData.consume)
end

function PVEBuildPayItemModel:getConsumeArrByString(consume)
    local items = {}
    local arr = string.splitNSep(consume, "|;")
    for i,v in ipairs(arr) do
        local tmp = {itemId=atoi(v[1]), type=0, num=atoi(v[2])}
        table.insert(items, tmp)
	end
    return items
end

return PVEBuildPayItemModel