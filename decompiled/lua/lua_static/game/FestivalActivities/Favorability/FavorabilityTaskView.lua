local FavorabilityTaskView = class("FavorabilityTaskView", PopupBaseView)

local qStateType = {
    idle = 0, --未开始
    scout = 1, --侦查
    monster = 2, --野怪
    resource = 3, --采集
}

function FavorabilityTaskView:create(actId)
    local view = FavorabilityTaskView.new(actId)
    Drequire("game.FestivalActivities.Favorability.FavorabilityTaskView_ui"):create(view, 1)
    if view:initView() then return view end
end

function FavorabilityTaskView:ctor(actId)
    self.actId = actId
    self.state = -1
    self.ctrl = require("game.FestivalActivities.Favorability.FavorabilityController").getInstance()
end

function FavorabilityTaskView:initView()
    self.ui.m_npcName:setString(getLang("650161"))

    self:initDialog()

    self.taskDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3")
    self.taskRespDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para4")
    local randomDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
    -- Dprint("self.taskDialog, self.taskRespDialog, randomDialog", self.taskDialog, self.taskRespDialog, randomDialog)
    local solt = splitString(randomDialog, "|")
    if #solt > 0 then
        local random = math.random(1, #solt)
        local msg = solt[random]
        self.msgLabel:setString(getLang(msg))
        self:adaptMsg()
    end

    self.ctrl:reqTaskData(self.actId)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_nextBtn, getLang("confirm"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("650158"))

    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.ui.m_gotoNode:setVisible(false)

    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("merchantNpc.png") 
	if frame then
		self.ui.m_pic:setSpriteFrame(frame)
    end

    return true
end

function FavorabilityTaskView:initDialog()
    self.ui.m_dialogNode:removeAllChildren()

	self.scrollView = cc.ScrollView:create()
    self.viewSize = self.ui.m_dialogNode:getContentSize()
    self.scrollView:setViewSize(self.viewSize)
    self.scrollView:setPosition(cc.p(0,0))
    self.scrollView:setScale(1.0)
    self.scrollView:ignoreAnchorPointForPosition(true)
    self.scrollView:setDirection(1)
    self.scrollView:setClippingToBounds(true)
    self.scrollView:setBounceable(true)

    self.ui.m_dialogNode:addChild(self.scrollView)

    self.msgLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(self.viewSize.width,0)) 
    self.msgLabel:setColor(cc.c3b(184, 172, 132))
    self.msgLabel:setAnchorPoint(cc.p(0, 0))
    self.scrollView:addChild(self.msgLabel)
end

function FavorabilityTaskView:adaptMsg()
    local msgHeight = self.msgLabel:getContentSize().height
    if msgHeight <= self.viewSize .height then
        self.scrollView:setTouchEnabled(false)
    else
        self.scrollView:setTouchEnabled(true)
    end
    self.scrollView:setContentSize(CCSize(self.viewSize .width, msgHeight))
    self.scrollView:setContentOffset(ccp(0, self.viewSize .height - msgHeight))
end

function FavorabilityTaskView:updateView()
    local data = self.ctrl:getData(self.actId)
    if data and data.taskData then
        local taskData = data.taskData
        self.state = taskData.state
        self.costType = taskData.costType
        self.costCount = taskData.costCount
        self.canGetTask = taskData.count < taskData.maxCount
        self.point = atoi(taskData.point)
        self.expireTime = taskData.expireTime
        if self.state ~= qStateType.idle then self:showGotoNode() end
    end
end

function FavorabilityTaskView:onEnter()
    local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateView()
		end
	end
	local handler = self:registerHandler(callback)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_TASKDATA")

    self:onEnterFrame(0)
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))
end

function FavorabilityTaskView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_TASKDATA")
end

function FavorabilityTaskView:onEnterFrame()
    if self.expireTime and self.expireTime > 0 then
        local remain = self.expireTime - getTimeStamp()
        if remain > 0 then
            self.ui.m_timeLabel:setString(getLang("650160", format_time(remain)))
        else
            self:call("closeSelf")
        end
    end
end

function FavorabilityTaskView:onClickNext()
    if self.nextClose == true then self:call("closeSelf") end
    if self.canGetTask == false then self:call("closeSelf") end

    if self.state == qStateType.idle and self.canGetTask then
        self:showTaskNode()
    else
        self:showGotoNode()
    end
end

function FavorabilityTaskView:showTaskNode() 
    -- self.ui.m_msgLabel:setString(getLang(self.taskDialog))
    self.msgLabel:setString(getLang(self.taskDialog))
    self:adaptMsg()
    self.ui.m_taskNode:setVisible(false)
    self.ui.m_costNode:setVisible(true)
    self.ui.m_gotoNode:setVisible(false)

    local iconPath = CCCommonUtilsForLua:call("getResourceIconByType", self.costType)
    local icon = CCLoadSprite:createSprite(iconPath)
    self.ui.m_iconNode:addChild(icon)
    self.ui.m_costNum:setString(CC_CMDITOA(self.costCount))
end

function FavorabilityTaskView:showGotoNode()
    local point = WorldController:call("getPointByIndex", self.point)
    local para = "(" .. tostring(point.x) .. ", " .. tostring(point.y) .. ")"
    -- self.ui.m_msgLabel:setString(getLang(self.taskRespDialog, para))
    self.msgLabel:setString(getLang(self.taskRespDialog, para))
    self:adaptMsg()
    self.ui.m_costNode:setVisible(false)
    self.ui.m_taskNode:setVisible(false)
    self.ui.m_gotoNode:setVisible(true)
end

function FavorabilityTaskView:onClickCost()
    if CCCommonUtilsForLua:call("isEnoughResourceByType", self.costType, self.costCount) then
        self.ctrl:startTask(self.actId)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100002"))
    end
end

function FavorabilityTaskView:onClickGoto()
    local point = WorldController:call("getPointByIndex", self.point)
    if SceneController:call("getCurrentSceneId") == 11 then
        WorldMapView:call("gotoTilePoint", point)
    else
        local posIndex = WorldController:call("getIndexByPoint", point)
        SceneController:call("gotoScene", 11, false, true, self.point)
    end
    PopupViewController:call("forceClearAll", true)
end

function FavorabilityTaskView:onTouchBegan(x, y)
    if not isTouchInsideVis(self.ui.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function FavorabilityTaskView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

return FavorabilityTaskView