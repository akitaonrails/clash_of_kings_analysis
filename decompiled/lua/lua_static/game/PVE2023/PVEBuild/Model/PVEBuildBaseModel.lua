
local PVEBuildBaseModel = class("PVEBuildBaseModel")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()

function PVEBuildBaseModel:ctor()
    self:initData()
end

function PVEBuildBaseModel:initData()
    self.allData = {}
    self.buildData = {}
    self.moduleConfig = {}
    self.buildConfig = {}
    self.mapTileBtnNames = {}
    self.viewBtnNames = {}
    self.viewStateBtnNames = {}
    self.mapTileBtnIcons = {}
end

function PVEBuildBaseModel:resetData()
    self.allData = nil
end

function PVEBuildBaseModel:setAllData(data)
    self.allData = data
    self.buildData = data.buildInfo or {}
end

function PVEBuildBaseModel:getAllData()
    return self.allData
end

function PVEBuildBaseModel:getBuildConfig(carrierId)
    if table.isNilOrEmpty(self.buildConfig) then
        self.buildConfig = PVEMapCtl:getPVEConfig():getCarrierConfig(carrierId)
    end

    return self.buildConfig
end

function PVEBuildBaseModel:getModuleConfig(moduleId)
    if table.isNilOrEmpty(self.moduleConfig) then
        self.moduleConfig = PVEMapCtl:getPVEConfig():getCarrierModuleConfig(moduleId)
    end

    return self.moduleConfig
end

function PVEBuildBaseModel:getTileBtnIcons(moduleId)
    if table.isNilOrEmpty(self.mapTileBtnIcons) then
        local config = self:getModuleConfig(moduleId)
        if config and config.icon then
            self.mapTileBtnIcons = string.split(config.icon, "|")
        end
    end
    return self.mapTileBtnIcons
end

function PVEBuildBaseModel:getTileBtnNames(moduleId)
    if table.isNilOrEmpty(self.mapTileBtnNames) then
        local names = {}
        local config = self:getModuleConfig(moduleId)
        if config and config.btn then
            names = string.splitNSep(config.btn, "|,")
        end
        self.mapTileBtnNames = names[1] or {}
        self.viewBtnNames = names[2] or {}
        self.viewStateBtnNames = names[3] or {}
    end
    return self.mapTileBtnNames
end

function PVEBuildBaseModel:getViewBtnNames(moduleId)
    if table.isNilOrEmpty(self.viewBtnNames) then
        self:getTileBtnNames(moduleId)
    end
    return self.viewBtnNames
end

function PVEBuildBaseModel:getViewStateBtnNames(moduleId)
    if table.isNilOrEmpty(self.viewStateBtnNames) then
        self:getTileBtnNames(moduleId)
    end
    return self.viewStateBtnNames
end

function PVEBuildBaseModel:getTileBtnFuns()

end

function PVEBuildBaseModel:getFunsExtParams()
    return nil
end

return PVEBuildBaseModel