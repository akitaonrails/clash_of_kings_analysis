---- 异界丧尸
local OLegendElfMoorController = class("OLegendElfMoorController")
local _OLegendElfMoorInstance = nil


function OLegendElfMoorController.getInstance()
    if not _OLegendElfMoorInstance then
        _OLegendElfMoorInstance = OLegendElfMoorController.new()
        _OLegendElfMoorInstance:init()
    end

    return _OLegendElfMoorInstance
end

function OLegendElfMoorController:ctor() 

end

function OLegendElfMoorController:init() 
    self.zombiesModle = require('game.OutlandLegend.playAble.Zombies.OLegendZombiesModule'):create()
    self.hp  = 0
    self.hpMax  = 0
    self.status  = 0
end 


function OLegendElfMoorController:getZombiesModle()
    return self.zombiesModle
end 

function OLegendElfMoorController:getCanActionConditions() 
    return true
end


function OLegendElfMoorController:outlandElfMoor(key,dirt)


end 



--同步信息
function OLegendElfMoorController:synchronizeInformation(tbl,pointId) 
    
    self.currLevelId = pointId

end


function OLegendElfMoorController:getMainView(parmas)

    return Drequire("game.OutlandLegend.playAble.ElfMoor.OLegendElfMoorView"):create(parmas)
end 

function OLegendElfMoorController:exitMethod(parmas)
end 


function OLegendElfMoorController:pushOutlandElfMoor(key,dirt)
    
   
    
   
end

return OLegendElfMoorController
