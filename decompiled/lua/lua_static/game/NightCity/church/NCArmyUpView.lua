local NCArmyUpView = class("NCArmyUpView", PopupBaseView)

local cellHeight = 20
local cellWidthSide = 5
local pregressWidth = 465
local MAX_SPRITE_TAG = 10000

local FontColorType = 
{
    [1] = cc.c3b(255,255,255),--白
    [2] = cc.c3b(132,233,170),--绿
    [3] = cc.c3b(61,164,198),--蓝
    [4] = cc.c3b(156,100,174),--紫
    [5] = cc.c3b(208,124,68),--橙
    [6] = cc.c3b(236,220,170),--金
}

function NCArmyUpView:ctor(armyId, uuid)
    self.armyId = armyId
    self.uuid = uuid
    self.mgr = require("game.NightCity.control.NCArmyController").getInstance()
    self.skillInfo = self.mgr:getSkillByUuid(uuid)
    self.nowLevel = atoi(self.skillInfo.level)
    self.preLevel = self.nowLevel
    self.preScaleX = 0
    self.nowScaleX = 0
    self.isProgressing = false
    self.silence = true
    Drequire("game.NightCity.church.NCArmyUpView_ui"):create(self, 1)
    self:initView()
end

function NCArmyUpView:initView()
    self:initUI()
    self:refreshBuff()
    registerTouchHandler(self)
end

function NCArmyUpView:initUI()
    local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "p6_arms", self.skillInfo.skillId, "icon")
    local iconSp = CCLoadSprite:createSprite(icon .. ".png") 
    CCCommonUtilsForLua:setSpriteMaxSize(iconSp, 108, true)
    self.ui.node_skillIcon:addChild(iconSp)

    self.maxSpr = CCLoadSprite:createSprite("TxtMax.png")
    self.maxSpr:setPositionY(-self.maxSpr:getContentSize().height)
    self.ui.node_skillIcon:addChild(self.maxSpr)
    self.maxSpr:setVisible(false)

    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "p6_arms", self.skillInfo.skillId, "name")
    self.ui.txt_skillName:setString(getLang(name))

    if self.mgr.blessCount > 0 then
        self.ui.txt_strenTips:setString(getLang("52226981"))
    else
        self.ui.txt_strenTips:setString(getLang("572014"))
    end

    local itemIcon = CCCommonUtilsForLua:call("getPropById",tostring(self.mgr.strenItemId), "icon")
    if itemIcon then
        local iconSpr = CCLoadSprite:call("createSprite", string.join("", itemIcon, ".png"))
        iconSpr:setScale(0.55)
        self.ui.node_resourceIcon:addChild(iconSpr)
    end 

    self.ui.m_clipBarNode:removeAllChildren()
    self.m_clipNode = CCClipNode:call("create", 500, 60)
    self.m_clipNode = tolua.cast(self.m_clipNode, "cc.Node")
    self.m_clipNode:setAnchorPoint(ccp(0, 0))
    self.ui.m_clipBarNode:addChild(self.m_clipNode)

    local bar = CCLoadSprite:call("createSprite", "Research_jingdutiao.png")
    bar:setAnchorPoint(ccp(0, 0))
    bar:setPosition(ccp(0, 0))
    bar:setScale(0.85,0.9)
    self.m_clipNode:addChild(bar)
    
    local bar1 = CCLoadSprite:call("createSprite", "Research_jingdutiao.png")
    bar1:setFlipX(true)
    bar1:setScale(0.85,0.9)
    bar1:setAnchorPoint(ccp(0, 0))
    bar1:setPosition(ccp(231, 0))
    self.m_clipNode:addChild(bar1)
    self.m_clipNode:setContentSize(cc.size(self.nowScaleX * pregressWidth, 60))

    self:createParticle("gloryProgress" , 2)
    if self.nowScaleX <= 0 then
        self.ui.node_particleProgress:setVisible(false)
    end

    self:refreshView()
end

