local superClass = require("game.CommonPopup.UiCompoentIcon")
local UIBossIcon = class("UIBossIcon",superClass)

function UIBossIcon.create(iconSize, contentSize)
    local view = UIBossIcon.new()
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function UIBossIcon:ctor()
	
end

function UIBossIcon:tryParseData(data)
	self.bossId = data.bossId
	self.pointId = atoi(data.pointId)
	self:refreshUI()
end

function UIBossIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	registerNodeEventHandler(self)
	-- self:refreshUI()
	return true
end

function UIBossIcon:onEnterFrame(dt)
    local now = getTimeStamp()
    local endTime = self:getMgrIns():getEscapeTime(self.bossId)
    local remain = endTime - now
    if remain > 0 then
        self.t_name:setString(format_time(remain))
    else
        self:getMgrIns():tryDestroyBossIcon(self.bossId)
    end
end

function UIBossIcon:onEnter()
	self:onEnterFrame(0)
	local function update(dt) self:onEnterFrame(dt) end
	self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
end

function UIBossIcon:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function UIBossIcon:getMgrIns( )
	if not self.m_mgrIns then
	    self.m_mgrIns = require("game.worldCraft.battle.WorldCraftController").getInstance()
	end
	return self.m_mgrIns
end

function UIBossIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)
	
	CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")

	local path = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", self.bossId, "monster")
	local icon = CCLoadSprite:call("createSprite", path .. ".png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
	CCCommonUtilsForLua:setSpriteMaxSize(icon, 87)
	
	self:addChild(icon)
	
	self.t_name = cc.LabelTTF:create("", "Helvetica", 16)
    self.t_name:setPosition(ccp(self.m_iconSize.width / 2,  2))
    self.t_name:setAnchorPoint(ccp(0.5, 0) )
	self:addChild(self.t_name, 2)
    utils.attachBgToLabel(self.t_name)
	
	self:setVisible(true)
end

function UIBossIcon:touchEvent()
	if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
		local point = WorldController:call("getPointByIndex", self.pointId)
		WorldMapView:call("instance"):call("gotoTilePoint", point)
	else
		SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, self.pointId)
	end
end

function UIBossIcon:onSceneChanged(sceneId)
	if sceneId == SCENE_ID_WORLD then
		self:setVisible(true)
	else
		self:setVisible(false)
	end
end

return UIBossIcon