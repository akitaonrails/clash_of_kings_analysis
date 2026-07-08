local superClass = require("game.CommonPopup.UiCompoentIcon")
local UISciManIcon = class("UISciManIcon",superClass)

function UISciManIcon.create(iconSize, contentSize)
    local view = UISciManIcon.new()
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function UISciManIcon:ctor()
	
end

function UISciManIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	registerNodeEventHandler(self)
	self:refreshUI()
	return true
end

function UISciManIcon:onEnterFrame()
    local curTime = getWorldTime()
    local protectTime = ActivityController:call("getInstance"):getProperty("ckfProtectTime")

    local remain = protectTime - curTime
    if remain > 0 then
        self.t_name:setString(format_time(remain))
    else
        self:getMgrIns():tryDestroySciManIcon()
    end
end

function UISciManIcon:onEnter()
	self:onEnterFrame(0)
	local function update(dt) self:onEnterFrame(dt) end
	self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
end

function UISciManIcon:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function UISciManIcon:getMgrIns( )
	if not self.m_mgrIns then
	    self.m_mgrIns = require("game.worldCraft.battle.WorldCraftController").getInstance()
	end
	return self.m_mgrIns
end

function UISciManIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)

    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
	
	local icon = CCLoadSprite:createSprite("alliance_dail_quest_r.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
	self:addChild(icon)
	
	self.t_name = cc.LabelTTF:create("", "Helvetica", 16)
    self.t_name:setPosition(ccp(self.m_iconSize.width / 2,  2))
    self.t_name:setAnchorPoint(ccp(0.5, 0) )
	self:addChild(self.t_name, 2)
    utils.attachBgToLabel(self.t_name)
	
	self:setVisible(true)
end

function UISciManIcon:touchEvent()
    local appView = Drequire("game.worldCraft.science.AppointView"):create()
    PopupViewController:addPopupView(appView)
end

function UISciManIcon:onSceneChanged(sceneId)
	if sceneId == SCENE_ID_WORLD then
		self:setVisible(true)
	else
		self:setVisible(false)
	end
end

return UISciManIcon