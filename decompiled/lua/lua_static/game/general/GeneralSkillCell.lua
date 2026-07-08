--@author: mm
--@date: 2016-12-22

--pre decl
-- local math = math
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local cc = cc
-- local isTouchInside = isTouchInside
-- local CC_CMDITOA = CC_CMDITOA 
-- local CC_ITOA = CC_ITOA
local CCCommonUtils = CCCommonUtilsForLua
-- local CCLoadSprite = CCLoadSprite
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local tonumber = tonumber
--local ParticleController = ParticleController
--local performWithDelay = performWithDelay
--local ToolController = ToolController
--local SoundController = SoundController

--const
local SKILL_RESET_EFFECT = "Skill_Reset_Effect"
local SAVE_SKILL_SUCCESS = "saveSkillSuccess"
local SAVE_SKILL_FAIL = "saveSkillFAIL"
local Music_Sfx_click_button = "ui_confirm"

--class
local GeneralSkillCell = class("GeneralSkillCell",
    function()
        return cc.LayerColor:create() --cc.c4b(255,0,0,255)
    end
)

--fields
GeneralSkillCell.m_picNode = nil --CCSafeObject<CCNode> 
GeneralSkillCell.m_lvLabel = nil --CCSafeObject<CCLabelIF> 
GeneralSkillCell.m_nameLabel = nil --CCSafeObject<CCLabelIF> 
GeneralSkillCell.m_touchLayer = nil --CCSafeObject<CCNode>
GeneralSkillCell.m_particleNode = nil --CCSafeObject<CCNode> 
GeneralSkillCell.m_skillItemBg = nil --CCSafeObject<CCSprite> 
GeneralSkillCell.m_lvNode = nil --CCSafeObject<CCNode> 
GeneralSkillCell.m_itemIcon = nil --CCSafeObject<CCNode> 
GeneralSkillCell.m_pNode = nil --CCNode* 
GeneralSkillCell.isOpened = false --bool 
GeneralSkillCell.isPlayingAni = false --bool 
GeneralSkillCell.m_isRequire = false --bool 
GeneralSkillCell.m_resetLv = 0 --int 
GeneralSkillCell.selectMapIdx = 0 --int 
GeneralSkillCell.m_startPoint = cc.p(0, 0) --CCPoint


--functions
function GeneralSkillCell:create(info, gInfo, node, isrequire, mapIdx) --GeneralSkillCell|GeneralSkillInfo*,GeneralInfo*,node*,bool,int
    local ret = GeneralSkillCell.new() 
    if (not ret:initView(info, gInfo, node, isrequire, mapIdx)) then
        return nil
    end
    return ret
end


