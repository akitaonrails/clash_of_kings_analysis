---- 异界传奇
local OLegendComPlayController = class("OLegendComPlayController")
local _OLegendComPalyInstance = nil

function OLegendComPlayController.getInstance()
    if not _OLegendComPalyInstance then
        _OLegendComPalyInstance = OLegendComPlayController.new()
        _OLegendComPalyInstance:init()
    end

    return _OLegendComPalyInstance
end

function OLegendComPlayController:ctor() 

end

function OLegendComPlayController:getCanActionConditions() 
    return true
end

function OLegendComPlayController:init() 
  
    self.ComPalyModle = require('game.OutlandLegend.playAble.Common.OLegendComPlayModule'):create()
end 

function OLegendComPlayController:getComPalyModle()
    return self.ComPalyModle
end 


function OLegendComPlayController:pushOutlandComPlay(dirt)
    
   
end 
--同步信息
function OLegendComPlayController:synchronizeInformation(tbl,pointId) 
    self.currLevelId = pointId
end

function OLegendComPlayController:exitMethod(parmas)
    
end 

function OLegendComPlayController:getMainView(parmas)

    return Drequire("game.OutlandLegend.playAble.Common.OLegendComPlayView"):create(parmas)
end 
return OLegendComPlayController
