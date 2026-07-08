
local FestivalActMakeMoonCakeNode = class("FestivalActMakeMoonCakeNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.moonCakeDay.FestivalActMakeMoonCakeNode_ui"



function FestivalActMakeMoonCakeNode:ctor(actId, ccb_ui)
   CCLoadSprite:call("loadDynamicResourceByName", "makeMoonCake_face")
   
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId

	self.controller = require("game.FestivalActivities.moonCakeDay.FestivalActMakeMoonCakeCtr").getInstance()
    self:initBase()
    
	
end

function FestivalActMakeMoonCakeNode:create(actId, ccb_ui)
	local node = FestivalActMakeMoonCakeNode.new(actId,ccb_ui)
	if node:initNode() then return node end
end

function FestivalActMakeMoonCakeNode:initNode( )
	return true
end

function FestivalActMakeMoonCakeNode:initBase()

    --self.ui.m_listTableView:setDelegate()
    --self.ui.m_listTableView:registerScriptHandler(function(tab, cell) self:tableCellTouched1(tab, cell) end, cc.TABLECELL_TOUCHED)
    self.controller:reqData()

    ---创建道具  
    for i = 1, #self.controller.items do
        self["m_item"..i] = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell").create()
        self.ui.m_itemlayer:addChild(self["m_item"..i])
        local width = self["m_item"..i]:getContentSize().width
        self["m_item"..i]:setPosition(cc.p(  width * (i-1),0))
        
    end
    self:registerTouch()
  
end
function FestivalActMakeMoonCakeNode:refreshUI()  
  
   self.ui:setTableViewDataSource("m_tableView",self.controller.moonCakeData)
   local offest = self.ui.m_tableView:getContentOffset()
   local x =  math.min(self.ui.m_tableView:getViewSize().width  - 195 * self.controller.curDay  ,0) 

   self.ui.m_tableView:setContentOffset(cc.p(x,offest.y))
   local rewardData = {}
   for i=1,#self.controller.items do
       local data = {}
       data.itemId = self.controller.items[i]
       local info = ToolController:call("getToolInfoForLua",tonumber(data.itemId))            
       data.num =  info == nil and 0 or info:call("getCNT")
       data.quiz = 1
       table.insert(rewardData,data)
       self["m_item"..i]:refreshCell(data)

   end
   --self.ui:setTableViewDataSource("m_listTableView", rewardData)
   --self.ui.m_listTableView:setScale(1.1)

   if self.controller.isRed then
    self.controller.isRed = false
     local dict = CCDictionary:create()
     dict:setObject(CCString:create(self.activityId), "activityId")
     CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict) 
   end
end

function FestivalActMakeMoonCakeNode:registerTouch( ... )
    -- body
       local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
          self:onTouchEnded(x, y)
        end
     end
    
     self.ui.m_itemlayer:registerScriptTouchHandler(touchHandle)
     self.ui.m_itemlayer:setTouchEnabled(true)
     self.ui.m_itemlayer:setSwallowsTouches(false)
  
  end

  function FestivalActMakeMoonCakeNode:onTouchBegan( x,y )
   
      if  self.ui.m_itemlayer:isVisible(true) and touchInside(self.ui.m_itemlayer, x, y) then
        return true
      end   
    
     return false
  end
  
  function FestivalActMakeMoonCakeNode:onTouchEnded( x,y )
   
    for i,v in ipairs( self.controller.items) do
      if  touchInside( self["m_item"..i], x, y) then        
         local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.controller.items[i])
         PopupViewController:call("addPopupView", view)
      end
    end
  end


function FestivalActMakeMoonCakeNode:onEnter()
	registerScriptObserver(self, self.refreshUI, "FestivalActMakeMoonCake_refresh")
end

function FestivalActMakeMoonCakeNode:onExit()
	unregisterScriptObserver(self, "FestivalActMakeMoonCake_refresh")
	
   if self.controller.isRed then
     self.controller.isRed = false
     local dict = CCDictionary:create()
     dict:setObject(CCString:create(self.activityId), "activityId")
     CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
     end
	
end
-- 点击信息
function FestivalActMakeMoonCakeNode:onClickTradeHall()
   	 
    local view = Drequire("game.FestivalActivities.moonCakeDay.FestivalActTradeHallView"):create()
	PopupViewController:addPopupInView(view)

	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_CLOSE")
	
end




function FestivalActMakeMoonCakeNode:onClickDetailBtn()
	 
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("670359"))
	PopupViewController:addPopupView(view)
end

return FestivalActMakeMoonCakeNode