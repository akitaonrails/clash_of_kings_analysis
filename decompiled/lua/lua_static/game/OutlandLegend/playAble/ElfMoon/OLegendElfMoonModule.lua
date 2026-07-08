---- 异界传奇
local OLegendElfMoonModule = class("OLegendElfMoonModule")
local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_ElfMoonController = require("game.OutlandLegend.playAble.ElfMoon.OLegendElfMoonController").getInstance()
function OLegendElfMoonModule:ctor()
    
end

function OLegendElfMoonModule:getUpgradeLevel()
    local moonConfig = OL_PlayAbleController:getPlayAbleModle():getOLegendMoonConfig()
    local level = 1
    local maxLevel = #moonConfig.upgradeMax
    local nowMaxLevel = OL_ElfMoonController.dreamMaxEnergy
    for key, value in pairs(moonConfig.upgradeMax) do
       if tonumber(value) == nowMaxLevel then
            level = key == maxLevel and key or key + 1 
            break
       end
    end
    return level  -- 下一级
end

return OLegendElfMoonModule
