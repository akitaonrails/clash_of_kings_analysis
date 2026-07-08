local TreasureMapActView = class("TreasureMapActView", function()
    return PopupBaseView:create() 
end)

TreasureMapActView.__index = TreasureMapActView

function TreasureMapActView:ctor()
   
    CCLoadSprite:call("loadDynamicResourceByName", "TreasureMap_face")
    Drequire("game.FestivalActivities.TreasureMap.TreasureMapActView_ui"):create(self, 1)
   self.controller = require("game.FestivalActivities.TreasureMap.TreasureMapActCtr").getInstance()

    self.fillterData = 
    {
      localStr = "TreasureMapActView_fillter",
      msg = "TreasureMapActView_fillter_refresh",
      okFunc = function ( ... )
         self.selectView = nil
         self:refreshUI(1)
      end
   }
   
end

function TreasureMapActView:create()
	local node = TreasureMapActView.new()
	if node:initNode() then return node end
end

function TreasureMapActView:initNode( )	
   if FunOpenController:isUnlock("fun_nightMarket", true) == false then
		return false
	end

  --self.ui.m_titleTxt:setString(getLang("670016"))
   self.controller:reqData()
   
    self.curTag = 1
      self.ui.m_btnTrade:setEnabled(true)
    self.ui.m_btnManager:setEnabled(false)
   -- self:refreshUI(1)
   
	return true
end

function TreasureMapActView:refreshUI(tag )
    if tag < 1 and tag >2 then return end
   
    self.ui.m_nodeManager:setVisible(tag == 1)
    self.ui.m_nodeTrade:setVisible(tag == 2)


    if tag == 1 then
     
       --self.ui.m_btnUse:setEnabled(  tonumber(self.controller.curSelectItemId)  > 0)
       self.ui.m_nodeUse:setVisible(true)
       self.ui.m_nodeGo:setVisible(false)
       local tableData = self.controller:getFillterMapIds(self.controller.ownedMapIds,self.fillterData.localStr);
       self.ui:setTableViewDataSource("m_tbTreasure",  tableData)
       self.ui.m_lbTip3:setString(getLang("670077")..self.controller.leftUseTimes)
       --self.ui.m_lbTip3:setString(getLang("",self.controller.leftGetTime))
       local enabled = (#tableData >0);
      -- self.ui.m_btnRewards:setEnabled(enabled);

       if self.entry1 then
          self:getScheduler():unscheduleScriptEntry(self.entry1)
          self.entry1 = nil
         end
     -- dump(self.controller.leftGetTime,"self.controller.leftGetTime----")
      if self.controller.leftGetTime > getTimeStamp() then 
         self.ui.m_nodeUse:setVisible(false)
         self.ui.m_nodeGo:setVisible(true)
         self.leftTime = self.controller.leftGetTime - getTimeStamp()
              
         self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
         self:onUpdateTime(dt)
             end, 1, false))
              self:onUpdateTime(0)
      end

    elseif tag == 2 then
       self.ui:setTableViewDataSource("m_tbTrade",  self.controller.tradeData)
       self.ui.m_lbTipe4:setString(getLang("670083")..self.controller.leftTradeTimes)

       if self.entry2 then
          self:getScheduler():unscheduleScriptEntry(self.entry2)
          self.entry2 = nil
         end
         self.leftTradeTime = self.controller.leftRefreshTradeTime - getTimeStamp()
       if self.leftTradeTime > 0 then
             self.entry2 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
             self:onUpdateTimeTrade(dt)
             end, 1, false))
             self:onUpdateTimeTrade(0)

       end
    end
   
    
   
end

function TreasureMapActView:onUpdateTime(dt)
   self.leftTime =  self.leftTime - dt
  if   self.leftTime > 0 then 
     
     self.ui.m_lbTip2:setString(getLang("670079")..CC_SECTOA(self.leftTime))

    
    
     
  else
     self.leftTime = 0
     self:getScheduler():unscheduleScriptEntry(self.entry1)
         self.entry1 = nil

          --self.ui.m_lbTip2:setString("00:00")         
          --self.ui.m_btnGo:setEnabled(false)

          self.ui.m_nodeUse:setVisible(true)
          self.ui.m_nodeGo:setVisible(false)

  end
end

function TreasureMapActView:onUpdateTimeTrade( dt )
    self.leftTradeTime =  self.leftTradeTime - dt
  if  self.leftTradeTime > 0 then
    
     
      self.ui.m_lbTipe5:setString(getLang("670463")..CC_SECTOA(self.leftTradeTime)) 
    
     
  else
     self.leftTradeTime = 0
     self:getScheduler():unscheduleScriptEntry(self.entry2)
     self.controller:reqTradeHall()
     self.entry2 = nil
     
     self.ui.m_lbTipe5:setString(getLang("670463").."00:00")         
    

  end
      
