local SeaWarEliteIcon = class("SeaWarEliteIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

local ccWhite = cc.c3b(155,150,146)
local ccOrange = cc.c3b(255,150,0)
local ccGreen = cc.c3b(93,207,0)

local swCtrl = require("game.seaWar.SW_Controller").getInstance()

function SeaWarEliteIcon.create(nodeSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_2_face")
    local view = SeaWarEliteIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function SeaWarEliteIcon:initView(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    bg:setZOrder(-1000)
    
    --头像
    self.m_icon = getSafeSprite("crossThroneEnum5.png", "dragonBattleBtn.png")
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
    self.m_label = cc.Label:createWithSystemFont(getLang("80000060"), "Helvetica", 16, cc.size(0.0,0))
    self.m_label:setColor(ccOrange)
    self.m_label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 40)

    self:addChild(bg)
    self:addChild(self.m_label)

    self.m_maxCount = 20
    self.m_nowCount = 20
    self.sceneId = SceneController:call("getCurrentSceneId")
    self:updateView()

    return true
end


function SeaWarEliteIcon:onEnter()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:intervalTimer(1, function()
        self:refreshTimeCounter()
    end)
end

function SeaWarEliteIcon:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function SeaWarEliteIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
    self:updateView()
end

function SeaWarEliteIcon:updateView()
    self:setVisible(false)
    if self.sceneId == SCENE_ID_WORLD then
        self:refreshTimeCounter()
    end
end
function SeaWarEliteIcon:refreshTimeCounter()
    if self.sceneId == SCENE_ID_WORLD 
    and swCtrl:isInSpecialState("kvk_award") then
        self:setVisible(true)
    else
        self:setVisible(false)
    end
end

function SeaWarEliteIcon:touchEvent()
    if swCtrl:isInSpecialState("kvk_award") then
        local view = Drequire("game.seaWar.elite.SeaWarIslandEliteView"):create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000131"))
    end
end

return SeaWarEliteIcon
