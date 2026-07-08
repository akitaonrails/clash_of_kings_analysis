---- 异界传奇
local OLegendHideController = class("OLegendHideController")
local _OLegendHideInstance = nil


function OLegendHideController.getInstance()
    if not _OLegendHideInstance then
        _OLegendHideInstance = OLegendHideController.new()
        _OLegendHideInstance:init()
    end

    return _OLegendHideInstance
end

function OLegendHideController:ctor() 
 
end


function OLegendHideController:init() 


    self.hideModle = require('game.OutlandLegend.playAble.Hide.OLegendHideModule'):create()
    self.hideSeekData = {}
end 



function OLegendHideController:getIceModle()
    return self.hideModle
end 

function OLegendHideController:getCanActionConditions() 
    return true
end


function OLegendHideController:updateHideSeekData(tbl)
    local pointArr = string.split(tbl.pointId,"|")
    local thresholdArr = string.split(tbl.threshold,"|")
    local cdTimeArr = string.split(tbl.cdTime,"|")
    
    self.hideSeekData = {}
    for index = 1,#pointArr do 
        local data = {}
        data.pointId = pointArr[index]
        data.threshold = tonumber(thresholdArr[index]) 
        data.cdTime =  tonumber(cdTimeArr[index]) 
        self.hideSeekData[#self.hideSeekData + 1] = data
    end 
    
    self.monsterInfo = {}
    for _,v in pairs(tbl.monsterInfo or {}) do 
        self.monsterInfo[v.pointId] = v.info
    end 
     
end 

function OLegendHideController:requestUpdateByTimeOver() 
    local params = {
    }
    utils.requestServer("outlandmini.hideSeek.info", params, nil, function ( tbl )
         
        self:updateHideSeekData(tbl)
        self.failuresMax = tonumber(tbl.failuresMax) 
        self.failures =  tonumber( tbl.failures) 

        if tbl.statusInfo then 
            local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
            local arr = OL_Controller:updateMapInfo(tbl.statusInfo)
            gNotifierCenter:trigger("push.outland.map.update",arr)
        end 
        gNotifierCenter:trigger("push.outland.hideSeek",{pointId =  tbl.currLevelId})

	end )
end



function OLegendHideController:outlandHideAndSeek(key,dirt)

    self:updateHideSeekData(dirt)
    self.failuresMax = tonumber(dirt.failuresMax) 
    self.failures =  tonumber( dirt.failures) 
    local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
    
    OL_BattleController.forceGotoPointId = ""
    if self.currLevelId == dirt.currLevelId or (not dirt.currLevelId) then 
        gNotifierCenter:trigger("push.outland.hideSeek",{pointId =  dirt.currLevelId})
    else 
   
        OL_BattleController.forceGotoPointId = dirt.currLevelId
        gNotifierCenter:trigger("outlandLegend_force_change_point", {mPointId = dirt.currLevelId})
        self.currLevelId = dirt.currLevelId --如果这里的坐标 当前地图不符合 需要通知battleView跳转
    end 
   
end 

--同步信息
function OLegendHideController:synchronizeInformation(tbl,pointId) 
    
    self.currLevelId = pointId
    self:updateHideSeekData(tbl)
    self.failuresMax = tonumber(tbl.failuresMax) 
    self.failures =  tonumber( tbl.failures) 
end


function OLegendHideController:getMainView(parmas)

    return Drequire("game.OutlandLegend.playAble.Hide.OLegendHideView"):create(parmas)
end 

function OLegendHideController:exitMethod(parmas)
end 
return OLegendHideController
