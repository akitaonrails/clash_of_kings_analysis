


local AbyssWarRulesView = class("AbyssWarRulesView", function( )
	  return PopupBaseView:create()
end)

function AbyssWarRulesView:ctor()

 
end

function AbyssWarRulesView:create(index)
    
    local view = AbyssWarRulesView.new()
	Drequire("game.AbyssWar.AbyssWarRulesView_ui"):create(view, 0)
  
	if view:initNode(index) then return view end
end

function AbyssWarRulesView:initNode(index)
    registerTouchHandler(self)
    
	self.index = index

    self.MixedLayoutDesCtl = require('game.MixedLayoutDesCtl'):getInstance()
	CCLoadSprite:call("loadDynamicResourceByName", "AbyssWar_enemy")
    self.mixId = "59919201"
    
    local tittle = self.MixedLayoutDesCtl:getMixeViewTittle(self.mixId)
    self.ui.m_lbTitle:setString(getLang(tittle))

   local  scrollView = cc.ScrollView:create()
   local viewSize = self.ui.m_nodeScroll:getContentSize()
	self.viewSize = viewSize
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	scrollView:setClippingToBounds(true)
    scrollView:setBounceable(false)
    scrollView:setTouchEnabled(true)
    self.scrollView = scrollView
    self.ui.m_nodeScroll:addChild(scrollView)

   
    
	
	return true
end


function AbyssWarRulesView:onTouchBegan( x,y )
	if not touchInside(self.ui.m_touchNode, x, y) then
		return true
	end
	return false
end


function AbyssWarRulesView:onTouchEnded( x,y )
	if not touchInside(self.ui.m_touchNode, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function AbyssWarRulesView:onClickOKBtn( ... )
	PopupViewController:call("removePopupView", self)
end
function AbyssWarRulesView:refreshUI()
	
	  local item, posY = self.MixedLayoutDesCtl:getMixeViewByMixId(self.mixId,self.viewSize)
     if self.layer then
     	self.layer:removeFromParent()
     end
	
	-- local bg = cc.LayerColor:create(cc.c3b(0, 0, 0), self.viewSize.width, posY)
    -- bg:ignoreAnchorPointForPosition(false)
	-- bg:setAnchorPoint(cc.p(0,0))

   self.layer = cc.Layer:create()
   self.layer:addChild(item)
   self.layer:setContentSize(self.viewSize.width,posY)
   item:setPosition(cc.p(self.viewSize.width/2,posY))
   self.scrollView:addChild(self.layer)
   self.scrollView:setContentSize(  self.layer:getContentSize())
   
   local toHeight =  self.layer:getContentSize().height 
   if self.index then
	local node = item:getChildByName(self.index)
	local indexPos =node:getPositionY()
	local realHeight = node.realHeight
	local moveHeigt = indexPos + realHeight
	self.scrollView:setContentOffset(cc.p(0, self.viewSize.height -  toHeight - moveHeigt - realHeight/2))
   else 
 	self.scrollView:setContentOffset(cc.p(0, self.viewSize.height -  toHeight))
   end
  

end



function AbyssWarRulesView:onEnter( ... )
	-- body	
	
	registerScriptObserver(self,self.refreshUI, 'MSG_GET_MULTY_REWARD_DETAIL_BACK')  
	
    self:refreshUI()
end
function AbyssWarRulesView:onExit( ... )
	-- body
	unregisterScriptObserver(self, 'MSG_GET_MULTY_REWARD_DETAIL_BACK')
	
	--self.MixedLayoutDesCtl:purge()
end


return AbyssWarRulesView