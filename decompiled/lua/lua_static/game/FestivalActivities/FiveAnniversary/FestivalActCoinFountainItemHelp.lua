local FestivalActCoinFountainItemHelp = class("FestivalActCoinFountainItemHelp", Drequire("game.CommonPopup.ItemGetMethodView"))



function FestivalActCoinFountainItemHelp:create(itemID)
	      dump(itemID,"itemID-------")
	
	local view = FestivalActCoinFountainItemHelp.new()
	if view then 
		self.itemID = itemID
		view:initView(itemID)
		view:initNode()
		return view 
	end
end


function FestivalActCoinFountainItemHelp:initNode( )
 --DIAOYONG
   --self.super.initView(self)
  local node = cc.Node:create()
  self:addChild(node)
  node:setPosition(cc.p(self:getContentSize().width/2,0))
   
   -- self.helpNode =  Drequire("game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainItemHelp_ui"):create(nod)
   -- self.helpNode:setPositionY(0)
   

 
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    local scale = CCCommonUtilsForLua:isIosAndroidPad()  == true and 2.4 or 1.0
    ccbiURL = "ccbi/FestivalActCoinFountainItemHelp.ccbi"
   
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self, nil, cc.size(600,200))
    if nodeccb == nil then
        MyPrint("CivFortressRobMailPopupView loadccb error")
        return false
    end

    nodeccb:setPositionX(-nodeccb:getContentSize().width/2)
  
    self.m_bottomNode:addChild(nodeccb)
    self.m_lbHelp:setPositionY(2)
    self.m_lbHelp:setString(getLang("110226"))
 
    	
   self.controller = require("game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainCtr").getInstance()
	self.m_tips3:setString(getLang("110228", self.controller.helpLeftTime/60))

   local lastReqHelpTime = cc.UserDefault:getInstance():getIntegerForKey("FestivalActCoinFountainItemHelp", 0)
   
   local difTime = getWorldTime() - lastReqHelpTime 
    self.leftTime = 0
    if lastReqHelpTime > 0 and  difTime < self.controller.helpLeftTime then
    	self.leftTime = self.controller.helpLeftTime - difTime
        self.m_btnHelp:setEnabled(false)
    	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onUpdateTime(dt)
	       end, 1, false))
         self:onUpdateTime(0)
    end


	return true
end


function FestivalActCoinFountainItemHelp:onClickHelp( ... )

	
  ---没有联盟提示  没有联盟

  local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
  if not playerInfo:call("isInAlliance") then
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))
    PopupViewController:call("removeAllPopupView")
    LuaController:call("openJoinAllianceView")
    return
  end
    self.m_btnHelp:setEnabled(false)

    self.controller:reqSendHelp(self.controller.actId,tostring(self.itemID))
    
    ---打点

	--倒计时开始
     self.leftTime = self.controller.helpLeftTime
     cc.UserDefault:getInstance():setIntegerForKey("FestivalActCoinFountainItemHelp",getWorldTime())

     self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onUpdateTime(dt)
	       end, 1, false))
     self:onUpdateTime(0)
end 

function FestivalActCoinFountainItemHelp:onUpdateTime(dt)
	if   self.leftTime > 0 then
		 self.leftTime =  self.leftTime - dt
		 self.m_lbHelp:setPositionY(15)
		 self.m_labelTime:setString(CC_SECTOA(self.leftTime))
	else
		 self:getScheduler():unscheduleScriptEntry(self.entry)
         self.entry = nil
          self.m_labelTime:setString("")
          self.m_btnHelp:setEnabled(true)
          self.m_lbHelp:setPositionY(2)
	end
end


function FestivalActCoinFountainItemHelp:onEnter( )

	
   
end



function FestivalActCoinFountainItemHelp:onExit( )

	 if self.entry then
      self:getScheduler():unscheduleScriptEntry(self.entry)
      self.entry = nil
    end
   
end




return FestivalActCoinFountainItemHelp