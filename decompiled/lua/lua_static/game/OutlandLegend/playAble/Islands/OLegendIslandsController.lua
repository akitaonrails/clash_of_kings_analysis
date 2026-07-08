---- 季风群岛
local OLegendIslandsController = class("OLegendIslandsController")
local _OLegendIslandsInstance = nil

OLegendIslandsController.IslandPointId = {
    Spear = "1020", -- 长矛部落
    Bow = "1021",-- 弯刀部落
    Sword = "1022",-- 弓箭部落
}
function OLegendIslandsController.getInstance()
    if not _OLegendIslandsInstance then
        _OLegendIslandsInstance = OLegendIslandsController.new()
        _OLegendIslandsInstance:init()
    end

    return _OLegendIslandsInstance
end

function OLegendIslandsController:init() 
    self.islandsModule = require('game.OutlandLegend.playAble.Islands.OLegendIslandsModule'):create()
    self.hp  = 0
    self.hpMax  = 0
    self.status  = 0
end 

function OLegendIslandsController:getZombiesModle()
    return self.zombiesModle
end 

function OLegendIslandsController:getCanActionConditions() 
    return true
end

--同步信息
function OLegendIslandsController:synchronizeInformation(tbl,pointId) 
    
    self.currLevelId = pointId

end

function OLegendIslandsController:getMainView(parmas)

    return Drequire("game.OutlandLegend.playAble.Islands.OLegendIslandsView"):create(parmas)
end 

function OLegendIslandsController:exitMethod(parmas)

end 

function OLegendIslandsController:pushOutlandElfMoor(key,dirt)
    
end

return OLegendIslandsController
