local HeroAwakenTrialEnterIcon = class("HeroAwakenTrialEnterIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

local ccWhite = cc.c3b(155,150,146)
local ccOrange = cc.c3b(255,150,0)
local ccGreen = cc.c3b(93,207,0)

local hatCtrl = require("game.hero.Awaken.Trial.HeroAwakenTrialController").getInstance()

function HeroAwakenTrialEnterIcon.create(nodeSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "HeroAwake_face")
    local view = HeroAwakenTrialEnterIcon.new(nodeSize) 
    if view:initView(nodeSize, contentSize) then  
        return view
    end

    return false
end

function HeroAwakenTrialEnterIcon:initView(nodeSize, contentSize)  
    self:setContentSize(nodeSize)
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    bg:setZOrder(-1000)

    --头像
    self.m_icon = getSafeSprite("HAT_enter_icon.png", "ek_war_entrance.png")
    self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    self.m_icon:setScale(0.6)
    self:addChild(self.m_icon)
    self.m_icon:setZOrder(-999)

    --文字背景
    self.m_labelBg = CCLoadSprite:createSprite("frame_02png.png")
    self.m_labelBg:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_labelBg:setScale(0.5)
    self.m_labelBg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 30)
    self:addChild(self.m_labelBg)

    --文字
    self.m_label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
    self.m_label:setColor(ccWhite)
    self.m_label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 30)

    self:addChild(bg)
    self:addChild(self.m_label)

    self.sceneId = SceneController:call("getCurrentSceneId")
    self:updateView()

    return true
end

function HeroAwakenTrialEnterIcon:onEnter()
    registerScriptObserver(self, self.updateView, "MsgHeroTrialAwakenChallengeStart")
end

function HeroAwakenTrialEnterIcon:onExit()
    unregisterScriptObserver(self, "MsgHeroTrialAwakenChallengeStart")
end

function HeroAwakenTrialEnterIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
    self:updateView()
end

function HeroAwakenTrialEnterIcon:updateView()
    if self.sceneId == SCENE_ID_WORLD then
        local left = math.max(0, hatCtrl.generalAwakeChallengeMaxNum - hatCtrl.generalAwakeChallengeNum)
        self.m_label:setString(string.format("%d/%d", left, hatCtrl.generalAwakeChallengeMaxNum))
        self:setVisible(true)
    else
        self:setVisible(false)
    end
end

function HeroAwakenTrialEnterIcon:touchEvent()
    LogController:postEventLog("HeroAwake", {tag = "LeftIconToHeroChallenge",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
    hatCtrl:openMainView()
end

return HeroAwakenTrialEnterIcon
