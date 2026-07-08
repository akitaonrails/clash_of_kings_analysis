local superClass = require("game.CommonPopup.UiCompoentIcon")
local SBFERankIcon = class("SBFERankIcon",superClass)

function SBFERankIcon.create(iconSize, contentSize)
    local view = SBFERankIcon.new()
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function SBFERankIcon:ctor()

end

function SBFERankIcon:initView(iconSize, contentSize)
    self.m_iconSize = iconSize
    self:setContentSize(iconSize)
    self:setVisible(false)

    -- self.t_name = cc.LabelTTF:create("", "Helvetica", 18)
    -- self.t_name:setPosition(ccp(iconSize.width / 2,  2))
    -- self.t_name:setAnchorPoint(ccp(0.5, 0) )
    -- self:addChild(self.t_name, 2)
    -- utils.attachBgToLabel(self.t_name)
    registerNodeEventHandler(self)

    self:refreshUI()
    return true
end

function SBFERankIcon:onEnterFrame(dt)
    
end

function SBFERankIcon:onEnter()
    self:onEnterFrame(0)
    local function update(dt) self:onEnterFrame(dt) end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
end

function SBFERankIcon:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function SBFERankIcon:getMgrIns(  )
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = SBFEController.getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function SBFERankIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
    bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)

    CCLoadSprite:call("loadDynamicResourceByName", "commercial_face")

    local icon = CCLoadSprite:createSprite("icon_camel_rank.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(icon)
    self:setVisible(true)
end

function SBFERankIcon:touchEvent()
    self:getMgrIns():showRankView()
end

function SBFERankIcon:onSceneChanged(sceneId)
    if sceneId == SCENE_ID_WORLD then
        self:setVisible(false)
    else
        self:setVisible(true)
    end
end

function SBFERankIcon:onCleanup(  )

end

return SBFERankIcon