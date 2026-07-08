-- @Author: yanwei
-- @Date: 2021-05-26 10:16:12
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-26 10:16:12
-- 码头建筑状态
local NCFunBuildState = Drequire('game.NightCity.building.NCFunBuildState')
local NCTradeController = require('game.NightCity.control.NCTradeController')
 local NewNavigationCtl = require('game.NewNavigation.NewNavigationCtl'):getInstance()
local DockBuildState = class('DockBuildState', NCFunBuildState)

local DockAniName = {
    [1] = 'dachuan1',
    [2] = 'dachuan2'
}

function DockBuildState:initBubble()
    -- 初始化
      self.m_bubbleIconNode:removeAllChildren()

 
   if CCCommonUtilsForLua:isFunOpenByKey("new_navigation_open") then
        CCLoadSprite:call("loadDynamicResourceByName", "SeaTrade_face")
        
        
      local icon = CCLoadSprite:createSprite("icon_navigation_rukou.png")
       icon:setTag(1001)
       icon:setPositionY(10)
       self.m_bubbleIconNode:addChild(icon)

        local icon1 = CCLoadSprite:createSprite("seaTrade_icon.png")
        icon1:setTag(1002)
        icon1:setScale(0.6)
        icon1:setPositionY(10)
       self.m_bubbleIconNode:addChild(icon1)
   else
   
      local icon = CCLoadSprite:createSprite("monthcard_icon.png")
       self.m_bubbleIconNode:addChild(icon)
   end 
  
  
   
    self:playNodeShakeState(self.m_bubbleNode)

    self.m_state = -1

    -- local icon = string.format("%s.png","seaTrade_icon")
	-- 		local icon_cargoOk1 = CCLoadSprite:createSprite(icon)
	-- 		tn:addChild(icon_cargoOk1)
end

function DockBuildState:onCheckBubble()
    if not self.super.onCheckBubble(self) then
        return
    end
	if not FunBuildController:call("IsHaveRecordeByKey", "nightcity_guide") then
        return
    end

    if CCCommonUtilsForLua:isFunOpenByKey("new_navigation_open") then
         
        self.m_bubbleNode:setVisible(false)
        local NewNavigationCtl = require('game.NewNavigation.NewNavigationCtl'):getInstance()
 --if not CCCommonUtilsForLua:isFunOpenByKey("subscribe") 
        local  new_navigation_open = CCCommonUtilsForLua:isFunOpenByKey("new_navigation_open")
        local  isNavigation = function()
            if not new_navigation_open then 
                return false
            end 

            if NewNavigationCtl:getIsViewRerwardDubble() then
                return true
            end 

            if  FunBuildController:call("getInstance"):call("checkSpeBuildLock", SPE_BUILD_CARGO) then
                return false
            end 
         
		
		    return  PortActController:call("isCanRwd") 
	    end 
        
        local node1001 =   self.m_bubbleIconNode:getChildByTag(1001)
        local node1002 =   self.m_bubbleIconNode:getChildByTag(1002)
        if  isNavigation() then
            self.m_bubbleNode:setVisible(true)

            if node1001 then
                node1001:setVisible(true)
            end 

            if node1002 then
                node1002:setVisible(false)
            end 
           
        elseif NewNavigationCtl:getIsViewDubble() then 

            self.m_bubbleNode:setVisible(true)
            if node1001 then
                node1001:setVisible(false)
            end 

            if node1002 then
                node1002:setVisible(true)   
            end 
        end 

         
    else 
        local state = NCTradeController:getInstance():checkBubbleState()
        local isVisible = state>0 
        self.m_bubbleNode:setVisible(isVisible)
        if self.m_state == state then
            -- 状态改变时更新
            return
        end
        self.m_state = state
        NightCityController:getInstance():trigger(NightCityEvents.DockRefreshShipAni, isVisible, DockAniName[state])
    end 
    -- 0 无 1待出发 2满载
    
end

function DockBuildState:onBubbleBtnClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if CCCommonUtilsForLua:isFunOpenByKey("new_navigation_open") then 
        if NewNavigationCtl:isOpen() then
              NewNavigationCtl:showPopView(2)
        end 
    else 
        local tradeView = Drequire('game.NightCity.dockCity.NCTradeView'):create(self.m_buildingKey)
        PopupViewController:addPopupInView(tradeView)
    end
end

function DockBuildState:onEnter()
    local ncControl = NightCityController:getInstance()
    ncControl:listen(NightCityEvents.DockRefreshState, self.onCheckBubble, self)

    if not NCTradeController:getInstance():isOpen() then
        return
    end
    if not NCTradeController:getInstance():getDockData() then
        NCTradeController:getInstance():reqData()
    end
    self:onCheckBubble()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:onCheckBubble(dt) end, 5, false)
end

function DockBuildState:onExit()
    NightCityController:getInstance():ignoreScope(self)

    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

return DockBuildState