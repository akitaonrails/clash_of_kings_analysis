
local OutlandLegendPage1 = class("OutlandLegendPage1",PopupBaseView)
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()

local TAG_WIDTH = 4700 -- 原来4096 地图点偏移量x+300

local TAG_HEIGHT = 4096


local Layer_BUILD_ZORDER = 1001

local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()

function OutlandLegendPage1:create(mainView)
    local view = OutlandLegendPage1.new()
     Drequire("game.OutlandLegend.map.OutlandLegendPage1_ui"):create(view, 0)
	if view:initView(mainView) == false then
		return nil
	end
  	return view
end


function OutlandLegendPage1:ctor()
  
end

function OutlandLegendPage1:updateUnLockTouchEvents(flag)
    self:call("setNeedCheckUpperAllAtOneceListenner", flag)
    self.isTouch = flag
end 
--miniMap
function OutlandLegendPage1:initView(mainView)
    
    self.mainView = mainView
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_map1")
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_map2")
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_map3")
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_map4")
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_mapBg")

     self:call("setModelLayerDisplay", false)
     self:call("setSwallowsTouches", true)
	 self:call("setNeedCheckUpperAllAtOneceListenner", true)
     self:call("setViewSwallowTouch", false)
     registerTouchHandler(self)

    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(self.winSize)

    self.m_container = self.ui.m_pNodeMap

    self.m_mapBgNode = cc.Node:create()
    self.m_mapBgNode:setZOrder(1)
    self.m_container:addChild(self.m_mapBgNode)

    self.m_mapBatchNode = cc.Node:create()
    self.m_mapBatchNode:setZOrder(2)
    self.m_container:addChild(self.m_mapBatchNode)

    self.m_viewPort = HFViewport:call("create")
	self.m_viewPort:call("setViewPortTarget", self.m_container)
    
    
    
    local  mapScaleData = OL_Controller:getOutlandLegendModle():getSetings_mapScale()
    self.mapScaleData = mapScaleData
    self.m_viewPort:call("setAllowZoom", true)
    self.m_viewPort:call("setZoomLimitationMin",mapScaleData.scale_min)
    self.m_viewPort:call("setZoomLimitationMax",mapScaleData.scale_max)
    self.m_viewPort:call("applyZoom", mapScaleData.scale_curr)

    self.currScale = self.m_viewPort:call("getCurZoomScale")
    self.m_viewPort:call("setWorldBound", cc.rect(0, 0,TAG_WIDTH, TAG_HEIGHT))

    self.viewCenterPoint = ccp(TAG_WIDTH / 2,TAG_HEIGHT / 2)
    local centerX = self.winSize.width / 2 - self.viewCenterPoint.x * self.m_container:getScale()
    local centerY = self.winSize.height / 2 - self.viewCenterPoint.y * self.m_container:getScale()
    self.m_container:setPosition(ccp(centerX,centerY))
    -- self.ui.m_pNodeBuild:setPosition(ccp(250,0))
  --  self:addChild(self.m_container)
    self:addChild(self.m_viewPort)

    self:addMapBg()
    self:addMap()
  --  self:setMapPoint()
    self:setTag(HFVIEWPORT_VIEW_TAG)
    
    self:setMapZorder()
    self.isTouch = true
    return true
end


function OutlandLegendPage1:refreshCurrMapScale(curPointId)
    self.m_viewPort:call("setIsScrollBegan", false)
    self.m_viewPort:call("applyZoom", self.currScale)
    
    if not self.ui["m_pNode"..curPointId] then 
        return 
    end 
    local posx,posy=  self.ui["m_pNode"..curPointId]:getPosition()
     
    -- local dsx = ( TAG_WIDTH/2 - posx ) * ( 1- self.currScale)
    -- local dsy = (TAG_HEIGHT/2 - posy )  * ( 1- self.currScale)

    local dsx = posx * self.currScale
    local dsy = posy * self.currScale

    local dst = ccp( (-dsx + self.winSize.width  / 2 ), (-dsy + self.winSize.height / 2))
    
    self.m_viewPort:call("scrollTo", dst, nil, false)
end 


function OutlandLegendPage1:shakeScreen(node, shakeTime, shakeAmplitude,fun)
    local function shakeAction()
        local sequence = {}
        local duration = shakeTime / 10
        local xOffset, yOffset

        for i = 1, 10 do
            xOffset = math.random(-shakeAmplitude, shakeAmplitude)
            yOffset = math.random(-shakeAmplitude, shakeAmplitude)

            local moveBy = cc.MoveBy:create(duration, cc.p(xOffset, yOffset))
            table.insert(sequence, moveBy)

            local moveBack = cc.MoveBy:create(duration, cc.p(-xOffset, -yOffset))
            table.insert(sequence, moveBack)
        end

        local action = cc.Sequence:create(unpack(sequence))
        return action
    end

    node:runAction(shakeAction())
