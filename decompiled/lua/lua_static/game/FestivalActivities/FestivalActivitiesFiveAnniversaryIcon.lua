local FestivalActivitiesCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()

local FestivalActivitiesFiveAnniversaryIcon = class("FestivalActivitiesFiveAnniversaryIcon",
	function() return cc.Node:create() end
)

function FestivalActivitiesFiveAnniversaryIcon.create(nodeSize, contentSize)
	local view = FestivalActivitiesFiveAnniversaryIcon.new()
	CCLoadSprite:call("loadDynamicResourceByName", "FifthAnniversary_face")
	if view:initView(nodeSize, contentSize) then
		return view
	end
	return false
end

function FestivalActivitiesFiveAnniversaryIcon:initView(nodeSize, contentSize)
	self:setContentSize(nodeSize)

	local icon = CCLoadSprite:createSprite("five_anniversary_icon.png")
	icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
	self:addChild(icon)

	self:refresh()

	local tip = cc.Node:create()
	local red = CCLoadSprite:call("createSprite", "unlock_tipPt.png")
	local cntLabel = cc.Label:createWithSystemFont("", "Helvetica", 15, cc.size(0.0,0))
	red:setScale(1.3)
	tip:addChild(red)
	tip:addChild(cntLabel)
	cntLabel:setPositionY(3)
	tip:setVisible(false)
	tip:setPosition(cc.p(nodeSize.width*0.8, nodeSize.width*0.8))
	self:addChild(tip)
	self.m_redTip = tip
	self.cntLabel = cntLabel
	self:updateRedTip()

	local function delayUpdateRedTip(dt) 
		self:updateRedTip()
	end
	self.m_entryId = self:getScheduler():scheduleScriptFunc(delayUpdateRedTip, 5, false)

	return true
end

function FestivalActivitiesFiveAnniversaryIcon:onEnter()
	local function callback() self:refresh() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.activity.init")
	registerScriptObserver(self, self.updateRedTip, "FestivalActivitiesOnlineReward_refresh")
end

function FestivalActivitiesFiveAnniversaryIcon:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.activity.init")
	unregisterScriptObserver(self, "FestivalActivitiesOnlineReward_refresh")
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
end

function FestivalActivitiesFiveAnniversaryIcon:refresh()
	local festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
	if festivalCtl:isFestivalOpenById("30437614") then
		self:setVisible(true)

		--周年庆请求作用号
		if CCCommonUtilsForLua:isFunOpenByKey("5year_blessing") then
			if festivalCtl:isFestivalActivityOpenById("30437614", "57412") then
				require("game.FestivalActivities.FestivalActivitiesFiveAnniversaryBlessController").getInstance():reqData("57412")
			end
		end
	else
		self:setVisible(false)
	end
end

function FestivalActivitiesFiveAnniversaryIcon:updateRedTip()
	if self.m_redTip == nil then 
		return 
	end
	local totalCnt = 0
	local festivalCtl = require("game.FestivalActivities.FestivalActivitiesOnlineRewardController").getInstance()
	totalCnt = festivalCtl:getRedDotNum()
	self.cntLabel:setString(totalCnt)
	self.m_redTip:setVisible(totalCnt > 0)
end

function FestivalActivitiesFiveAnniversaryIcon:touchEvent()

	festivalId = "30437614" --五周年庆活动配置ID固定死
    if festivalId ~= "" then
        -- 数据统计
        require("game.FestivalActivities.FestivalActivitiesHelper").openFestivalView(festivalId)
        -- TODO
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
    end
end

return FestivalActivitiesFiveAnniversaryIcon
