--[[ 
    决战暗影岛:退出图标
    @author: Awen
 ]]
local NA_ExitIcon = class("NA_ExitIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))
local NA_Controller = require("game.NightArena.NA_Controller").getInstance()

function NA_ExitIcon.create(nodeSize, contentSize)
    local view = NA_ExitIcon.new(nodeSize)
    if view:initView(nodeSize, contentSize) then
        return view
    end

    return false
end

function NA_ExitIcon:initView(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    local halfWidth = nodeSize.width*0.5
    local halfHeight = nodeSize.height*0.5
    --背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(halfWidth, halfHeight)
    bg:setScale(0.8)
    self:addChild(bg)

    --图标
    local icon = getSafeSprite("ek_war_entrance.png", "dragonBattleBtn.png")
    icon:setPosition(halfWidth, halfHeight + 10)
    icon:setScale(0.6)
    self:addChild(icon)

    --文字背景
    self.m_labelBg = CCLoadSprite:createSprite("frame_02png.png")
    self.m_labelBg:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_labelBg:setScale(0.5)
    self.m_labelBg:setPosition(halfWidth, halfHeight - 40)
    self:addChild(self.m_labelBg)

    --文字
    self.m_label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
    self.m_label:setColor(cc.c3b(155,150,146))
    self.m_label:setPosition(halfWidth, halfHeight - 40)
    self:addChild(self.m_label)

    self.sceneId = SceneController:call("getCurrentSceneId")
    self:updateView()

    return true
end

function NA_ExitIcon:onEnter()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:intervalTimer(1, function()
        self:refreshTimeCounter()
    end)
end

function NA_ExitIcon:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function NA_ExitIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
    self:updateView()
end

function NA_ExitIcon:updateView()
    self:setVisible(false)
    if self.sceneId == SCENE_ID_WORLD then
        self:refreshTimeCounter()
    end
end

function NA_ExitIcon:refreshTimeCounter()
    if self.sceneId == SCENE_ID_WORLD then
        self:setVisible(true)
        local now = WorldController:call("getInstance"):call("getTime") / 1000
        if nil == NA_Controller.EndTime or now > NA_Controller.EndTime then
            self.m_labelBg:setVisible(false)
            self.m_label:setVisible(false)
        else
            if self.m_label:isVisible() == false then
                self.m_labelBg:setVisible(true)
                self.m_label:setVisible(true)
            end
            self.m_label:setString(format_time(NA_Controller.EndTime - now))
            self.m_label:setColor(cc.c3b(255,150,0))
        end
    else
        self:setVisible(false)
    end
end

function NA_ExitIcon:touchEvent()
    local view = Drequire("game.NightArena.NA_ExitView").create()
    PopupViewController:addPopupView(view)
end

return NA_ExitIcon