end

function OutlandLegendPage1:moveToMapPointAndUnlock(pointId)

    if not pointId then 
        
        return 
    end 
    local config =   OL_MapController:getMapPointInfo(pointId)
    LuaController:flyHint("", "",  getLang("52903480",getLang(config.baseData.area_name)))

    local function selfCallback() 
        local node = CCNode:create()
        local config =   OL_MapController:getMapPointInfo(pointId)

        local icon = CCLoadSprite:createSprite(config.baseData.area_icon..".png")
        CCCommonUtilsForLua:call("setSpriteGray",icon,true)--蛋糕置灰
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPositionY(182)
        icon:setTag(1001)
        node:addChild(icon)
         
        local img1 = CCLoadSprite:createSprite("ui_oLegend_suo.png")  
        img1:setAnchorPoint(ccp(0.5,0.5))
        img1:setTag(1002)
        img1:setPositionY(182)
        node:addChild(img1)
        
        self:shakeScreen(img1,0.5,20)

        local fadeout = cc.FadeOut:create(1)
		local function callback()
			node:stopAllActions()
            node:removeFromParent()
		end
        local delayTime =  cc.DelayTime:create(0.5)
		local callfunc = cc.CallFunc:create(callback)
	    local seq = cc.Sequence:create(delayTime,fadeout,callfunc)
	    img1:runAction(seq)

        self.ui["m_pNode"..pointId]:addChild(node)
      
        
    end 
    local posx,posy=  self.ui["m_pNode"..pointId]:getPosition()

    local dsx = posx * self.currScale
    local dsy = posy * self.currScale
   
    local func = cc.CallFunc:create(selfCallback)

    local dst = ccp( -dsx + self.winSize.width / 2, -dsy + self.winSize.height / 2)
    self.m_viewPort:call("scrollTo", dst, func, true)

end 
-- 播放多点解锁动画
function OutlandLegendPage1:moveToMapPointAndUnlock_S(pointId,pointArr)
    if not pointId then 
        return 
    end 
    local config = OL_MapController:getMapPointInfo(pointId)
    LuaController:flyHint("", "",  getLang("52903480",getLang(config.baseData.area_name)))

    local function selfCallback() 
        for index, value in ipairs(pointArr) do
            point_Id = value.id
            local node = CCNode:create()
            local config =   OL_MapController:getMapPointInfo(point_Id)

            local icon = CCLoadSprite:createSprite(config.baseData.area_icon..".png")
            CCCommonUtilsForLua:call("setSpriteGray",icon,true)--蛋糕置灰
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPositionY(182)
            icon:setTag(1001)
            node:addChild(icon)
                
            local img1 = CCLoadSprite:createSprite("ui_oLegend_suo.png")  
            img1:setAnchorPoint(ccp(0.5,0.5))
            img1:setTag(1002)
            img1:setPositionY(182)
            node:addChild(img1)
            
            self:shakeScreen(img1,0.5,20)

            local fadeout = cc.FadeOut:create(1)
            local function callback()
                node:stopAllActions()
                node:removeFromParent()
            end
            local delayTime =  cc.DelayTime:create(0.5)
            local callfunc = cc.CallFunc:create(callback)
            local seq = cc.Sequence:create(delayTime,fadeout,callfunc)
            img1:runAction(seq)

            self.ui["m_pNode"..point_Id]:addChild(node)
        end
    end 
    local posx,posy=  self.ui["m_pNode"..pointId]:getPosition()

    local dsx = posx * self.currScale
    local dsy = posy * self.currScale
   
    local func = cc.CallFunc:create(selfCallback)

    local dst = ccp( -dsx + self.winSize.width / 2, -dsy + self.winSize.height / 2)
    self.m_viewPort:call("scrollTo", dst, func, true)

end 

function OutlandLegendPage1:setMapAnchorPoint(posx,posy)
    
    self.m_viewPort:setAnchorPoint(ccp(posx/TAG_WIDTH,posy/TAG_HEIGHT))
end 
function OutlandLegendPage1:moveToMapPoint(pointId,callBack,isScale)

    local posx,posy=  self.ui["m_pNode"..pointId]:getPosition()

    local function selfCallback() 
        if callBack then
            
            if isScale then
                local dst = ccp( (-posx * self.mapScaleData.scale_max + self.winSize.width / 2) ,(-posy * self.mapScaleData.scale_max + self.winSize.height / 2) )
                self.m_viewPort:call("applyZoom", self.mapScaleData.scale_max)
                self.m_viewPort:call("scrollTo", dst, nil, false)
            end 

            callBack()
        end 
    end
    self.currScale = self.m_viewPort:call("getCurZoomScale")
    
   
    local dsx = posx * self.currScale
    local dsy = posy * self.currScale

    local func = cc.CallFunc:create(selfCallback)
    local dst = ccp( -dsx + self.winSize.width / 2, -dsy + self.winSize.height / 2)
    
    self.m_viewPort:call("scrollTo", dst, func, true)
