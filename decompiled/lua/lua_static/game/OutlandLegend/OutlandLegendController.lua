---- 异界传奇
local OutlandLegendController = class("OutlandLegendController")
local _OutlandLegendInstance = nil

function OutlandLegendController.getInstance()
    if not _OutlandLegendInstance then
        _OutlandLegendInstance = OutlandLegendController.new()
        _OutlandLegendInstance:init()
    end

    return _OutlandLegendInstance
end

function OutlandLegendController:ctor()
 
    --监听消息
   
end

function OutlandLegendController:init()
    self.m_OLAreaId =  "1" -- 赛季
    self.currPointId = ""  
    self.OutlandLegendModule = require('game.OutlandLegend.OutlandLegendModle'):create()
    self.outlandEffect = {}
    self.outlandMonsterList = {} -- 怪
    self.unlcokList = {}
    
    self.guideList   ={}
    -- local data = {}
    -- data.pointId = "1008"
    -- table.insert(self.unlcokList,data)
end 

function OutlandLegendController:addUnclock(list)

    local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()

    for _ ,v in pairs(list or {}) do 
        if  OL_MapController:isMPointStatus(v.id,OL_MapController.MPointState.LOCKED) and tonumber(v.status)  == OL_MapController.MPointState.UNLOCKED then 
            self.unlcokList[#self.unlcokList + 1] = v
            LuaController:flyHint("", "",  getLang("52903479"))
        end 
    end 
end 
function OutlandLegendController:getOutlandLegendModle()
    return self.OutlandLegendModule
end 
function OutlandLegendController:getBase_action_max()
  
    return self.OutlandLegendModule:getSetings_action().max
end 


function OutlandLegendController:checkEndTime()
    
    local timeInfo = self.OutlandLegendModule:getOutlandLegendEndtime()
    if timeInfo  == nil  then  --不展展示时间
        return -1
    end 
    
   if getTimeStamp() >= timeInfo.endTime then 
     return  0 --不展示按钮
   end 
   
    return  1,timeInfo --展示倒计时
end 

function OutlandLegendController:updateMapInfo(list)
    local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
    local mapPointList =  OL_MapController:getMapPointData(self.m_OLAreaId)
    local updateArr = {}
    for  k,v in pairs(list or {}) do 
        local data = mapPointList[v.id or v.pointId]   
        if data  then 
            if data.status ~= tonumber(v.status) then 
                updateArr[#updateArr + 1]  =  v 
            end 
             data.status = tonumber(v.status)
        end 
    end 

    return updateArr
end

function OutlandLegendController:outlandLegendPush(event,data)
   
     --推送总开关

     if event == "push.outland.map.update" then 
        local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
       
        self:addUnclock(data.list)
        OL_MapController:getMapModule():setMapData(data.list)

        local arr = self:updateMapInfo(data.list)
        gNotifierCenter:trigger("push.outland.map.update",arr)
    elseif event == "push.outland.effect" then 
         
        self.outlandEffect = {}

        for _, v in pairs(data.effectList or {}) do
            self.outlandEffect[v.id] = tonumber(v.value)
        end 
        gNotifierCenter:trigger("push.outland.effect")
    elseif event == "push.outland.guideTask" then 
      --  if self.
         self.guideList[data.subTaskId] = "1"
    end 
end 

function OutlandLegendController:initMapList()
    local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
    local mapPointList =  OL_MapController:getMapPointData(self.m_OLAreaId)
    for k, v in pairs(mapPointList or {}) do 
		v.status = OL_MapController.mapModule:getMPointStatus(k)
	end 
end 

function OutlandLegendController:updateGuidData(arr)
    
    for k,v in pairs(arr or {}) do 
        self.guideList[v.guideTaskId] = v.state
    end 
end 
function OutlandLegendController:requestStageList()
    local params = {
      
    }
    utils.requestServer('outland.getStageList', params, nil, function ( tbl )
        local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
        OL_MapController:getMapModule():setMapData(tbl.stageList)
        self.currPointId = tbl.currPoint
        self:initMapList()
        self:updateGuidData(tbl.guidTaskStatus)

        local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
        OL_BattleController:requestEnergy()
        
        gNotifierCenter:trigger("outlandLegend_initMapPoint",tbl)
	end )
end

function OutlandLegendController:requestCheckPoint(pointId)
    local params = {
      {"pointId",CCString:create(pointId)}
    }
    utils.requestServer('outland.double.check', params, nil, function ( tbl )
       
        gNotifierCenter:trigger("outland.double.check",tbl)
	end )
end

function OutlandLegendController:requestExitStage()
    local params = {
      
    }
    utils.requestServer('outland.exitStage', params, nil, function ( tbl )
        
	end )
end

function OutlandLegendController:requesEffectList()
    local params = {
       
    }
    utils.requestServer('outland.getAllEffectObj', params, nil, function ( tbl )
        self.outlandEffect = {}
        for _, v in pairs(tbl.effectList or {}) do
            self.outlandEffect[v.id] = tonumber(v.value)
        end 
	end )
end

--找不到就为0
function OutlandLegendController:getEffectDataById(id)
    return self.outlandEffect[id] or  0 
end

function OutlandLegendController:requesMonsterList()
    utils.requestServer('outland.getMonsterKillInfo', nil, nil, function ( tbl )
        for _, v in pairs(tbl.monsterKill or {}) do
            self.outlandMonsterList[v.enemyId] = v
        end 
        require('game.OutlandLegend.OutlandLegendRedDotMgr').getInstance():_checkActHasRedDots('_oleRdTj', "outlandLegend_refreshTjRed")
    end)
end

function OutlandLegendController:getMonsterDataById(id)
    return self.outlandMonsterList[id] or {}
end

function OutlandLegendController:updateMonsterDataById(tbl)
    local enemyId = tbl.enemyId
    if not self.outlandMonsterList[enemyId] then
        self.outlandMonsterList[enemyId] = {}
    end
    if tbl.victoryCount then
        self.outlandMonsterList[enemyId].victoryCount = tbl.victoryCount
    end
    require('game.OutlandLegend.OutlandLegendRedDotMgr').getInstance():_checkActHasRedDots('_oleRdTj',"outlandLegend_refreshTjRed")
end

function OutlandLegendController:loadEnemyRes()
    for index = 1,17 do 
        CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_Enemy_face"..index)
    end 

    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_Role_face")
end

function OutlandLegendController:openMonsterDetailView(monsterId, data)
    data = data or {}
    if monsterId then
        data.monsterId = monsterId
    end
    local view = Drequire("game.OutlandLegend.report.OLegendReportTJDetailView"):create(data)
	PopupViewController:addPopupView(view)
end 

function OutlandLegendController:getMonsterIconAndDetailView(monsterId, data)
    local enemy =   self.battleModle:getOLBattleEnemyInfo(monsterId)
    
    local node = cc.Node:create()
    local bg =  CCLoadSprite:call("createSprite","ui_oLegend_kuang_m.png")
    node:addChild(bg)
    local icon =  CCLoadSprite:call("createSprite",enemy.icon..".png")
    node:addChild(icon)

    local btn = cc.ControlButton:create("", "Helvetica", 18)
    local iconSize = icon:getContentSize() or cc.size(101, 101)
    btn:setPreferredSize(iconSize)
    btn:setAnchorPoint(cc.p(0.5, 0.5))
    local function onClick()
        self:openMonsterDetailView(monsterId,data)
    end
    btn:addHandleOfControlEvent(onClick, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    node:addChild(btn)
    
    return node
end 

--检查是否开放
function OutlandLegendController:checkOpen()
    local openLevel  = self:getOutlandLegendModle():getOutlandLegendMainConfig().open_main_city_level 
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv < openLevel then
        return false
    end
    if not CCCommonUtilsForLua:isFunOpenByKey("outland_legend") then
        return false
    end
    return true
end

return OutlandLegendController