end



function TreasureMapActView:onClickManager( ... )
    self.curTag = 1
    self.ui.m_btnTrade:setEnabled(true)
    self.ui.m_btnManager:setEnabled(false)
    self:refreshUI(1)
   
end


function TreasureMapActView:onClickTradeHall( ... )
  self.curTag = 2
  self.ui.m_btnTrade:setEnabled(false)
  self.ui.m_btnManager:setEnabled(true)
  --self:refreshUI(2)

  if  self.selectView  then
      self.selectView:removeFromParent()
       self.selectView = nil
  end

   self.controller:reqTradeHall()
end

function TreasureMapActView:onClickUseMap()
    if tonumber(self.controller.curSelectItemId) ==0 then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("670484"))
      return

    end

    if self.controller.leftUseTimes <= 0 then
       CCCommonUtilsForLua:call("flyHint", "", "", getLang("670077")..":"..self.controller.leftUseTimes)
       return
    end

     local function confirmFunc( ) 

        --dump(self.controller.curSelectItemId,"onClickUseMap--")
        self.controller:reqUseMap(self.controller.curSelectItemId)
        --self.ui.m_nodeGo:setVisible(true)
        --self.ui.m_nodeUse:setVisible(false)
    end
    local text = getLang("670081")
    local func = cc.CallFunc:create(confirmFunc)
   
   YesNoDialog:show(text, confirmFunc)

  
end
function TreasureMapActView:onClickGo()

  --跳转答题图
  if  self.controller.point > 0 then

      CCCommonUtilsForLua.jumpToTarget(11, self.controller.point)

  end
  
end

function TreasureMapActView:onClickSendTrade()

  -- if  self.controller.leftTradeTimes <= 0 then
  --     return
  -- end
    
    local function coinTrade()
       --YesNoDialog:call("closeSelf")
      local view = Drequire("game.FestivalActivities.TreasureMap.TreasureMapActStartTradeView"):create(2)
      PopupViewController:call("addPopupView", view)
    end

    local function mapTrade()
       --YesNoDialog:call("closeSelf")
        local view = Drequire("game.FestivalActivities.TreasureMap.TreasureMapActStartTradeView"):create(1)
      PopupViewController:call("addPopupView", view)
    end
     local text = getLang("670083")..": "..self.controller.leftTradeTimes.."\n"..getLang("670085").."\n"..getLang("670086")
   
    YesNoDialog:call("showYesNoFun",text,cc.CallFunc:create(coinTrade),getLang("670070"), cc.CallFunc:create(mapTrade), getLang("670069"))
end


function TreasureMapActView:onClickSelect( ... )
    
      if not self.selectView then
          self.selectView = Drequire("game.FestivalActivities.TreasureMap.TreasureMapActSelectLayer"):create( self.fillterData)
        self:addChild( self.selectView )
      end
end

--点击查看奖励
function TreasureMapActView:onClickViewRewards( ... )
    local view = Drequire("game.FestivalActivities.TreasureMap.TreasureMapActRewardView"):create()
    if view then
       PopupViewController:addPopupInView(view)
    end
 
end
---夜市教学面板
function TreasureMapActView:onClickBtnInfo()
    local view =  Drequire("game.FestivalActivities.TreasureMap.TreasureMapActIntroduce"):create( "treasure_map_reward_ui")
    if view then
         PopupViewController:addPopupView(view)
    end
  
end

function TreasureMapActView:onEnter( )
 -- self:setTitleName(getLang("670063"))
  self.ui.m_labelTitle:setString(getLang("670063"))
  self.controller.curSelectItemId = 0
   self:refreshUI( self.curTag)
  
   local refresh =function (  )
     
      self:refreshUI( self.curTag)
   end
   registerScriptObserver(self, refresh, "TreasureMapAct_refresh") 
   
  
end

function TreasureMapActView:onExit( )
  
   if self.controller.isNeedPostHuntTreasure  then
      ---寻宝热潮活动  交易后同步小红点信息
      require("game.FestivalActivities.FestivalActivitiesMonsterController").getInstance():reqUIData("57532")
      self.controller.isNeedPostHuntTreasure = false
   end
   
    unregisterScriptObserver(self, "TreasureMapAct_refresh")
      if self.entry1 then
      self:getScheduler():unscheduleScriptEntry(self.entry1)
      self.entry1 = nil
     end
       if self.entry2 then
      self:getScheduler():unscheduleScriptEntry(self.entry2)
      self.entry2 = nil
     end
  
end



return TreasureMapActView
