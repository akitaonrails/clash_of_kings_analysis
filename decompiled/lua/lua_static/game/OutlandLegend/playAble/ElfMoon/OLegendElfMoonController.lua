---- 异界月光
local OLegendElfMoonController = class("OLegendElfMoonController")
local _OLegendElfMoonInstance = nil
local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()


function OLegendElfMoonController.getInstance()
    if not _OLegendElfMoonInstance then
        _OLegendElfMoonInstance = OLegendElfMoonController.new()
        _OLegendElfMoonInstance:init()
    end

    return _OLegendElfMoonInstance
end

function OLegendElfMoonController:init()
    self.moonModle = require('game.OutlandLegend.playAble.ElfMoon.OLegendElfMoonModule'):create()
    self.dreamEnergy = 0
    self.dreamMaxEnergy = 0
end 

function OLegendElfMoonController:getMoonModle()
    return self.moonModle
end 

function OLegendElfMoonController:getCanActionConditions() 
    return true
end 

function OLegendElfMoonController:getMainView(parmas)

    return Drequire("game.OutlandLegend.playAble.ElfMoon.OLegendElfMoonView"):create(parmas)
end 

function OLegendElfMoonController:updateElfMoonData(dirt)
    self.dreamEnergy = tonumber(dirt.dreamEnergy)
    self.dreamMaxEnergy = tonumber(dirt.dreamMaxEnergy)
end

function OLegendElfMoonController:pushOutlandElfMoon(key,dirt)
    if tonumber(dirt.gameType) == OL_PlayAbleController.PlayAbleType.ELF_MOONLIGHT then
        self:updateElfMoonData(dirt)
    -- gNotifierCenter:trigger("outlandmini.zombies.update", "push.outland.zombies")
    end
   
end

function OLegendElfMoonController:synchronizeInformation(tbl, pointId)
    self.currLevelId = pointId
end

function OLegendElfMoonController:upgradeEnergyLimit()
    local params = {
    }
    utils.requestServer(
        "outlandmini.dreamEnergy.upgrade",
        params,
        nil,
        function(tbl)
            self.dreamMaxEnergy = tonumber(tbl.dreamMaxEnergy)
            gNotifierCenter:trigger("outlandLegend_upgrade_energy_limit")
        end
    )
end
return OLegendElfMoonController