function NCArmyUpView:refreshView()
    local nowSkillId = self.skillInfo.skillId
    local nextSkillId = tostring(atoi(nowSkillId) + 1)

    local nowLevel = self.skillInfo.level
    local nextLevel = tostring(atoi(nowLevel) + 1)
    local nowExp = atoi(self.skillInfo.exp)

    local expAdd = CCCommonUtilsForLua:call("getPropByIdGroup", "p6_arms", nowSkillId, "exp_add")
    local nowUseNum = self.mgr:getStrenCost(nowSkillId)
    self.ui.bnt_strenth:setEnabled(true)

    self.ui.txt_nowLevel:setString(getLang("121995", nowLevel))
    self.ui.txt_nextLevel:setString(getLang("121996", nextLevel))
    self.ui.txt_level:setString("Lv." .. nowLevel)

    local upgrade = false
    if self.nowLevel ~= tonumber(nowLevel) then
        self.preLevel = self.nowLevel
        self.nowLevel = tonumber(nowLevel)
        local big = cc.ScaleTo:create(0.1, 2)
        local origon = cc.ScaleTo:create(0.2, 1)
        self.ui.txt_level:runAction(cc.Sequence:create(big, origon))
        upgrade = true
    end

    self.ui.txt_strenthMaxBtn:setVisible(false)
    self.maxSpr:setVisible(false)

    local strenType = self.mgr:getStrenType(self.uuid)

    local allExp = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "p6_arms", nowSkillId, "exp"))
    if strenType == StrenType.TopMax then nowExp = allExp end

    self.ui.txt_strenthResourceNum:setString(getLang("5000102", expAdd))

    if allExp ~= 0 and nowExp then
        local nowScaleX = nowExp / allExp
        self.preScaleX = self.nowScaleX
        self.nowScaleX = nowScaleX

        self.ui.txt_skillExpProgress:setString(string.join("", nowExp, "/", allExp))
        
        if self.silence then
            self.silence = false
            self.m_clipNode:setContentSize(cc.size(self.nowScaleX * pregressWidth , 60))
        elseif self.nowScaleX ~= self.preScaleX then
            self.isProgressing = true
        end
    end

    local tInfo = ToolController:call("getToolInfoForLua", atoi(self.mgr.strenItemId))
    if tInfo then
        local str = string.join("", tInfo:call("getCNT"), "/", nowUseNum)
        self.ui.txt_resourceNum:setString(str)
    end

    local blessBuffId = self.mgr.blessBuffId
    local blessBuffValue = self.mgr.blessBuffValue or 0

    if blessBuffValue > 0 then
        local dialog = CCCommonUtilsForLua:getPropByIdGroup("night_city_pray_type", blessBuffId, "dialog_id")
        self.ui.txt_strenTips:setString(getLang(dialog, blessBuffValue))
        self.ui.txt_strenTips:setColor(cc.c3b(0, 210, 10))
    else
        self.ui.txt_strenTips:setColor(cc.c3b(147, 147, 147))
        if self.mgr.blessCount > 0 then
            self.ui.txt_strenTips:setString(getLang("572013")) -- 572013=当前无祷告效果
        else
            self.ui.txt_strenTips:setString(getLang("572014")) -- 572014=祷告次数用完，明日再来
        end
    end

    local function addLabel(text, fontSize, color3b, labelWidth)
        local label = cc.Label:createWithSystemFont(text, "Helvetica", fontSize)
        label:setColor(color3b)
        label:setAnchorPoint(0,0)
        label:setDimensions(labelWidth, 0)
        return label
    end

    local nowSkillDescTbl = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "p6_arms", nowSkillId, "desc"), "|")
    local nowSkillDescNumTbl = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "p6_arms", nowSkillId, "num"), "|")
    local function showProperty(pNode, descTable, numTable)
        if upgrade or pNode:getChildrenCount() == 0 then
            if #descTable == #descTable then
                local size = pNode:getContentSize()
                local scrollView = cc.ScrollView:create()
                scrollView:setViewSize(size)
                scrollView:setPosition(ccp(0,0))
                scrollView:ignoreAnchorPointForPosition(true)
                scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

                local cH = size.height
                local height = 0
                local mainNode = cc.Node:create()

                for i = 1, #descTable do
                    local tempNumTbl = string.split(numTable[i], ";")
                    local txt_skillDesc = getLang(descTable[i], unpack(tempNumTbl))
                    local cell = addLabel(txt_skillDesc, 18, cc.c3b(213,187,123), size.width - cellWidthSide)
                    mainNode:addChild(cell)
                    height = height + cellHeight + cell:getContentSize().height
                    cell:setPosition(cc.p(0, 0 - height))
                end

                scrollView:addChild(mainNode)
                mainNode:setPosition(ccp(0, height))
                scrollView:setContentSize(CCSize(size.width, height))
                scrollView:setContentOffset(CCPoint(0, cH - height))
                pNode:removeAllChildren()
                pNode:addChild(scrollView)
            end
        end
    end

    showProperty(self.ui.node_nowSkillProperty, nowSkillDescTbl, nowSkillDescNumTbl)
    
    --强化最大等级
    if strenType == StrenType.TopMax then
        --最大等级显示  max
        self.ui.txt_skillExpProgress:setString("max")
        self.ui.bnt_strenth:setEnabled(fasle)
        self.ui.txt_strenthMaxBtn:setVisible(true)
        self.ui.txt_strenthMaxBtn:setString(getLang('101752'))

        self.ui.txt_strenthBtn:setVisible(false)
        self.ui.txt_strenthResourceNum:setVisible(false)

        self.maxSpr:setVisible(true)

        self.ui.node_nextSkillProperty:removeAllChildren()
        self.ui.txt_nextProperty2:setString(getLang("5000108"))
    else
        local nextSkillDescTbl = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "p6_arms", nextSkillId, "desc"), "|")
        local nextSkillDescNumTbl = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "p6_arms", nextSkillId, "num"), "|")

        showProperty(self.ui.node_nextSkillProperty, nextSkillDescTbl, nextSkillDescNumTbl)
    end
