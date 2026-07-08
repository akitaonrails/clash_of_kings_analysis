
----------------
--传奇之路活动界面 界面
----------------
local LegendaryRoadNode = class("LegendaryRoadNode", cc.Node)

local default_ccb_ui = "game.WelfareIntegrate.LegendaryRoad.LegendaryRoadNode_ui"



function LegendaryRoadNode:create(actId,viewSize)

	local node = LegendaryRoadNode.new(actId,viewSize)
	if node:initNode() then return node end
end

function LegendaryRoadNode:ctor(actId,viewSize)
    --CCLoadSprite:call("loadDynamicResourceByName", "scoreProgress_face")
--	ccb_ui = ccb_ui or default_ccb_ui
	self.actObj = ActivityController:call("getInstance"):call("getActObj", tostring(actId))
    if self.actObj  then
        self.actObj:loadActivityRes()       
    end

    Drequire(default_ccb_ui):create(self,0,viewSize)

	self.actId = actId

	self.controller = require("game.WelfareIntegrate.LegendaryRoad.LegendaryRoadController").getInstance()
	self.controller:reqData(self.actId)
	self:initBase()
	
end



function LegendaryRoadNode:create(actId, ccb_ui)
	local node = LegendaryRoadNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function LegendaryRoadNode:initNode( )
	return true
end

function LegendaryRoadNode:initBase()
	

	local headName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId,"para5")
	Dprint("headName = ",headName)
    local bgName  = (headName  and headName ~= "")  and resourceName.."_bg.png" or "LegendaryRoad_bg.png"
	local bgSF =  CCLoadSprite:call("getSF", "LegendaryRoad_bg.png")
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
    

   -- Dprint("self.actId  = ",self.actId)
	

	local title = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para1")
	self.ui.m_lbProTitle:setString(getLang(title))
	
	self.desc  = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"help")
    self.ui.m_btn1:setVisible(self.desc ~= "")

	self.festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
end

function LegendaryRoadNode:refreshUI(ref)   
	local param = dictToLuaTable(ref)
	if not param or param.activityId ~= self.actId then
		return
	end

    local data = self.controller:getData(self.actId)
   
	if data and #data > 0 then 
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data)
		if view then
			self.ui.m_nodeProgress:removeAllChildren()
			self.ui.m_nodeProgress:addChild(view)
			view:scrollToFirstCanRewardNode()
		end
	end

   self.ui.m_lbMyScore:setString(getLang("681722",data.killNum))
   if  self.ui.m_lbPro then
	   self.ui.m_lbPro:setString(data.curPro.."/"..data.maxPro)
   end
   
   local startTime, endTime = self.festivalCtl:getActivityStartAndEndTime(self.actId)
   if not self.v_scheduleId and endTime > getTimeStamp() then
		self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
		self:updateTime()
    end
end


function LegendaryRoadNode:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function LegendaryRoadNode:updateTime(dt)
 
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
		self.ui.m_lbTime:setString(getLang('41576279', CC_SECTOA(self.m_leftTime)))
	end
	if self.m_leftTime <= 0 then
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
	end
end

function LegendaryRoadNode:onEnter()
	registerScriptObserver(self, self.refreshUI, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function LegendaryRoadNode:onExit()
	unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	self:closeSchedule()
end

function LegendaryRoadNode:onClickGo()
	
	Dprint("asdasda")
	local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para2")
	--local para2 = "57473"
	ActivityController.getInstance():openActUI(para2)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_CLOSE")	
end


function LegendaryRoadNode:onClickDetailBtn( ... )
	
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.desc))
	PopupViewController:addPopupView(view)
	
end

function LegendaryRoadNode:onClickBtnDesc( ... )
    -- body
    local para3 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para3")
    --para3 = "681023;681661;activity_score_process;57513"
    local desc = string.split(para3,";")
    if next(desc) == nil or #desc < 3 then return end
    local view = Drequire("game.WelfareIntegrate.godGift.GodGiftHelpRuleView"):create({title = desc[1],desc = desc[2],xmlName = desc[3],actId = desc[4]})
    PopupViewController:addPopupView(view)
end
return LegendaryRoadNode