end 

function OutlandLegendPage1:setMapZorder()
    self.ui.m_pNodeBuild:setZOrder(Layer_BUILD_ZORDER)
end 
function OutlandLegendPage1:getMapScale()
    return self.m_container:getScale()
end 

function OutlandLegendPage1:addMapBg()

    -- local colorLayer = cc.LayerColor:create(cc.c4b(255,255,255,255))
    -- colorLayer:setContentSize(cc.size(TAG_WIDTH, TAG_HEIGHT))
    for x = 1,5  do
        for  y = 1,5 do
     
            local bg = CCLoadSprite:call("createSprite", "OutlandLegend_mapBg.png")
            bg:setAnchorPoint(ccp(0,0))
            local posx = (x-1) * 1024
            local posy = (y-1) * 1024
            bg:setPosition(ccp( posx , posy))
            self.m_mapBgNode:addChild(bg)
        end 
    end
   
    
    
   
end 
function OutlandLegendPage1:addMap()

    local bg1 = CCLoadSprite:call("createSprite", "OutlandLegend_map1.png")
    bg1:setAnchorPoint(ccp(1,0))
    bg1:setPosition(self.viewCenterPoint)

    local bg2 = CCLoadSprite:call("createSprite", "OutlandLegend_map2.png")
    bg2:setAnchorPoint(ccp(0,0))
    bg2:setPosition(self.viewCenterPoint)

    local bg3 = CCLoadSprite:call("createSprite", "OutlandLegend_map3.png")
    bg3:setAnchorPoint(ccp(1,1))
    bg3:setPosition(self.viewCenterPoint)

    local bg4 = CCLoadSprite:call("createSprite", "OutlandLegend_map4.png")
    bg4:setAnchorPoint(ccp(0,1))
    bg4:setPosition(self.viewCenterPoint)
 
    self.m_mapBatchNode:addChild(bg1)
    self.m_mapBatchNode:addChild(bg2)
    self.m_mapBatchNode:addChild(bg3)
    self.m_mapBatchNode:addChild(bg4)
end 


--更新状态
function OutlandLegendPage1:updateMapPoint(list)
   
    for k, v in pairs(list) do 
        local id = v.id or v.pointId
        local pointNode =  self.mapPointNodeList[id]
         
        if pointNode then 
            OL_MapController:updateMapPoint(pointNode,id,tonumber(v.status))
        end 
        
    end 
end 



function OutlandLegendPage1:setMapPoint()
    self.mapPointList =  OL_MapController:getMapPointData(OL_Controller.m_OLAreaId)
    self.mapPointNodeList = {}
    for k, v in pairs(self.mapPointList) do 
        local node = OL_MapController:getMapPointIcon(v.baseData, v.status,self.mainView.curPointId)
        self.mapPointNodeList[v.baseData.point_Id] = node 
        if self.ui["m_pNode"..v.baseData.point_Id] then
            self.ui["m_pNode"..v.baseData.point_Id]:addChild(node)
        end
        
    end 
end 


function OutlandLegendPage1:selectMapPoint(old_selectId,new_selectId)
   local old =  self.mapPointNodeList[old_selectId]

   if old then 
     old:getChildByTag(998):setVisible(false)
   end 
   
   local new =  self.mapPointNodeList[new_selectId]
   if new then 
    new:getChildByTag(998):setVisible(true)
  end 
end 
function OutlandLegendPage1:onEnter()
    
end 

function OutlandLegendPage1:onExit()

end 

function OutlandLegendPage1:onTouchBegan(x, y)

    if not self.isTouch then 
        return false
    end 
    self.touchPoint = ccp(x, y)
    gNotifierCenter:trigger("close_map_point_listView")
    return true
end

function OutlandLegendPage1:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        
    end
end

function OutlandLegendPage1:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
 
    for _,v in pairs(self.mapPointNodeList or {}) do
        local touchLayer = v:getChildByTag(999)
        if isTouchInsideVis(touchLayer, x, y) then
            
            if OL_Controller.currPointId ~= _ then 
                
                
                gNotifierCenter:trigger("outlandLegend_select_map_point",_)
            else 
                gNotifierCenter:trigger("outlandLegend_gotoPoint",_)
            end 
           
             
            break
        end
    end
    
end 




return OutlandLegendPage1