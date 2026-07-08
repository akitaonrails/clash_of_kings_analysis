local SBFEnterIcon = class("SBFEnterIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

local ccWhite = cc.c3b(255,255,255)
local ccOrange = cc.c3b(255,150,0)
local ccGreen = cc.c3b(93,207,0)

local sbfCtrl = require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance()

function SBFEnterIcon.create(nodeSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "HeroAwake_face")
    local view = SBFEnterIcon.new(nodeSize) 
    if view:initView(nodeSize, contentSize) then  
        return view
    end

    return false
end

function SBFEnterIcon:initView(nodeSize, contentSize)  
    self:setContentSize(nodeSize)
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    bg:setZOrder(-1000)

    --头像
    local icon =  SBFCampCtrl.getInstance():getStateViewEnterSprName()..".png"
    self.m_icon = getSafeSprite(icon, icon)
    self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    self.m_icon:setScale(0.8)
    self:addChild(self.m_icon)
    self.m_icon:setZOrder(-999)

    --文字背景
    self.m_labelBg = CCLoadSprite:createSprite("frame_02png.png")
    self.m_labelBg:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_labelBg:setScale(0.5)
    self.m_labelBg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 30)
    self:addChild(self.m_labelBg)

    --文字
    --self.m_label = cc.Label:createWithSystemFont(getLang("52661001"), "Helvetica", 16, cc.size(0.0,0))
    --self.m_label:setColor(ccWhite)
    --self.m_label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 30)

	local labelName = cc.Marquee:createEasy(getLang("52661001"), {x=0, y=0, width=70, height=25}, 16, 8)
    labelName:setPosition(ccp(nodeSize.width*0.5, nodeSize.height*0.5 - 30))
    labelName:setAnchorPoint(ccp(0.5, 0.5))
    self:addChild(labelName, 2)
    utils.attachBgToLabel(labelName)

    self:addChild(bg)
    --self:addChild(self.m_label)

    self.sceneId = SceneController:call("getCurrentSceneId")
    self:updateView()
    
    return true
end


function SBFEnterIcon:onEnter()
    registerScriptObserver(self, self.updateView, "MsgHeroTrialAwakenChallengeStart")
    registerScriptObserver(self, self.updateView, "sky_refresh_state")
end

function SBFEnterIcon:onExit()
    unregisterScriptObserver(self, "MsgHeroTrialAwakenChallengeStart")
    unregisterScriptObserver(self, "sky_refresh_state")
end

function SBFEnterIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
    self:updateView()
end

function SBFEnterIcon:updateView()
    if self.sceneId == SCENE_ID_WORLD then
       -- local left = math.max(0, sbfCtrl.generalAwakeChallengeMaxNum - sbfCtrl.generalAwakeChallengeNum)
       -- self.m_label:setString(string.format("%d/%d", left, sbfCtrl.generalAwakeChallengeMaxNum))
        self:setVisible(true)
    else
        self:setVisible(false)
    end
    if SBFCampCtrl.getInstance().m_curMainFSM == SkyMainStageType.SKYMAIN_END then
        self:setVisible(false)
    end
end

function SBFEnterIcon:touchEvent()
    --LogController:postEventLog("HeroAwake", {tag = "LeftIconToHeroChallenge",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
    sbfCtrl:openMainView()
end

return SBFEnterIcon
