local OldPlayerGiftView = class("OldPlayerGiftView", cc.Layer)



function OldPlayerGiftView:ctor() 

	  CCLoadSprite:call("loadDynamicResourceByName", "king_return_face1")
	  Drequire("game.activity.toNewServer.oldPlayerGift.OldPlayerGiftView_ui"):create(self, 0)	
     self.controller =  require("game.activity.toNewServer.oldPlayerGift.OldPlayerGiftCtr").getInstance()
  
	
end

function OldPlayerGiftView:create()

	local node = OldPlayerGiftView.new()
	if node:initNode() then return node end
end

function OldPlayerGiftView:initNode( )	
	
    
      self.controller:reqData() 
      local curLanguage = LocalController:call("getLanguageFileName")
     local isChina = curLanguage == "zh_CN" or  curLanguage == "zh_TW"
     
     self.ui.m_sprCH:setVisible(isChina)
     self.ui.m_sprEN:setVisible(not isChina) 
   
      if CCCommonUtilsForLua:isIosAndroidPad()  then
      	  self:setScale(1)
      end
	return true
end


function OldPlayerGiftView:refreshUI( )
--- 背景图
 dump(self.controller.rewardArr,"self.controller.rewardArr")
  self.ui:setTableViewDataSource("m_listTableView",  self.controller.rewardArr)
 Dprint("OldPlayerGiftView----",self.controller.isGetReward,not self.controller.isGetReward)
  self.ui.m_btnGetReward:setEnabled( self.controller.isGetReward == 0)
 
   self.ui.m_lbMoney:setString(self.controller.money)

end
function OldPlayerGiftView:updateTime(dt)
	Dprint("leftTime---",leftTime)
	 local leftTime = ToNewServerController.getInstance().chooseEndTime -  getWorldTime() /1000
	 if  leftTime > 0 then
	 		self.ui.m_lbLeftTime:setString(CC_SECTOA(leftTime))
	 else
	 	self.ui.m_nodeTime:setVisible(false)
	 	if self.entry  then
	  	    self:getScheduler():unscheduleScriptEntry(self.entry)
         self.entry = nil
	  end  
	 end


end

function OldPlayerGiftView:onClickBtnGetRewad( ... )
   self.ui.m_btnGetReward:setEnabled(false)
   self.controller:reqRewardData()  
  end

function OldPlayerGiftView:getRewardDataBack()
   self.controller:refreshRewardData()
   self:refreshUI()
end


function OldPlayerGiftView:onEnter( )
	
   self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:updateTime(dt)
	end, 1, false))
   
    self:updateTime(0)
    registerScriptObserver(self, self.refreshUI, "OldPlayerGiftView_refresh")
    registerScriptObserver(self,self.getRewardDataBack,"MSG_GET_MULTY_REWARD_DETAIL_BACK")	
  
end

function OldPlayerGiftView:onExit( )
       unregisterScriptObserver(self,"MSG_GET_MULTY_REWARD_DETAIL_BACK") 
	  unregisterScriptObserver(self, "OldPlayerGiftView_refresh")
	 
	  if self.entry  then
	  	    self:getScheduler():unscheduleScriptEntry(self.entry)
         self.entry = nil
	  end  
end




return OldPlayerGiftView