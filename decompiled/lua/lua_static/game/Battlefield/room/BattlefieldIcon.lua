local superClass = require("game.CommonPopup.UiCompoentIcon")
local BattlefieldIcon = class("BattlefieldIcon",superClass)

function BattlefieldIcon.create(iconSize, contentSize)
    local view = BattlefieldIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function BattlefieldIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
    self:refreshUI()
    registerNodeEventHandler(self)

	return true
end

function BattlefieldIcon:tryParseData(data)
    self.hide = data.hide
    self.callback = data.callback
    
    if self.hide then
        self.bg:setVisible(false)
        self.icon:setVisible(false)
    end
end

function BattlefieldIcon:showComponent()
    self.bg:setVisible(true)
    self.icon:setVisible(true)

    self.bg:setOpacity(0)

    local fadeIn = cc.FadeIn:create(1)
    self.bg:runAction(fadeIn)
end

function BattlefieldIcon:onEnter()
    registerScriptObserver(self, self.showComponent, "msg.battlefield.iconShow")
end

function BattlefieldIcon:onExit()
    unregisterScriptObserver(self, "msg.battlefield.iconShow")
end

function BattlefieldIcon:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.Battlefield.room.RoomManager").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function BattlefieldIcon:refreshUI()
    self.bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	self.bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(self.bg)

    self.icon = CCLoadSprite:createSprite("icon_liansheng.png")
    self.icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(self.icon)

    CCLoadSprite:call("loadDynamicResourceByName", "BattlefieldRoom_face")    
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("icon_battlefield.png")
    if sf then self.icon:setSpriteFrame(sf) end

    CCCommonUtilsForLua:setSpriteMaxSize(self.icon, 60, true)

	self:setVisible(true)
end

function BattlefieldIcon:touchEvent()
	self:getMgrIns():showView()
end

function BattlefieldIcon:onSceneChanged(sceneId)
    if sceneId == SCENE_ID_WORLD then
        self:setVisible(false)
    else
        self:setVisible(true)
    end
end

function BattlefieldIcon:setPosition(pos)
    self:setPositionX(pos.x)
    self:setPositionY(pos.y)
    
    if self.hide then
        local x, y = self.icon:getPosition()
        local wp = self.icon:convertToWorldSpace(ccp(x, y))
        self.callback(wp.x, wp.y)
        self.hide = false
    end
end

-- function BattlefieldIcon:setPosition(x, y)
--     self:setPositionX(x)
--     self:setPositionY(y)
    
--     if self.hide then
--         local x1, y1 = self.icon:getPosition()
--         local wp = self.icon:convertToWorldSpace(ccp(x1, y1))
--         self.callback(wp.x, wp.y)
--         self.hide = false
--     end
-- end

return BattlefieldIcon