end

function NCArmyUpView:refreshBuff()
    if self.mgr.blessBuffId and self.mgr.blessBuffId ~= "" and self.mgr.blessBuffValue and self.mgr.blessBuffValue > 0 then
        local dialog = CCCommonUtilsForLua:getPropByIdGroup("night_city_pray_type", self.mgr.blessBuffId, "dialog_id")			
        self.ui.txt_strenTips:setString(getLang("9711212")..getLang(dialog,self.mgr.blessBuffValue))
        local quality = CCCommonUtilsForLua:getPropByIdGroup("night_city_pray_type", self.mgr.blessBuffId,"color") or "1"
        local color = FontColorType[tonumber(quality)]
        self.ui.txt_strenTips:setColor(color)
    else
        self.ui.txt_strenTips:setString("")
    end

    if self.mgr.blessCost then
        self.ui.m_blessCost:setString(self.mgr.blessCost)
    end

    self.ui.m_redPointSpr:setVisible(false)
    if self.mgr.blessCount then
        self.ui.m_btnLabel:setString(
                string.join("", getLang("52226979"), self.mgr.blessCount, "/", self.mgr.blessTotal and tostring(self.mgr.blessTotal) or "10")
            ) -- 52226979=祷告
        if self.mgr.blessCount == 0 then
            self.ui.m_blessBtn:setEnabled(false)
        else
            self.ui.m_blessBtn:setEnabled(true)
        end
        if self.mgr.blessCount > 0 and self.mgr.blessCost == 0 then
            self.ui.m_redPointSpr:setVisible(true)
        end
    end
end

