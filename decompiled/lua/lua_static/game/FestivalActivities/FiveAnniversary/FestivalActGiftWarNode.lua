local FestivalActGiftWarNode = class("FestivalActGiftWarNode", cc.Node)



function FestivalActGiftWarNode:ctor(actId, ccb_ui, viewSize)
	--CCLoadSprite:call("loadDynamicResourceByName","giftWar_face")
	CCLoadSprite:call("loadDynamicResourceByName","giftWar_cat_face")
	ccb_ui = ccb_ui or "game.FestivalActivities.FiveAnniversary.FestivalActGiftWarNode_ui"
	Drequire(ccb_ui):create(self, 0, viewSize)
	self.actId = actId
	self.controller = require("game.FestivalActivities.FiveAnniversary.FestivalActGiftWarNodeCtr").getInstance()
end

function FestivalActGiftWarNode:create(actId, ccb_ui)
	local node = FestivalActGiftWarNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActGiftWarNode:initNode( )

   	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	self.randomDialogs = splitString(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc"), "|")
	self:changeBg()
	--CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("4249506"))
	self.ui.m_nodeFrame:setVisible(false)
	self.m_speakNode = self.ui.m_speakNode2
		self.m_dialogNode = self.ui.m_dialogNode2
		self.ui.m_speakNode1:setVisible(false)
    self.controller:reqData("57423")

    self.ui.m_lbBtn:setString(getLang("106228"))

    self.leftTime = 0
    self.cdLeftTime = 0
	local descTitle = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para4")
	if descTitle then
		self.ui.m_lb2:setVisible(true)
		self.ui.m_lb2:setString(getLang(descTitle))
	else
		self.ui.m_lb2:setVisible(false)
	end
	return true
end



function FestivalActGiftWarNode:changeBg()
	
	if self.bgPic and self.bgPic ~= "" then
		self.ui.m_bgNode:removeAllChildren()
		local bg = nil
        if CCLoadSprite:call("getSF", self.bgPic .. ".png") then 
        	bg = CCLoadSprite:createSprite(self.bgPic .. ".png")
        elseif CCLoadSprite:call("getSF", self.bgPic) then

        	bg = CCLoadSprite:createSprite(self.bgPic)
        else
        	bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
        	bg:setScale(0.85)
        end		
		self.ui.m_bgNode:addChild(bg)
	end
end

--切分页显示出来的回调
function FestivalActGiftWarNode:showFunc()
	-- body
	self:showRandomDialog()
end

function FestivalActGiftWarNode:onCDUpdateTime(dt )
	 self.cdLeftTime =  self.cdLeftTime - dt
	 if self.cdLeftTime >0 then
	 	  self.ui.m_lbBtn:setString(CC_SECTOA(self.cdLeftTime))
	 else
         self.cdLeftTime = 0
          self:getScheduler():unscheduleScriptEntry(self.entry2)
         self.entry2 = nil
          self.ui.m_lbBtn:setString(getLang("106228"))
          self.ui.m_GoBtn:setEnabled(true)
	 end
end

function FestivalActGiftWarNode:onUpdateTime(dt)
	
	 self.leftTime =  self.leftTime - dt
	if   self.leftTime > 0 then
		
		local text = #self.controller.dialogTbl > 0  and  self.controller.dialogTbl[1] or  "650339"
		 self.ui.m_lbTime:setString(getLang(text,CC_SECTOA(self.leftTime)))
		 
	else
		 self.leftTime = 0
		 self:getScheduler():unscheduleScriptEntry(self.entry1)
         self.entry1 = nil

          self.ui.m_lbTime:setString("")
          self.controller:reqData("57423")

	end
end


function FestivalActGiftWarNode:onEnter( )
	self:showRandomDialog()
	self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:showRandomDialog(dt) end, 60, false)


	
	
	registerScriptObserver(self, self.refreshUI, "MSG_GET_REWARD_DETAIL_BACK")
	registerScriptObserver(self, self.refreshUI, "FestivalActGiftWarNodeCtr_refresh")

	
end



function FestivalActGiftWarNode:onExit( )
	self:getScheduler():unscheduleScriptEntry(self.entry)


	 if self.entry1 then
      self:getScheduler():unscheduleScriptEntry(self.entry1)
      self.entry1 = nil
    end

     if self.entry2 then
      self:getScheduler():unscheduleScriptEntry(self.entry2)
      self.entry2 = nil
    end
	
	unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, "FestivalActGiftWarNodeCtr_refresh")
