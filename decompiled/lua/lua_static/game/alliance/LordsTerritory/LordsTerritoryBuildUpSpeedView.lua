-- 建筑重装升级中界面
local LordsTerritoryBuildUpSpeedView = class("LordsTerritoryBuildUpSpeedView",
    function()
        return PopupBaseView:create()
    end
)
LordsTerritoryBuildUpSpeedView.__index = LordsTerritoryBuildUpSpeedView

function LordsTerritoryBuildUpSpeedView:create(params)
    local view = LordsTerritoryBuildUpSpeedView.new()
    Drequire("game.alliance.LordsTerritory.LordsTerritoryBuildUpSpeedView_ui"):create(view)
    if view:initView(params) then
        return view
    else
        return nil
    end
end

function LordsTerritoryBuildUpSpeedView:initView(params)
    local function TouchEvent(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true)
    
    self.ltCtrl = require("game.alliance.LordsTerritory.LordsTerritoryController").getInstance()
    self.m_data = params
    self:setView()
    return true
end

function LordsTerritoryBuildUpSpeedView:setView()
    local sficon = CCLoadSprite:call("getSF", self.m_data.icon .. ".png")
	if sficon then
		self.ui.m_sprIcon:setSpriteFrame(sficon)
    end
    self.ui.m_lblSkill:setString(getLang(self.m_data.des_text))
    local titleString = string.format("%sLv%s", getLang(self.m_data.name), self.m_data.level)
    self.ui.m_titleLabel:setString(titleString)
	if self.m_data.next_level == "-1" then -- 达到最高等级
        self.ui.m_progressNode2:setVisible(false)
        self.ui.m_lblLvMax:setVisible(true)
        self.ui.m_lblLvMax:setString(getLang("624543"))
        self.ui.m_progressTimeNode:setVisible(false)
	end
    
    local nowEffectNum = self.ltCtrl:getEffectNumByLevel(self.m_data.lvpropadd, tonumber(self.m_data.level))
    local nextEffectNum = self.ltCtrl:getEffectNumByLevel(self.m_data.lvpropadd, tonumber(self.m_data.next_level))
    if self.m_data.show == "0" then
        nowEffectNum = nowEffectNum .. "%"
        nextEffectNum = nextEffectNum .. "%"
    end
    self.ui.m_lblNowProcess:setString(string.format("%s:%s", getLang("105455"), nowEffectNum))
    self.ui.m_lblNextProcess:setString(string.format("%s:%s", getLang("105456"), nextEffectNum))
    
    local maxLevel = self.ltCtrl:getMaxLevel(self.m_data.lvpower)
    self.ui.m_spLvProcess:setScaleX(math.max(0, math.min(1, tonumber(self.m_data.level)/maxLevel)))
    self.ui.m_lblLvProcess:setString(string.format("%s/%d", self.m_data.level, maxLevel))
    local addPower = self.ltCtrl:getPerLevelUpAddPower(self.m_data.lvpower, tonumber(self.m_data.next_level))
    local addPowerStr = "<s 18><c b8ac84ff>" .. getLang("624542") .. ":<c fa965dff>" .. addPower
    self:setAddPowerTxt(addPowerStr, self.ui.m_lblPower1)
    self.m_endTime = tonumber(self.m_data.completeTime) or 0
end

function LordsTerritoryBuildUpSpeedView:setAddPowerTxt(str, lbl)
    local text = IFHyperlinkText:call("create",str,cc.size(400,0),false,false)
	text:setAnchorPoint(cc.p(0, 0.5))
	text:setPosition(lbl:getPosition())
	self.ui.m_nodeSkill:addChild(text)
end

function LordsTerritoryBuildUpSpeedView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end

function LordsTerritoryBuildUpSpeedView:onTouchMoved(x, y)
end

function LordsTerritoryBuildUpSpeedView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchLayer, x, y) and not self.onTouch then
        self:onCloseButtonClick()
    end
end

function LordsTerritoryBuildUpSpeedView:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function LordsTerritoryBuildUpSpeedView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function LordsTerritoryBuildUpSpeedView:update(dt)
	if self.m_endTime and self.m_endTime > 0 then
        local now = WorldController:call("getInstance"):call("getTime")
        local totalTime = tonumber(self.m_data.needMills)
        local leftTime = self.m_endTime - now 
        local passTime = totalTime - leftTime
		self.ui.m_progressTime:setScaleX(math.max(0, math.min(1, passTime/totalTime)))
		if leftTime <= 0 then
			self:onCloseButtonClick()
        else
            self.ui.m_lblUpTime:setString(CC_SECTOA(tonumber(leftTime)/1000))
		end
	end
end

function LordsTerritoryBuildUpSpeedView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return LordsTerritoryBuildUpSpeedView