function NCArmyUpView:createParticle(name, tag)
    if tag == 1 then
        self.ui.node_particle:removeAllChildren(true)
        for i = 1, 3 do
            local particle = ParticleController:call("createParticleForLua", string.join("", "particle/", name, "_", i))
            if particle then
                self.ui.node_particle:addChild(particle)
                particle:setPosition(ccp(0, 0))
                particle:setScale(3)
            end
        end
    elseif tag == 2 then
        self.ui.node_particleProgress:removeAllChildren(true)
        for i = 1, 2 do
            local particle = ParticleController:call("createParticleForLua", string.join("", "particle/", name))
            if particle then
                self.ui.node_particleProgress:addChild(particle)
                particle:setPosition(ccp(0, 0))
            end
        end
    end
end

function NCArmyUpView:onEnterFrame( dt )
    if self.isProgressing then
        self.m_clipNode:setContentSize(cc.size(self.preScaleX * pregressWidth , 60))
        self.ui.node_particleProgress:setPositionX(self.ui.m_clipBarNode:getPositionX() + self.preScaleX * pregressWidth)
        
        self.preScaleX = 0.2 + self.preScaleX
        
        if self.preScaleX > self.nowScaleX and self.preLevel == self.nowLevel then
            self.preScaleX = self.nowScaleX 
            self.isProgressing = false
        elseif self.preScaleX > 1.05 and self.preLevel ~= self.nowLevel then
            self.preScaleX = 0
            self.preLevel = self.nowLevel
            self.ui.node_particleProgress:setVisible(false)
        end
        --粒子
        if self.nowScaleX > 0 and not self.ui.node_particleProgress:isVisible() then
            self.ui.node_particleProgress:setVisible(true)
        end
        if self.m_clipNode:getContentSize().width >= pregressWidth then
            self:createParticle("gloryCircle" , 1)
        end
    end
end

function NCArmyUpView:onEnter()
    self:onEnterFrame()
    self.entry = self:getScheduler():scheduleScriptFunc(function (  )
        self:onEnterFrame()
    end, 0.1, false)
    registerScriptObserver(self, self.refreshView, "msg.nightcity.skillUp")
    registerScriptObserver(self, self.refreshBuff, "msg.nightcity.bless")
    registerScriptObserver(self, self.refreshView, PAYMENT_COMMAND_RETURN)
end

function NCArmyUpView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "msg.nightcity.skillUp")
    unregisterScriptObserver(self, "msg.nightcity.bless")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function NCArmyUpView:onTouchBegan(x, y)
    return true
end

function NCArmyUpView:onTouchMoved(x, y)
end

function NCArmyUpView:onTouchEnded(x, y)
    if touchInside(self.ui.m_longNodeBg0, x, y) == false then
        self:call("closeSelf")
    end
end

function NCArmyUpView:onClickSrenth()
    if self.isProgressing then
        self.isProgressing = false
        self.preScaleX = self.nowScaleX
        if self.nowScaleX == 0 then
            self.preScaleX = 1
            self.isProgressing = true
        end
        self.m_clipNode:setContentSize(cc.size( self.preScaleX * pregressWidth, 60))
        self.ui.node_particleProgress:setPositionX(self.ui.m_clipBarNode:getPositionX() + self.preScaleX * pregressWidth)
    end

    local strenType = self.mgr:getStrenType(self.uuid)
    if strenType == StrenType.TopMax then
        LuaController:flyHint("", "", getLang("5000093"))
    elseif strenType == StrenType.tempMax then
        LuaController:flyHint("", "", getLang("52226984"))
    else
        self.mgr:upgrade(self.uuid)     
    end
end

function NCArmyUpView:onClickAddResource()
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.mgr.strenItemId)
    if view then
        PopupViewController:call("addPopupView", view)
    end
end

function NCArmyUpView:onClickBless( )
    local function confirm()
		self.mgr:bless()
		self.ui.m_blessBtn:setEnabled(false)
    end
    
	if self.mgr.blessBuffValue and self.mgr.blessBuffValue > 0 then
		YesNoDialog:show(getLang("52226982"), confirm)
	else
		confirm()
	end
end

return NCArmyUpView