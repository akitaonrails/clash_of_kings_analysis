---- 异界传奇
local OLegendGlacierPortModule = class("OLegendGlacierPortModule")
local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_GlacierPortController = require("game.OutlandLegend.playAble.GlacierPort.OLegendGlacierPortController").getInstance()

function OLegendGlacierPortModule:ctor()
   
end

function OLegendGlacierPortModule:getShipImgIndex()
    local glacierPortConfig = OL_PlayAbleController:getPlayAbleModle():getGlacierPortConfig()
    local progressArr = glacierPortConfig.shipFixArr
    local nowProgress = OL_GlacierPortController.buildProgress or 0
    local count = 0
    for k,v in pairs(progressArr) do 
        if nowProgress >= tonumber(v) then 
            count = count + 1
        else
            break        
        end
    end
    -- return count > 0 and "binghe_chuhang_chuan"..count or "binghe_chuhang_chuan1"
    return count > 0 and count or 1
end

function OLegendGlacierPortModule:getMonsterGroupIndex(groupId)
    local glacierPortConfig = OL_PlayAbleController:getPlayAbleModle():getGlacierPortConfig()
    for k,v in pairs(glacierPortConfig.enemys) do 
        if v.groupId == groupId then 
            return k,v.count
        end
    end
end 

return OLegendGlacierPortModule
