local superClass = require("game.CommonPopup.UiCompoentIcon")
local LeaveBattleIcon = class("LeaveBattleIcon",superClass)

function LeaveBattleIcon.create(iconSize, contentSize)
    local view = LeaveBattleIcon.new()
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function LeaveBattleIcon:ctor()
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
end

function LeaveBattleIcon:initView(iconSize, contentSize)
    self.m_iconSize = iconSize
    self:setContentSize(iconSize)
    self:setVisible(true)
    registerNodeEventHandler(self)
    self:refreshUI()
    return true
end

function LeaveBattleIcon:onEnterFrame(dt)

end

function LeaveBattleIcon:onEnter()
    -- self:onEnterFrame(0)
    -- local function update(dt) self:onEnterFrame(dt) end
    -- self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
end

function LeaveBattleIcon:onExit()
    -- self:getScheduler():unscheduleScriptEntry(self.entry)
end

function LeaveBattleIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
    bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)

    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
    
    local icon = CCLoadSprite:createSprite("wcb_leave.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(icon)

    local label = cc.Label:createWithSystemFont(getLang("140061"), "Helvetica", 16, cc.size(0.0,0))
    label:setColor(cc.c3b(255, 255, 255))
    label:setPosition(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5 - 30)
    self:addChild(label)

    utils.attachBgToLabel(label)
        
    self:setVisible(true)
end

function LeaveBattleIcon:touchEvent()
    local function confirm() self.ctrl:leaveBattle() end
    local cdTime = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldCraft", "k2")
    YesNoDialog:call("showYesNoFun", getLang("45000757", cdTime), cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
end

function LeaveBattleIcon:onSceneChanged(sceneId)
    if sceneId == SCENE_ID_WORLD then
        self:setVisible(true)
    else
        self:setVisible(false)
    end
end

return LeaveBattleIcon