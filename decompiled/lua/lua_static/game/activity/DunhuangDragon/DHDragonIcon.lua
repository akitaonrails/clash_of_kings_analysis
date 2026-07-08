-- @Author: yanwei
-- @Date: 2022-09-02 17:03:15
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-09-02 17:03:15
-- 敦煌龙icon
local superClass = Drequire("game.UIComponent.CommonTouchScaleNode")
local DHDragonIcon = class('DHDragonIcon', superClass)
function DHDragonIcon.create( iconSize, contentSize )
	local node = DHDragonIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function DHDragonIcon:initView( iconSize, contentSize )
	registerNodeEventHandler(self)
    iconSize = cc.size(90, 90)
	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
	local pos = cc.p(iconSize.width * 0.5, iconSize.height * 0.5)
	CCLoadSprite:call("loadDynamicResourceByName", "DunHuangBoss_face")
	local bgSpr = CCLoadSprite:call("createSprite", "new_iconBg.png")
    bgSpr:setScale(0.8)
	self:addChild(bgSpr)
	bgSpr:setPosition(pos)

	local iconPic = "dunhuangdragon_icon.png"
    local sf = CCLoadSprite:call("getSF",iconPic)
    if sf == nil then
		iconPic = "ativity_icon_beiyong.png"
	end
	local iconSpr = CCLoadSprite:call("createSprite", iconPic)
	CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, iconSize.width, true)
	iconSpr:setPosition(pos)
	self:addChild(iconSpr)

	self.m_lbTime = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0, 0))
    if self.m_lbTime then
        self.m_lbTime:setColor(cc.c3b(255, 195, 90))
        self.m_lbTime:setPosition(cc.p(iconSize.width * 0.5, 5))
        self:addChild(self.m_lbTime)
        self:initEndTime()
    end
    return true
end

function DHDragonIcon:initEndTime()
    -- 倒计时
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
    self.m_entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function DHDragonIcon:updateTime()
    -- 刷新时间
    local flag, leftTime = ActivityController.getInstance():isActivityOpenWithTime('57690')
	if not flag then
		if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
		return
	end
    if leftTime>=0 then -- 进行中
        leftTime = math.max(leftTime, 0)
        self.m_lbTime:setString(CC_SECTOA(leftTime))
    else
        -- refresh
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
    end
end

function DHDragonIcon:touchEvent( ... )
	--boss位置
	local control = DHDragonController:getInstance()
	-- local stage = control:getServerConfigData('stage') or '1'
	-- LogController:postEventLog(LOG_TUTORIAL_CLICK, {stage = stage})
    control:openView()
end

function DHDragonIcon:onSceneChanged(sceneId)
	self.sceneId = sceneId
	self:setVisible(sceneId == SCENE_ID_WORLD)
end

function DHDragonIcon:onExit()
	if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end


return DHDragonIcon
