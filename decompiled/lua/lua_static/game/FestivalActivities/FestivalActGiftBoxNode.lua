-------------------
--天降礼盒活动 界面逻辑
-------------------

local FestivalActGiftBoxNode = class("FestivalActGiftBoxNode", cc.Node)



function FestivalActGiftBoxNode:ctor(actId, ccb_ui)
	CCLoadSprite:call("loadDynamicResourceByName","giftBox_face")
	ccb_ui = ccb_ui or "game.FestivalActivities.FestivalActGiftBoxNode_ui"
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self.controller = require("game.FestivalActivities.FestivalActGiftBoxCtr").getInstance()
end

function FestivalActGiftBoxNode:create(actId, ccb_ui)
	local node = FestivalActGiftBoxNode.new(actId, shareId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActGiftBoxNode:initNode( )

   	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	self.ui.m_listTableView:setScale(1.1)	
	self:changeBg()
    self.controller:reqData(self.actId)
    self:getRewardBack()
	return true
end
function FestivalActGiftBoxNode:changeBg()
	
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
function FestivalActGiftBoxNode:onUpdateTime(dt)
	
	local leftTime = self.controller.endTime - getTimeStamp() 
	if  leftTime > 0 then
		local text = ""
		if self.controller.state == 1 then
			text = #self.controller.dialogTbl > 0  and  self.controller.dialogTbl[2] or  "670700"
		elseif self.controller.state == 2 then
			text = #self.controller.dialogTbl > 0  and  self.controller.dialogTbl[1] or  "670699"
		end		
		self.ui.m_lbTime:setString(getLang(text,CC_SECTOA(leftTime)))		
	else		
		 self:getScheduler():unscheduleScriptEntry(self.entry)
         self.entry = nil
          self.ui.m_lbTime:setString("")
          self.controller:reqData(self.actId)
	end
end

function FestivalActGiftBoxNode:refreshUI()  
	--默认隐藏
	self.ui.m_lbLeftCount:setString(getLang(#self.controller.dialogTbl > 0 and self.controller.dialogTbl[3] or "670701",self.controller.todayLeftCount))
	self.ui.m_lbTime:setVisible(self.controller.state > 0)	 
	
	 if self.controller.endTime > getTimeStamp() then
	 	--显示倒计时
	 	 if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
         end   
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onUpdateTime(dt)
			end, 1, false))
		self:onUpdateTime(0)
	end 
end
function FestivalActGiftBoxNode:getRewardBack( ... )
	-- body
	local rewardId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para4")
	local para5 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para5")
	para5 = para5 == "" and 0 or tonumber(para5)
	
	local rwdData = GlobalData:call("getCachedRewardData",rewardId)
    rwdData = arrayToLuaTable(rwdData)  
    
    local rewardData = {}
    if rwdData and next(rwdData) ~= nil and #rwdData > 0 then

    	for i,v in ipairs(rwdData) do
    		local data = {}
    		data.quiz = 1
            data.itemId = v.value.id
            data.type = 0
            data.num =   v.value.num
            if i <= para5 then
            	data.showParticle = 1
            end
            table.insert(rewardData,data)
    	end
       self.ui:setTableViewDataSource("m_listTableView", rewardData)
    else
       GlobalData:call("requestRewardData", rewardId)
    end 


end
function FestivalActGiftBoxNode:onClickDetailBtn( ... )
	local text = #self.controller.dialogTbl > 0  and  self.controller.dialogTbl[4] or  "670698"
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(text))
	PopupViewController:addPopupView(view)
end



function FestivalActGiftBoxNode:onClickGo()
	---前往 礼物地点	
	CCCommonUtilsForLua.jumpToTarget(11,self.controller.point)
    self.controller:popMapGiftBoxUnderPopView(self.controller.point)
end
function FestivalActGiftBoxNode:onEnter( )
    registerScriptObserver(self, self.refreshUI, "FestivalActGiftBoxCtr_refresh")	
	registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")	
end
function FestivalActGiftBoxNode:onExit( )
	 if self.entry then
      self:getScheduler():unscheduleScriptEntry(self.entry)
      self.entry = nil
    end  
    unregisterScriptObserver(self, "FestivalActGiftBoxCtr_refresh")
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

return FestivalActGiftBoxNode