end

function FestivalActGiftWarNode:showRandomDialog()
	if self.randomDialogs then
		local dialogNum = table.getn(self.randomDialogs)
		local random = math.random(1, dialogNum)
		local randomDialog = self.randomDialogs[random]

		self.m_speakNode:setScale(0.0)
		self.m_dialogNode:removeAllChildren()

		local scrollView = cc.ScrollView:create()
	    local viewSize = self.m_dialogNode:getContentSize()
	    scrollView:setViewSize(viewSize)
	    scrollView:setPosition(cc.p(0,0))
	    scrollView:setScale(1.0)
	    scrollView:ignoreAnchorPointForPosition(true)
	    scrollView:setDirection(1)
	    scrollView:setClippingToBounds(true)
	    scrollView:setBounceable(true)

	    self.m_dialogNode:addChild(scrollView)

	    local msgLabel = cc.Label:createWithSystemFont(getLang(randomDialog), "Helvetica", 16, cc.size(viewSize.width,0)) 
	    msgLabel:setColor(cc.c3b(255, 255, 255))
	    msgLabel:setAnchorPoint(cc.p(0, 0))
	    scrollView:addChild(msgLabel)
	    local msgHeight = msgLabel:getContentSize().height
	    if msgHeight <= viewSize.height then
	        scrollView:setTouchEnabled(false)
	    end
	    scrollView:setContentSize(CCSize(viewSize.width,msgHeight))
	    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight))

		local scaleTo = cc.ScaleTo:create(0.4, 1)
		self.m_speakNode:stopAllActions()
		self.m_speakNode:runAction(scaleTo)
		local text = #self.controller.dialogTbl > 0  and  self.controller.dialogTbl[2] or  "650340"
		self.ui.m_lb1:setString(getLang(text))
		
	end
end

function FestivalActGiftWarNode:refreshUI()

   --奖励
   local rewardId = self.controller.rewardId
  
	local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
	local rewardData = arrayToLuaTable(reward)
	if #rewardData > 0 then
		
		self.ui:setTableViewDataSource("m_listTableView", rewardData)
	else
		
		GlobalData:call("requestRewardData", rewardId)
	end
	--默认隐藏


	 self.ui.m_lb1:setVisible(self.controller.leftGiftCount > 0)
	 self.ui.m_lbGiftCount:setVisible(self.controller.leftGiftCount > 0)
	 local text = #self.controller.dialogTbl > 0  and  self.controller.dialogTbl[3] or  "650341"
	 self.ui.m_lbGiftCount:setString(getLang(text,self.controller.leftGiftCount))
	 self.ui.m_lbTime:setVisible(self.controller.leftGiftCount == 0)
	 if self.controller.leftGiftCount == 0 then
	 	--显示倒计时

	 	self.leftTime = self.controller.giftRefreshTime -  getTimeStamp()
	 	
	 	self.ui.m_GoBtn:setEnabled(false)

	 	 if self.entry1 then
            self:getScheduler():unscheduleScriptEntry(self.entry1)
            self.entry1 = nil
         end
         if self.leftTime > 0 then
   
	 	    self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		    self:onUpdateTime(dt)
	          end, 1, false))
            self:onUpdateTime(0)
	     end

	 else
	 	if self.controller.codeTime >0 then
	 		self.cdLeftTime = self.controller.codeTime
	 		self.ui.m_GoBtn:setEnabled(false)

            

	 		 if self.entry2 then
               self:getScheduler():unscheduleScriptEntry(self.entry2)
               self.entry2 = nil
             end
	         if self.cdLeftTime > 0 then
	   
		 	    self.entry2 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
			    self:onCDUpdateTime(dt)
		          end, 1, false))
	            self:onCDUpdateTime(0)
		     end
	 	end
         


	 	
	 end


     
	 
    
	
	
end

function FestivalActGiftWarNode:onClickDetailBtn( ... )
	local text = #self.controller.dialogTbl > 0  and  self.controller.dialogTbl[7] or  "670001"
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(text))
	PopupViewController:addPopupView(view)
end



function FestivalActGiftWarNode:onClickGo()
	---前往 礼物地点
	self.controller:reqGo("57423")
	  
end

return FestivalActGiftWarNode