function GeneralSkillCell:initView(info, gInfo, node, isrequire, mapIdx)
    self.m_info = info
    self.m_ginfo = gInfo
    self.m_pNode = node
    self.m_isRequire = isrequire
    self.selectMapIdx = mapIdx

    local proxy = cc.CCBProxy:create()
    local ccbiURL = "Generaltianfu_01_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        -- Dprint("GeneralSkillCell loadccb error")
        return false
    else
        -- Dprint("GeneralSkillCell loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)
    self:setContentSize(nodeccb:getContentSize())

    local bgFile = nil
    local ailityId = self.m_info:getProperty("abilityId")
    if (abilityId=="50000") then
        bgFile = "UI_Skill_icon_frame_red.png"
    elseif (abilityId=="50001") then
        bgFile = "UI_Skill_icon_frame_blue.png"
    else
        bgFile = "UI_Skill_icon_frame_green.png"
    end
    self.m_skillItemBg:initWithSpriteFrame(CCLoadSprite:loadResource(bgFile))
    local skillId = self.m_info:getProperty("skillId")
    local icon = CCCommonUtils:call("getIcon", skillId) --str
    local sprite = CCLoadSprite:createSprite(icon)
    self.m_picNode:addChild(sprite)
    
    if (skillId == "603100" or skillId == "612400" or skillId == "622700") then
        local itemId= CCCommonUtils:call("getPropById", skillId, "item") --str
        local info = ToolController:call("getToolInfoByIdForLua", tonumber(itemId)) --ToolInfo*
        local iconFile = info:getProperty("icon") .. ".png"
        local itemIcon = CCLoadSprite:createSprite(iconFile)
        if (itemIcon:getContentSize().width>10) then
            local iconSize = 70
            local itemBack = CCLoadSprite:createSprite("icon_duilie_bg.png")
            self.m_itemIcon:addChild(itemBack)
            self.m_itemIcon:addChild(itemIcon)
            itemBack:setScale( (iconSize+10) / itemBack:getContentSize().width)
            itemIcon:setScale(iconSize/itemIcon:getContentSize().width)
        end
    end
    
    --//sprite:setScale(120.0f / sprite:getContentSize().width)
    self.isPlayingAni = false
    self.isOpened = false
    --//this:self.m_nameLabel:setString(CCCommonUtils:getNameById(self.m_info:skillId))
    local level = self.m_info:getProperty("level")
    local maxLevel = self.m_info:getProperty("maxLevel")
    local info_type = self.m_info:getProperty("type")

    self.m_lvLabel:setString(CC_ITOA(level) .. "/" .. CC_ITOA(maxLevel))
    if ( not self.m_info:call("isLocked", self.selectMapIdx) and not self.m_isRequire ) then
        self.m_lvLabel:setColor(cc.c3b(255,255,0))
        if(level > 0) then
            self.isOpened = true
            --//this:getAnimationManager():runAnimationsForSequenceNamed("Default")
        else
            if(GeneralManager:call("getInstance"):call("isSkillClick", self.m_ginfo:getProperty("uuid"), skillId)) then
                self.isOpened = true
                --//this:getAnimationManager():runAnimationsForSequenceNamed("Default")
            else
                --//this:getAnimationManager():runAnimationsForSequenceNamed("Lock")
            end
        end
        self.m_particleNode:removeAllChildren()
        
        if (info_type >= 10) then--// && self.m_info:type<16
            local parFile = "SkillIconGlowR_"
            if (ailityId=="50001") then
                parFile = "SkillIconGlowB_"
            elseif(abilityId=="50002") then
                parFile = "SkillIconGlowG_"
            end

            for i = 1, 4, 1 do
                local particle = ParticleController:call("createParticle", parFile .. i)
                self.m_particleNode:addChild(particle)
            end
        end
    else
        self.m_nameLabel:setColor(cc.GRAY)
        self.m_lvLabel:setColor(cc.GRAY)
        CCCommonUtils:setSpriteGray(sprite, true)
        CCCommonUtils:setSpriteGray(self.m_skillItemBg, true)
        self.m_particleNode:removeAllChildren()
        if (info_type >= 10) then--// && self.m_info:type<16
            for i = 1, 4, 1 do
                local particle = ParticleController:call("createParticle","SkillIconGlowW_" .. i)
                self.m_particleNode:addChild(particle)
            end
        end
    end

    if (self.m_isRequire) then
        self.m_lvNode:setVisible(false)
        self.m_nameLabel:setString(_lang_1("102272", CC_ITOA(self.m_info:getProperty("maxLevel"))))
    end

    registerNodeEventHandler(self)
    registerTouchHandler(self)

    return true
end

function GeneralSkillCell:onEnter()
    -- CCNode:onEnter()
    self:setSwallowsTouches(false)
    -- setTouchMode(Touch:DispatchMode:ONE_BY_ONE)
    self:setTouchEnabled(true)
    --//CCDirector:sharedDirector():getTouchDispatcher():addTargetedDelegate(this, Touch_Popup, false)
    registerScriptObserver(self, self.flyBallAni, SKILL_RESET_EFFECT)
    registerScriptObserver(self, self.refresh, SAVE_SKILL_SUCCESS)
    registerScriptObserver(self, self.refresh, SAVE_SKILL_FAIL)
end

function GeneralSkillCell:onExit()
    self:stopAllActions()
    self:setTouchEnabled(false)
    unregisterScriptObserver(self, SKILL_RESET_EFFECT)
    unregisterScriptObserver(self, SAVE_SKILL_SUCCESS)
    unregisterScriptObserver(self, SAVE_SKILL_FAIL)
    -- CCNode:onExit()
end

function GeneralSkillCell:refresh(param)
    local skillObj = tolua.cast(param, "CCString")
    if(skillObj) then
        local temp = skillObj:getCString()
        if(self.m_info ~= nil and temp == self.m_info:getProperty("skillId")) then
            self.m_lvLabel:setString("" .. CC_ITOA(self.m_info:getProperty("level")) .. "/" .. CC_ITOA(self.m_info:getProperty("maxLevel")))
        end
    end
end

function GeneralSkillCell:flyBallAni(obj)
    if self.m_info == nil then
        return
    end
    local level = self.m_info:getProperty("level")
    if (level <= 0) then
        return 
    end
    self.m_resetLv = level
    local pos = self.m_pNode:convertToNodeSpace(cc.p(320, self.m_pNode:getContentSize().height+150))
    local worldPos = self:getParent():convertToWorldSpace(cc.p(self:getPositionX()+90,self:getPositionY()+110))
    local startPoint = self.m_pNode:convertToNodeSpace(worldPos)
    local pNode = CCNode:create()
    pNode:setPosition(startPoint)
    local tmpStart = "CrownUp_"
    local count = 8
    for i = 1, count, 1 do
        local particle = ParticleController:call("createParticle",tmpStart .. i)
        particle:setPositionType(kCCPositionTypeRelative)
        pNode:addChild(particle)
    end
    self.m_pNode:addChild(pNode, 10000)
    local function laFunc()
        self:playAni()
    end
    performWithDelay(self, laFunc, 0.4)
end

function GeneralSkillCell:playAni(_time)
    local pos = self.m_pNode:convertToNodeSpace(cc.p(320, self.m_pNode:getContentSize().height+150))
    local worldPos = self:getParent():convertToWorldSpace(cc.p(self:getPositionX()+90,self:getPositionY()+110))
    local startPoint = self.m_pNode:convertToNodeSpace(worldPos)
    local m_flyX = startPoint.x
    local m_flyY = startPoint.y
    
    local toX = pos.x
    local toY = pos.y
    local randFunc = math.random
    for i = 0, self.m_resetLv - 1, 1 do
        local pNode = CCNode:create()
        local endPoint = cc.p(toX, toY)
        local angle = cc.pGetAngle(startPoint, endPoint)
        local angle2 = math.abs(angle)
        pNode:setPosition(startPoint)
        local ball = CCLoadSprite:createSprite("skill_fly_ball.png")
        pNode:addChild(ball,1000)
        local sc1 = cc.Sequence:create(cc.DelayTime:create(0.3),cc.ScaleTo:create(0.5, 0.3))
        local sc2 = cc.Sequence:create(cc.DelayTime:create(0.3),cc.FadeOut:create(0.5))
        local swp = cc.Spawn:create(sc1,sc2)
        ball:runAction(swp)
        
        local beziercofig = {} --ccBezierConfig
        local rand = randFunc(1,100)
        if (rand % 2==0) then
            beziercofig[1] = cc.p(m_flyX+randFunc(30,60),m_flyY)
            beziercofig[2] = cc.p(toX+randFunc(30,60),toY)
        else
            beziercofig[1] = cc.p(m_flyX-randFunc(30,60),m_flyY)
            beziercofig[2] = cc.p(toX-randFunc(30,60),toY)
        end

        if (angle2<15) then
            angle = 0
        else
            angle = 90-angle
        end

        local useFactor = (toY - m_flyY)/400.0
        useFactor = math.max(useFactor, 1)
        local useTime = 0.5 + i*0.04
        if(self.m_resetLv>10) then
            useTime = 0.35 + i*0.04
        end
        beziercofig[3] = endPoint

        local forward = cc.BezierTo:create(useTime, beziercofig)
        forward = tolua.cast(forward, "cc.ActionInterval")
     
        local s1 = cc.Sequence:create(forward ,cc.DelayTime:create(0.05))
        local s2 = cc.Sequence:create(cc.RotateTo:create(useTime*0.7, angle))
        local sp = cc.Spawn:create(s1,s2)
        pNode:runAction(sp)
        self.m_pNode:addChild(pNode, 10000)
    end
end

function GeneralSkillCell:onTouchBegan(x, y)
    if( isTouchInside(self.m_touchLayer, x, y) ) then
        self.m_startPoint = cc.p(x, y)
        return true
    end
    return false
end

function GeneralSkillCell:onTouchEnded(x, y)
    if(self.isPlayingAni) then
        return
    end
    if not self.m_startPoint.y or not y then
        return
    end

    if (math.abs(self.m_startPoint.y - y) > 12) then
        return
    end

    if (not isTouchInside(self:getParent():getParent():getParent(), x, y)) then
        return
    end


    local generals = GlobalData:call("shared"):getProperty("generals") --map<str, GeneralInfo>
    if generals[self.m_ginfo:getProperty("uuid")] ~= nil then
        self:clickOnCell()
    end
    return
--//    std:string str = this:getAnimationManager():getLastCompletedSequenceName()
--//    if(!self.isOpened && !self.m_info:isLocked()){
--//        GeneralManager:getInstance():saveSkillClick(self.m_ginfo:uuid, self.m_info:skillId)
--//        self.m_particleNode:removeAllChildren()
--//        CCParticleBatchNode *batch = ParticleController:createParticleBatch()
--//        string tmpStart = "Magic_Click_"
--//        int count = 2
--//        for (int i=1 i<count i++) {
--//            auto particle = ParticleController:createParticle(CCString:createWithFormat("%s%d",tmpStart,i):getCString())
--//            batch:addChild(particle)
--//        }
--//        self.m_particleNode:addChild(batch)
--//
--//        self.isPlayingAni = true
--//        this:getAnimationManager():setAnimationCompletedCallback(this, callfunc_selector(GeneralSkillCell:animationFunc))
--//        --//this:getAnimationManager():runAnimationsForSequenceNamed("LockOut")
--//        --//scheduleOnce(schedule_selector(GeneralSkillCell:addBoomb), 2.0f)
--//
--//    }else{
--//        clickOnCell()
--//    }
end

function GeneralSkillCell:addBoomb(_time) --void|float
    local tmpStart = "ScienceOut_"
    local count = 9
    for i = 1 ,count - 1, 1 do
        local particle = ParticleController:call("createParticle", tmpStart .. i)
        self.m_particleNode:addChild(particle)
    end
end

function GeneralSkillCell:animationFunc()
    self.isOpened = true
    self.isPlayingAni = false
    self.m_particleNode:removeAllChildren()
    --这个既然不调用，那写干什么...
    -- self:getAnimationManager():setAnimationCompletedCallback(this, nil)
end

function GeneralSkillCell:clickOnCell()
    --//this:getAnimationManager():setAnimationCompletedCallback(this, nil)
    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
    local GeneralSkillUpdatePopUpView = Drequire("game.general.GeneralSkillUpdatePopUpView")
    local view = GeneralSkillUpdatePopUpView:create(self.m_info, self.m_ginfo, self.selectMapIdx)
    PopupViewController:addPopupView(view)
end

function GeneralSkillCell:showUnLockEffect(delayTime)
    local function laFunc()
        if not tolua.isnull(self) then
			self:addBoomb()
        end
    end
    performWithDelay(self, laFunc, delayTime)
--//    string tmpStart = "ScienceOut_"
--//    int count = 9
--//    for (int i=1 i<count i++) {
--//        auto particle = ParticleController:createParticle(CCString:createWithFormat("%s%d",tmpStart,i):getCString())
--//        self.m_particleNode:addChild(particle)
--//    }
end

return GeneralSkillCell



