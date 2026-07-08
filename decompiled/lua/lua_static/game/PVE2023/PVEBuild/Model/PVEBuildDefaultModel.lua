
local BaseModel = Drequire('game.PVE2023.PVEBuild.Model.PVEBuildBaseModel')
local PVEBuildDefaultModel = class("PVEBuildDefaultModel", BaseModel)
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()

function PVEBuildDefaultModel:getTileBtnFuns(carrierConfigId)
    if not table.isNilOrEmpty(self.buildConfig) then
        if self.buildConfig.type == "79" then -- 大神树
            return  {"game.PVE2023.PVEMapPoint.PVEMonsterRankView"}
        else
            return  {"game.DressIntroduction.CommonInfoViewNew"}
        end
    else
        return  {"game.DressIntroduction.CommonInfoViewNew"}
    end
end

function PVEBuildDefaultModel:getFunsExtParams(carrierConfigId)
    self:getBuildConfig(carrierConfigId)
    if not table.isNilOrEmpty(self.buildConfig) then
        if self.buildConfig.type == "79" then -- 大神树
            return  {{showType=1}}
        else
            return  {{title=getLang(self.buildConfig.name), info=getLang(self.buildConfig.desc)}}
        end        
    else
        return  {{title="", info=""}}
    end
end

function PVEBuildDefaultModel:getTileBtnIcons(moduleId)
    if not table.isNilOrEmpty(self.buildConfig) then
        if self.buildConfig.type == "79" then
            return {"PVE_icon_paihangbang"}
        else
            return {"PVE_icon_chakan"}
        end
    else
        return {"PVE_icon_chakan"}
    end
end

function PVEBuildDefaultModel:getTileBtnNames(moduleId)
    if not table.isNilOrEmpty(self.buildConfig) then
        if self.buildConfig.type == "79" then
            return {"683940"}
        else
            return {"105384"}
        end
    else
        return {"105384"}
    end
end

return PVEBuildDefaultModel