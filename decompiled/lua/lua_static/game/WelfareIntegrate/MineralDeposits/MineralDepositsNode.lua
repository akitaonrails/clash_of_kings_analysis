
----------------
--宝藏 界面
----------------
local MineralDepositsNode = class("MineralDepositsNode", cc.Node)

local default_ccb_ui = "game.WelfareIntegrate.MineralDeposits.MineralDepositsNode_ui"

function MineralDepositsNode:create(actId,viewSize)

	local node = MineralDepositsNode.new(actId,viewSize)
	if node:initNode() then return node end
end

function MineralDepositsNode:ctor(actId,viewSize)
   
--	ccb_ui = ccb_ui or default_ccb_ui
	self.actObj = ActivityController:call("getInstance"):call("getActObj", tostring(actId))
    if self.actObj  then
        self.actObj:loadActivityRes()       
    end

    Drequire(default_ccb_ui):create(self,0,viewSize)

	self.actId = actId
	self.controller = require("game.WelfareIntegrate.MineralDeposits.MineralDepositsController").getInstance()
	--self.controller:reqData(self.actId)
	self:initBase()
end



function MineralDepositsNode:create(actId, ccb_ui)
	local node = MineralDepositsNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function MineralDepositsNode:initNode( )
	return true
end

function MineralDepositsNode:initBase()

	local resourceName  = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId,"para1")
	resourceName  = (resourceName  and resourceName ~= "")  and resourceName or "DunhuangTreasures"
	self.headName = resourceName
    
	local bgSF =  CCLoadSprite:call("getSF", self.headName.."_bg.png")
	local bg = nil
	if  bgSF then		 
		bg = cc.Sprite:createWithSpriteFrame(bgSF)
		
	end
	if bg == nil then
		bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
	--	bg:setScale(0.6)
	end		

	bg:setAnchorPoint(cc.p(0.5,1))
	self.ui.m_bgNode:removeAllChildren()
	self.ui.m_bgNode:addChild(bg)
    
	for index = 1, 3 do		
		local bgSF =  CCLoadSprite:call("getSF", self.headName..index.."_Item.png")
		local bg = nil 
		if bgSF then
			-- body
			bg = cc.Sprite:createWithSpriteFrame(bgSF)
		end
		
		if bg then
			-- body
			self.ui['m_pNodeItem'..index]:addChild(bg)
		end
		
	end

	self.desc  = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"desc")
    self.ui.m_btnHelp:setVisible(self.desc ~= "")
	self.festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    


	local startTime, endTime = self.festivalCtl:getActivityStartAndEndTime(self.actId)

	if not self.v_scheduleId and endTime > getTimeStamp() then

		self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
		self:updateTime(dt)
    end
end

function MineralDepositsNode:refreshUI(ref)   

end


function MineralDepositsNode:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function MineralDepositsNode:updateTime(dt)
	
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
		self.ui.m_lbTime:setString(getLang('41576279', CC_SECTOA(self.m_leftTime)))
	end

	
	if self.m_leftTime <= 0 then
		if self.controller:checkOpen() then
			local now = getWorldTime()
			local startTime, endTime = self.festivalCtl:getActivityStartAndEndTime(self.actId)
			if startTime <= now and now < endTime then -- 进行中
				self.m_leftTime = endTime - now
				--self.ui.m_lbTime:setString(CC_SECTOA(self.m_leftTime))
			elseif startTime < endTime and endTime <= now then -- 已结束
				self.ui.m_lbTime:setString(getLang("4249604"))
				self:closeSchedule()
			else -- 未开始或者没有数据
				local langId = self.date or "4249603"
				self.ui.m_lbTime:setString(getLang(langId))
				self:closeSchedule()
			end
		else -- 未开启
			self.ui.m_lbTime:setString(getLang("4249603"))
			self:closeSchedule()
		end
	end

	
end

function MineralDepositsNode:onEnter()
	registerScriptObserver(self, self.refreshUI, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function MineralDepositsNode:onExit()
	unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	self:closeSchedule()
end

function MineralDepositsNode:onClickCollect()
	
	--处理跳转掉落ui
	local  itemId  = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para3")
	Dprint("itemId = ",itemId)
	itemId = (itemId and itemId ~= "") and itemId or "36003889"
    local view = nil 
	view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)

	PopupViewController:call("addPopupView", view)
end

function MineralDepositsNode:onClickUsed()
    

	LogController:postEventLog("DunhuangTreasuresActivities_onClickUsed", {TIME=getWorldTime(),ActId=self.actId})
	PopupViewController:call("removeAllPopupView")

	local  jumpID  = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para4")

	Dprint("jumpID = ",jumpID)
	jumpID = (jumpID and jumpID ~= "") and jumpID or "439000"
	CCCommonUtilsForLua.jumpToTarget(1, jumpID)
   
end


function MineralDepositsNode:onClickDetailBtn()
	
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.desc))
	PopupViewController:addPopupView(view)
	
end

return MineralDepositsNode
