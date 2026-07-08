local NationalWarActEnterIcon = class("NationalWarActEnterIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

local ccWhite = cc.c3b(155,150,146)
local ccOrange = cc.c3b(255,150,0)
local ccGreen = cc.c3b(93,207,0)

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

function NationalWarActEnterIcon.create(nodeSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_2_face")
    local view = NationalWarActEnterIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function NationalWarActEnterIcon:initView(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    bg:setZOrder(-1000)

    --头像
    self.m_icon = getSafeSprite("ek_war_entrance.png", "dragonBattleBtn.png")
    self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 + 10)
    self.m_icon:setScale(0.6)
    self:addChild(self.m_icon)
    self.m_icon:setZOrder(-999)

    --文字背景
    self.m_labelBg = CCLoadSprite:createSprite("frame_02png.png")
    self.m_labelBg:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_labelBg:setScale(0.5)
    self.m_labelBg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 40)
    self:addChild(self.m_labelBg)

    --文字
    self.m_label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
    self.m_label:setColor(ccWhite)
    self.m_label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 40)

    self:addChild(bg)
    self:addChild(self.m_label)

    -- self:setVisible(false)
    self.m_maxCount = 20
    self.m_nowCount = 20
    self.sceneId = SceneController:call("getCurrentSceneId")
    self:updateView()

    return true
end

function NationalWarActEnterIcon:onEnter()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:intervalTimer(1, function()
        self:refreshTimeCounter()
    end)
end

function NationalWarActEnterIcon:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function NationalWarActEnterIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
    self:updateView()
end

function NationalWarActEnterIcon:updateView()
    self:setVisible(false)
    if self.sceneId == SCENE_ID_WORLD then
        self:refreshTimeCounter()
    end
end
function NationalWarActEnterIcon:refreshTimeCounter()
    if self.sceneId == SCENE_ID_WORLD then
        local now = WorldController:call("getInstance"):call("getTime") / 1000
        local startTime = nwCtl:getStateTime(1) / 1000
        local endTime = nwCtl:getStateTime(2) / 1000
        if now > endTime or now < startTime then
            if nwCtl:isInNationalServerMap() then
                self:setVisible(true)
                self.m_labelBg:setVisible(false)
                self.m_label:setVisible(false)
            end
        else
            self:setVisible(true)
            if not self.m_label:isVisible() then
                self.m_labelBg:setVisible(true)
                self.m_label:setVisible(true)
            end
            local str = format_time(endTime - now)
            self.m_label:setString(str)
            self.m_label:setColor(ccOrange)
        end

        if now - endTime < 4 and now - endTime > 2 then
            nwCtl:reqWarStateInfo()
        end
    else
        self:setVisible(false)
    end
end

function NationalWarActEnterIcon:touchEvent()
    local view = Drequire("game.NationalWar.NationalWarMainView"):create()
	if view then
		PopupViewController:addPopupInView(view)
	end
end

return NationalWarActEnterIcon
