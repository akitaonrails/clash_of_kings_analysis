local FestivalActTradeHallView = class("FestivalActTradeHallView", function()
    return PopupBaseView:create() 
end)

FestivalActTradeHallView.__index = FestivalActTradeHallView

function FestivalActTradeHallView:ctor()
   

    Drequire("game.FestivalActivities.moonCakeDay.FestivalActTradeHallView_ui"):create(self, 0)
   self.controller = require("game.FestivalActivities.moonCakeDay.FestivalActMakeMoonCakeCtr").getInstance()
end

function FestivalActTradeHallView:create()
	local node = FestivalActTradeHallView.new()
	if node:initNode() then return node end
end

function FestivalActTradeHallView:initNode( )	
  self.ui.m_titleTxt:setString(getLang("670016"))
   self.controller:reqTradeHall()
  

 
  self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
    self:requestData(dt)
         end, 10, false))
        

	return true
end

function FestivalActTradeHallView:refreshUI( )
    dump(self.controller.tradeData,"FestivalActTradeHallView-self.controller.tradeData--")
    local offest = self.ui.m_TableView:getContentOffset()
    self.ui:setTableViewDataSource("m_TableView",  self.controller.tradeData)
    if offest.y <= 0 then
       self.ui.m_TableView:setContentOffset(cc.p(offest.x,offest.y))
    end
   
    self.ui.m_tradeBtn:setEnabled(self.controller.tradeCD - getTimeStamp() <= 0)
    --self.ui.m_tradeBtn:setEnabled(not self.controller.isTrade)
    if self.controller.tradeCD - getTimeStamp() > 0 then
         if self.entry2 then
         self:getScheduler():unscheduleScriptEntry(self.entry2)
         self.entry2 = nil
         end
        

      
          self.entry2 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
         self:onUpdateTime(dt)
           end, 1, false))
          self:onUpdateTime(0)

    end

end
function FestivalActTradeHallView:onUpdateTime(dt) 
  -- body
  local time = self.controller.tradeCD - getTimeStamp() - dt
  if time > 0 then
           self.ui.m_lbTime:setString(CC_SECTOA( time))
  else
     self.ui.m_lbTime:setString("")
     self.ui.m_tradeBtn:setEnabled(true)
     self:getScheduler():unscheduleScriptEntry(self.entry2)
       self.entry2 = nil
  end


end





function FestivalActTradeHallView:onClickSendTrade( ... )
    local view = Drequire("game.FestivalActivities.moonCakeDay.FestivalActTradeView"):create()
    PopupViewController:addPopupView(view)
end

function FestivalActTradeHallView:onEnter( )
  self:setTitleName(getLang("670016"))

   registerScriptObserver(self, self.refreshUI, "FestivalActTradeHallView_refresh")
   
  
end
function FestivalActTradeHallView:requestData(dt)
  -- body
  self.controller:reqTradeHall()
end
function FestivalActTradeHallView:onCheckButtonClick()
    
    self.ui.m_selectSpr:setVisible(not self.ui.m_selectSpr:isVisible())
    self.controller.isTradeAll = self.ui.m_selectSpr:isVisible()
    self.controller:refreshTradeAllNum()
    self:refreshUI()

end

function FestivalActTradeHallView:onExit( )
    unregisterScriptObserver(self, "FestivalActTradeHallView_refresh")

    if self.entry1 then
      self:getScheduler():unscheduleScriptEntry(self.entry1)
      self.entry1 = nil
     end
    if self.entry2 then
      self:getScheduler():unscheduleScriptEntry(self.entry2)
      self.entry2 = nil
     end
  
end



return FestivalActTradeHallView