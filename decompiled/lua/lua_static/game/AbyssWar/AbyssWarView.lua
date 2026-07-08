

local AbyssWarView = class("AbyssWarView", function( )
	return PopupBaseView:create()
end)

local ccud = cc.UserDefault:getInstance()



--大/小地图切换
local MainViewStateType = {
	MAP = 1,
	AEAR = 2,
}
function AbyssWarView:create()

	CCLoadSprite:call("loadDynamicResourceByName", "AbyssWar_enemy")
	CCLoadSprite:call("loadDynamicResourceByName", "AbyssWar_face")
	CCLoadSprite:call("loadDynamicResourceByName", "AbyssWar_map1")
	CCLoadSprite:call("loadDynamicResourceByName", "AbyssWar_map2")
	CCLoadSprite:call("loadDynamicResourceByName", "AbyssWar_map4")
    local view = AbyssWarView.new()
    Drequire("game.AbyssWar.AbyssWarView_ui"):create(view, 3)
	if view:initView() == false then
		return nil
	end
  	return view
end


function AbyssWarView:ctor()
  
 
end

--miniMap
function AbyssWarView:initView()
     registerTouchHandler(self)
	 self:setTouchEnabled(true)
	 self.ui.m_titleTxt:setString(getLang("52793087"))
    
	 local winSize =  cc.Director:getInstance():getWinSize() 
      local winSize1 = getWinSize()
	 Dprint("winSize = "..winSize.width.." "..winSize.height)
    -- self.ui.m_pNodeShop:setScale(0.8)
    -- self.ui.m_pNodeRank:setScale(0.8)
	 self:unMoveScene()
    return true
end




--刷新UI的方法
function AbyssWarView:refreshMainView(type,data)
	
end 

function AbyssWarView:refreshIntoFight(tbl)
	self.map:selectMapPoint(tbl.unSelectPoint,OL_Controller.currPointId)
end 




function AbyssWarView:unMoveScene()
    local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()
    local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", true)

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
	end

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", true)

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
    end
end 

function AbyssWarView:onControlButton6()
	Dprint("AbyssWarView:onControlButton6")
end 


function AbyssWarView:updateAbyssWarMilestone()


   if not self.milestoneNode then
     self.milestoneNode =  Drequire("game.AbyssWar.AbyssWarMilestone"):create()
     self.ui.m_pNodeMilestone:addChild(self.milestoneNode)
   else 
      self.milestoneNode:updateView()
   end
  
end 

function AbyssWarView:gotoPoint(tbl)
	
	self:refreshMainView(MainViewStateType.OpenMethod,tbl)
end 


function AbyssWarView:touchAear(tbl)
	
	-- if  self.currAreaNode ~= nil  then 
	-- 	self.currAreaNode:removeFromParent()
	-- 	self.currAreaNode = nil
	-- end 
     
	-- --这里默认写1 后续有需求在搞
	 local areaNode = Drequire("game.AbyssWar.AbyssWarAreaView"):create(tbl,1)
	  PopupViewController:addPopupInView(areaNode, true)
	-- self.ui.m_pMapNode:addChild(areaNode)
	-- self.currAreaNode = areaNode
	-- self.map:removeFromParent()
end 



function AbyssWarView:onEnter()
	
     gNotifierCenter:listen("AbyssWar_touchAear", self.touchAear, self)
	 gNotifierCenter:listen("AbyssWar_initMapPoint", self.updateAbyssWarMilestone, self)
     gNotifierCenter:listen("AbyssWar_reward", self.updateAbyssWarMilestone, self)

	 if not self.map then
		 self.map =  Drequire("game.AbyssWar.AbyssWarMapView"):create(self)
		 self.ui.m_pMapNode:addChild(self.map)
	 end

end 
function AbyssWarView:updateMapPoint(tbl)
	self.map:updateMapPoint(tbl)
end 
function AbyssWarView:onExit()
	
	gNotifierCenter:ignore("AbyssWar_touchAear", self.touchAear, self)
    gNotifierCenter:ignore("AbyssWar_initMapPoint", self.updateAbyssWarMilestone, self)
    gNotifierCenter:ignore("AbyssWar_reward", self.updateAbyssWarMilestone, self)
end 
function AbyssWarView:onCleanup()
   self:moveScene()
end 

function AbyssWarView:onInfoClick()
 

	
    local view = Drequire("game.AbyssWar.AbyssWarRulesView"):create()
	PopupViewController:addPopupView(view)
end 

function AbyssWarView:moveScene()
    local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()

    local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", false)

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", false)

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end
end

 
function AbyssWarView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)

    return true 
end

function AbyssWarView:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        
    end
end

function AbyssWarView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    
    
end 
function AbyssWarView:onBtnShop()
	local view = Drequire("game.AbyssWar.AbyssWarShop"):create(146)
    PopupViewController:addPopupView(view)


end 

function AbyssWarView:onBtnRank()
	
	 local view = Drequire('game.AbyssWar.AbyssWarRankView'):create()
     PopupViewController:addPopupInView(view)
end 





return AbyssWarView