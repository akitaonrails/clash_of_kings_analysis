local ActivityPowerAddIcon = class("ActivityPowerAddIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))
local ActivityPowerAddCtl = require("game.activity.ActivityPowerAdd.ActivityPowerAddCtl").getInstance()
MSG_UPDATE_TIP_COUNT_MAIN = "integrate_cell_refresh_tip_count_in_main_view"

function ActivityPowerAddIcon.create(iconSize, contentSize)
	local view = ActivityPowerAddIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function ActivityPowerAddIcon:initView(iconSize, contentSize)
	self:registerEvents()
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(true)
	self:initUI()
	return true
end

function ActivityPowerAddIcon:onEnter()
	if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime() end, 1, false)
end

function ActivityPowerAddIcon:onExit()
	if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, MSG_UPDATE_TIP_COUNT_MAIN)
end

function ActivityPowerAddIcon:initUI()
	local iconSize = self:getContentSize()
	local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(iconSize.width*0.5, iconSize.height*0.5)
	self:addChild(bg)

	CCLoadSprite:call("loadDynamicResourceByName", "57762_face") 
	local icon = CCLoadSprite:createSprite("icon_powerAdd_94.png")
    local sf =  CCLoadSprite:call("getSF", "icon_powerAdd_94.png")
    if not sf then
        CCLoadSprite:call("doResourceByCommonIndex", 500, true)
        icon = CCLoadSprite:createSprite("Ativity_iconLogo_1.png")
    end
	icon:setPosition(iconSize.width * 0.5, iconSize.height * 0.5)
	icon:setScale(0.8)
	self:addChild(icon)

	local offsetY = -13;
	local tip = cc.Node:create()
	local red = CCLoadSprite:call("createSprite", "unlock_tipPt.png")
	local cntLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
	red:setScale(1.3)
	tip:addChild(red)
	tip:addChild(cntLabel)
	cntLabel:setPositionY(3)
	tip:setVisible(false)
	tip:setPosition(cc.p(iconSize.width*0.8, iconSize.width*0.8 + offsetY))
	self:addChild(tip)
	self.m_redTip = tip
	self.cntLabel = cntLabel
	self:refreshRed()
end

function ActivityPowerAddIcon:touchEvent()
	SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
	local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create({firstViewKey = "ActivityPowerAddCtl"})
	if view then
    	PopupViewController:addPopupInView(view)
	end
end

function ActivityPowerAddIcon:registerEvents()
	-- dump("WelfareIntegrateIcon:registerEvents+++")
	local function updateRedTipCnt(ref)
		self:refreshRed()
	end
	local handler = self:registerHandler(updateRedTipCnt)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_UPDATE_TIP_COUNT_MAIN)
end

function ActivityPowerAddIcon:onSceneChanged(sceneId)
	self:checkVisible()
end

function ActivityPowerAddIcon:checkVisible()
	local isVisible = ActivityPowerAddCtl:checkOpen()
	self:setVisible(isVisible)
	self:refreshRed()
end

function ActivityPowerAddIcon:updateTime()
	local nowtime = getTimeStamp()
    if not (nowtime > ActivityPowerAddCtl.beginTime and nowtime < ActivityPowerAddCtl.endTime) then --不在个人的活动时间不显示
		ActivityPowerAddCtl:tryDestroyIcon()
    end
end

function ActivityPowerAddIcon:refreshRed(data)
	local redNum = ActivityPowerAddCtl:getTipsCount()
	local isShow = redNum > 0 and true or false
	if self.m_redTip then
		self.m_redTip:setVisible(isShow)
		self.cntLabel:setString(tostring(redNum))
	end
end

return ActivityPowerAddIcon