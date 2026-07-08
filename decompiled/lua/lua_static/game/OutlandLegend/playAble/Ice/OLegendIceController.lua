---- 异界传奇
local OLegendIceController = class("OLegendIceController")
local _OLegendIceInstance = nil


function OLegendIceController.getInstance()
    if not _OLegendIceInstance then
        _OLegendIceInstance = OLegendIceController.new()
        _OLegendIceInstance:init()
    end

    return _OLegendIceInstance
end

function OLegendIceController:ctor() 

end



function OLegendIceController:init() 

    self.iceFieldMileage = 0  --当前里程值 
    self.iceFieldMileageMax = 0 --里程值上限 
    self.iceFieldTemperature = 0 -- 当前温度 
    self.iceFieldTemperatureMax = 0 -- 温度上限
    self.currLevelId  = 0 --当前所在的地图point 

    self.isAction = true 
    self.isBttle = false 
    self.iceModle = require('game.OutlandLegend.playAble.Ice.OLegendIceModule'):create()

end 



function OLegendIceController:getIceModle()
    return self.iceModle
end 

function OLegendIceController:getCanActionConditions() 
    return  self.isAction
end

function OLegendIceController:updateIceInfo(dirt)

    self.iceFieldMileage = tonumber(dirt.iceFieldMileage) --当前里程值 
    self.iceFieldMileageMax =  tonumber(dirt.iceFieldMileageMax) --里程值上限 
    self.iceFieldTemperature = tonumber(dirt.iceFieldTemperature) -- 当前温度 
    self.iceFieldTemperatureMax = tonumber(dirt.iceFieldTemperatureMax) -- 温度上限
    
end 
function OLegendIceController:outlandIcefield(dirt)


    self:updateIceInfo(dirt)
    local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
    self.isBttle = (dirt.isFight == "1")
    
    if self.currLevelId == dirt.currLevelId then 
        gNotifierCenter:trigger("push.outland.ice",{pointId =  dirt.currLevelId})
    else 
    
        gNotifierCenter:trigger("outlandLegend_force_change_point", {mPointId = dirt.currLevelId})
       
        self.currLevelId = dirt.currLevelId --如果这里的坐标 当前地图不符合 需要通知battleView跳转
    end 
   
end 

--设置当前所在地图点 
function OLegendIceController:setCurrLevelId(mPointId)
    self.currLevelId = mPointId
end 
--同步信息
function OLegendIceController:synchronizeInformation(tbl,pointId) 
    
    self:updateIceInfo(tbl)
    self.currLevelId = pointId
end

function OLegendIceController:exitMethod(parmas)
end 
function OLegendIceController:getMainView(parmas)

    return Drequire("game.OutlandLegend.playAble.Ice.OLegendIceView"):create(parmas)
end 
return OLegendIceController
