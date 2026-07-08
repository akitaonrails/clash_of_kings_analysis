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
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local GeneralManager = GeneralManager
-- local GlobalData = GlobalData
-- local tonumber = tonumber

--const
local SAVE_SKILL_SUCCESS = "saveSkillSuccess"
local SAVE_SKILL_FAIL = "saveSkillFAIL"
local GENERAL_UNLOCK_SKILL_UPDATE = "generalUnlockSkillUpdate"
local GENERAL_SKILL_UPDATE = "generalSkillUpdate"

--class
local GeneralSkillUpdatePopUpView = class("GeneralSkillUpdatePopUpView",
    function()
        return PopupBaseView:create()
    end
)

--fields
GeneralSkillUpdatePopUpView.m_ginfo = nil --GeneralInfo*
GeneralSkillUpdatePopUpView.m_info = nil --GeneralSkillInfo*
GeneralSkillUpdatePopUpView.m_updateBtn = nil --CCSafeObject<CCControlButton>
GeneralSkillUpdatePopUpView.m_maxBtn = nil --CCSafeObject<CCControlButton>
GeneralSkillUpdatePopUpView.m_titleText = nil --CCSafeObject<CCLabelIF>
GeneralSkillUpdatePopUpView.m_descriptionText = nil --CCSafeObject<CCLabelIF>
GeneralSkillUpdatePopUpView.m_descScrollNode = nil --CCSafeObject<CCNode>
GeneralSkillUpdatePopUpView.m_attAddText = nil --CCSafeObject<CCLabelIF> 
GeneralSkillUpdatePopUpView.m_lvText = nil --CCSafeObject<CCLabelIF>
GeneralSkillUpdatePopUpView.m_nextLVText = nil --CCSafeObject<CCLabelIF>
GeneralSkillUpdatePopUpView.m_curProTxt = nil --CCSafeObject<CCLabelIF>
GeneralSkillUpdatePopUpView.m_addTxt = nil --CCSafeObject<CCLabelIF>
GeneralSkillUpdatePopUpView.m_numTxt = nil --CCSafeObject<CCLabelIF>
GeneralSkillUpdatePopUpView.m_hintText = nil --CCSafeObject<CCLabelIF>
GeneralSkillUpdatePopUpView.m_clickArea = nil --CCSafeObject<CCNode>
GeneralSkillUpdatePopUpView.m_picContainer = nil --CCSafeObject<CCNode>
GeneralSkillUpdatePopUpView.m_proNode = nil --CCSafeObject<CCNode>
GeneralSkillUpdatePopUpView.m_skillItemBg = nil --CCSafeObject<CCSprite>
GeneralSkillUpdatePopUpView.m_progress = nil --CCSafeObject<CCScale9Sprite>
GeneralSkillUpdatePopUpView.m_nextPro = nil --CCSafeObject<CCScale9Sprite>
GeneralSkillUpdatePopUpView.m_currentNode = nil --CCSafeObject<CCNode>
GeneralSkillUpdatePopUpView.m_nextNode = nil --CCSafeObject<CCNode>
GeneralSkillUpdatePopUpView.m_curRomanNode = nil --CCSafeObject<CCNode>
GeneralSkillUpdatePopUpView.m_nextRomanNode = nil --CCSafeObject<CCNode>
GeneralSkillUpdatePopUpView.m_lockNode = nil --CCSafeObject<CCNode>
GeneralSkillUpdatePopUpView.m_itemNode = nil --CCSafeObject<CCNode>
GeneralSkillUpdatePopUpView.m_itemEffect = nil --CCSafeObject<CCLabelIF>
GeneralSkillUpdatePopUpView.m_itemPrice = nil --CCSafeObject<CCLabelIF>
GeneralSkillUpdatePopUpView.m_itemIcon = nil --CCSafeObject<CCNode>
GeneralSkillUpdatePopUpView.m_initLv = 0 --int
GeneralSkillUpdatePopUpView.m_isLongPressUpBtn = false --bool
GeneralSkillUpdatePopUpView.selectMapIdx = 0 --int
GeneralSkillUpdatePopUpView.m_entry_UpgradeSkill = 0 --int
GeneralSkillUpdatePopUpView.superMap = nil -- std::map<int,std::map<std::string, std::map<std::string, GeneralSkillInfo*>>> 这个不记录会作死的。

--functions
function GeneralSkillUpdatePopUpView:create(info, gInfo, mapIdx) --GeneralSkillUpdatePopUpView|GeneralSkillInfo*,GeneralInfo *,int
    local view = GeneralSkillUpdatePopUpView.new()
    if view:initView(info, gInfo, mapIdx) == false then
        return nil
    end
    return view
end

function GeneralSkillUpdatePopUpView:initView(info, gInfo, mapIdx)
    if self:init(true) == false then
        Dprint("GeneralSkillUpdatePopUpView init error")
        return false
    end

    self.m_info = info
    self.m_ginfo = gInfo
    self.m_isLongPressUpBtn = false
    self.selectMapIdx = mapIdx

    self:setIsHDPanel(true)
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    CCLoadSprite:call("doResourceByCommonIndex", 105, true)
    
    --读取ccbi
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "TIPS_wujiang_02_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("GeneralSkillUpdatePopUpView loadccb error")
        return false
    else
        Dprint("GeneralSkillUpdatePopUpView loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)
    self:setContentSize(nodeccb:getContentSize())

    local bgFile = ""
    local abilityId = self.m_info:getProperty("abilityId")
    if(abilityId=="50000") then
        bgFile = "UI_Skill_icon_frame_red.png"
    elseif (abilityId=="50001") then
        bgFile = "UI_Skill_icon_frame_blue.png"
    else
        bgFile = "UI_Skill_icon_frame_green.png"
    end
    self.m_skillItemBg:initWithSpriteFrame(CCLoadSprite:loadResource(bgFile))
    
    local skillId = self.m_info:getProperty("skillId")
    self.m_titleText:setString(CCCommonUtils:call("getNameById",skillId))
    local dialog = CCCommonUtils:getPropById(skillId, "description")
    local type = CCCommonUtils:getPropById(skillId, "type")
    if (type=="12" or type=="13" or type=="15") then --// or type=="17" or type=="20"
        local base = CCCommonUtils:getPropById(skillId, "base") 
        self.m_descriptionText:setString(_lang_1(dialog, base))
    elseif (type=="14") then --// or type=="18" or type=="19"
        local base = CCCommonUtils:getPropById(skillId, "base")
        local vector = string.split(base, "|")
        if (vector.size()==2) then
            self.m_descriptionText:setString(_lang_2(dialog,vector[1],vector[2]))
        end
    else
        self.m_descriptionText:setString(_lang(dialog))
    end
    self.m_descriptionText:setDimensions(330, 0)
    --//如果技能描述过长，把技能描述换为ScrollView
    if (self.m_descriptionText:getContentSize().height > self.m_descScrollNode:getContentSize().height) then
        local scrollView = cc.ScrollView:create(self.m_descScrollNode:getContentSize())
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_descScrollNode:addChild(scrollView,100)
        local scrollNode = cc.Node:create()
        scrollView:setContainer(scrollNode)
        local descLabel = cc.Label:createWithSystemFont(self.m_descriptionText:getString(), "Helvetica", 20)
        self.m_descriptionText:setVisible(false)
        descLabel:setColor(cc.c3b(242, 165, 87))
        descLabel:setDimensions(self.m_descScrollNode:getContentSize().width, 0)
        descLabel:setAnchorPoint(cc.p(0, 0)) --Vec2
        if (CCCommonUtils:call("isFlip")) then
            descLabel:setAnchorPoint(cc.p(1, 0)) --Vec2
            descLabel:setPositionX(self.m_descScrollNode:getContentSize().width)
        end
        
        scrollNode:addChild(descLabel)
        scrollNode:setContentSize(descLabel:getContentSize())
        scrollNode:setPositionY(scrollView:getViewSize().height-scrollNode:getContentSize().height)
        scrollView:updateInset()
    end

    CCCommonUtils:call("setButtonTitle", self.m_updateBtn, _lang("105445"))
    CCCommonUtils:call("setButtonTitle", self.m_maxBtn, _lang("150251"))
    self.m_picContainer:removeAllChildren()
    local icon = CCCommonUtils:call("getIcon", skillId)
    local sprite = CCLoadSprite:createSprite(icon)
    self.m_picContainer:addChild(sprite)
    self:refreshView()
    self.m_initLv = self.m_info:getProperty("level")

    registerNodeEventHandler(self)
    registerTouchHandler(self)

    return true
end

function GeneralSkillUpdatePopUpView:onEnter()
    -- PopupBaseView:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self:setTouchEnabled(true)
    --//CCDirector:sharedDirector():getTouchDispatcher():addTargetedDelegate(this, Touch_Default, false)
    registerScriptObserver(self, self.saveSuccess, SAVE_SKILL_SUCCESS)
    registerScriptObserver(self, self.saveSuccess, SAVE_SKILL_FAIL)
end

function GeneralSkillUpdatePopUpView:onExit()
    self:setTouchEnabled(false)
    unregisterScriptObserver(self, SAVE_SKILL_SUCCESS)
    unregisterScriptObserver(self, SAVE_SKILL_FAIL)
    local level = self.m_info:getProperty("level")
    local maxLevel = self.m_info:getProperty("maxLevel")
    if(self.m_initLv ~= level and level == maxLevel) then
        CCSafeNotificationCenter:postNotification(GENERAL_UNLOCK_SKILL_UPDATE, CCString:create(self.m_info:getProperty("skillId")))
    elseif(self.m_initLv ~= level) then
        CCSafeNotificationCenter:postNotification(GENERAL_SKILL_UPDATE)
    end
    -- PopupBaseView:onExit()
end

function GeneralSkillUpdatePopUpView:onTouchBegan(x, y)
    return true
end

function GeneralSkillUpdatePopUpView:onTouchEnded(x, y)
    if not isTouchInside(self.m_clickArea, x, y) then
        self:stopAllActions()
        unscheduleScriptFunc(self.m_entry_UpgradeSkill)
        self:closeSelf()
    end
end

function GeneralSkillUpdatePopUpView:onUpdateClick(pSender, pCCControlEvent)
    Dprint("psender=", pSender, "pEvent=", pCCControlEvent)

    if (pCCControlEvent==cc.CONTROL_EVENTTYPE_TOUCH_DOWN) then--//按下
        local dt = cc.DelayTime:create(0.8)
        local function localFunc()
            self.m_entry_UpgradeSkill = scheduleScriptFunc(self, self.UpgradeSkill, 0.3)
            Dprint("GeneralSkillUpdatePopUpView.scheduleScriptFunc =", self.m_entry_UpgradeSkill)
        end
        local cf = cc.CallFunc:create(localFunc)
        local seq = cc.Sequence:create(dt, cf)
        self:runAction(seq)
    elseif (pCCControlEvent==cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE) then--//抬起
        self:stopAllActions()
        unscheduleScriptFunc(self.m_entry_UpgradeSkill)
        Dprint("GeneralSkillUpdatePopUpView.unscheduleScriptFunc =", self.m_entry_UpgradeSkill)

        self.m_entry_UpgradeSkill = 0

        if (self.m_isLongPressUpBtn) then
            self.m_isLongPressUpBtn=false
            if (GeneralManager:call("getInstance"):call("getTotalFreeSkillPoint", self.m_ginfo, self.selectMapIdx) < self.m_info:call("getUpgradeSkillPointNeed")) then
                self.m_updateBtn:setEnabled(false)
                self.m_maxBtn:setEnabled(false)
            else
                self.m_updateBtn:setEnabled(true)
                self.m_maxBtn:setEnabled(true)
            end
        else
            local level = self.m_info:getProperty("level")
            if (level >= self.m_info:getProperty("maxLevel")) then
                return
            end
            if (GeneralManager:call("getInstance"):call("getTotalFreeSkillPoint", self.m_ginfo, self.selectMapIdx) < self.m_info:call("getUpgradeSkillPointNeed")) then
                self.m_updateBtn:setEnabled(false)
                self.m_maxBtn:setEnabled(false)
                return
            end
            self.m_info:setProperty("level", level + 1)
            self.m_updateBtn:setEnabled(false)
            self.m_maxBtn:setEnabled(false)
            local abilityId = self.m_info:getProperty("abilityId")
            local skillId = self.m_info:getProperty("skillId")
            self:saveSkill(abilityId, skillId, self.selectMapIdx)

            --AdjustII:SaveSkillPoint
            local param = {type="one", abilityId=abilityId, skillId=skillId, which=self.selectMapIdx}
            sendAdjustStatistic("SaveSkillPoint", param)
            
            -- GeneralManager:call("getInstance"):call("saveSkill", self.m_info:getProperty("abilityId"), self.m_info:getProperty("skillId"), self.selectMapIdx)
--//            saveSuccess(NULL)
        end
    end
end

function GeneralSkillUpdatePopUpView:onUpdateMaxClick(pSender, pCCControlEvent)
    -- CCLOGFUNC()
    if pCCControlEvent ~= cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE then --仅在抬起时触发。
        return
    end
    self.m_maxBtn:setEnabled(false)
    local level = self.m_info:getProperty("level")
    local maxLevel = self.m_info:getProperty("maxLevel")
    if (level >= maxLevel) then
        return
    end

    local freeSkillPoint = GeneralManager:call("getInstance"):call("getTotalFreeSkillPoint", self.m_ginfo,self.selectMapIdx)
    local toMax = maxLevel - level
    local addPoint = freeSkillPoint < toMax and freeSkillPoint or toMax
    self.m_info:setProperty("level", level + addPoint)

    local abilityId = self.m_info:getProperty("abilityId")
    local skillId = self.m_info:getProperty("skillId")
    self:saveSkill(abilityId, skillId, self.selectMapIdx)

    --AdjustII:SaveSkillPoint
    local param = {type="max", abilityId=abilityId, skillId=skillId, which=self.selectMapIdx}
    sendAdjustStatistic("SaveSkillPoint", param)

    -- GeneralManager:call("getInstance"):call("saveSkill", self.m_info:getProperty("abilityId"), self.m_info:getProperty("skillId"), self.selectMapIdx)
end

function GeneralSkillUpdatePopUpView:UpgradeSkill(f) --void|float
    Dprint("GeneralSkillUpdatePopUpView:UpgradeSkill  f=", f, ", self.m_info=", self.m_info, ", self.g_info=", self.m_ginfo)

    self.m_isLongPressUpBtn=true
    local level = self.m_info:getProperty("level")
    local maxLevel = self.m_info:getProperty("maxLevel")
    if(level >= maxLevel) then
        self:stopAllActions()
        unscheduleScriptFunc(self.m_entry_UpgradeSkill)
        return
    end
    if(GeneralManager:call("getInstance"):call("getTotalFreeSkillPoint", self.m_ginfo,self.selectMapIdx) < self.m_info:call("getUpgradeSkillPointNeed")) then
        self.m_updateBtn:setEnabled(false)
        self.m_maxBtn:setEnabled(false)
        return
    end
    self.m_info:setProperty("level", level + 1)
    local abilityId = self.m_info:getProperty("abilityId")
    local skillId = self.m_info:getProperty("skillId")
    self:saveSkill(abilityId, skillId, self.selectMapIdx)

    --AdjustII:SaveSkillPoint
    local param = {type="one", abilityId=abilityId, skillId=skillId, which=self.selectMapIdx}
    sendAdjustStatistic("SaveSkillPoint", param)

    -- GeneralManager:call("getInstance"):call("saveSkill", self.m_info:getProperty("abilityId"), self.m_info:getProperty("skillId"), self.selectMapIdx)
--//    saveSuccess(NULL)
end

function GeneralSkillUpdatePopUpView:saveSuccess(param) --void|obj*
    Dprint("GeneralSkillUpdatePopUpView:saveSuccess param=", param)
    if self.refreshView then
        self:refreshView()
    end
    --//this:unschedule(schedule_selector(GeneralSkillUpdatePopUpView:cdClick))
    --//this:schedule(schedule_selector(GeneralSkillUpdatePopUpView:cdClick),0.4)
    if self.cdClick then
        self:cdClick(0)
    end
end

function GeneralSkillUpdatePopUpView:cdClick(_time) --void|float
    -- this:unschedule(schedule_selector(GeneralSkillUpdatePopUpView:cdClick))
    if (self.m_info:getProperty("level") >= self.m_info:getProperty("maxLevel")) then
        self:stopAllActions()
        unscheduleScriptFunc(self.m_entry_UpgradeSkill)
        self:closeSelf()
        return
    end
    if(GeneralManager:call("getInstance"):call("getTotalFreeSkillPoint", self.m_ginfo,self.selectMapIdx) < self.m_info:call("getUpgradeSkillPointNeed")) then
        self.m_updateBtn:setEnabled(false)
        self.m_maxBtn:setEnabled(false)
        return
    end
    self.m_updateBtn:setEnabled(true)
    self.m_maxBtn:setEnabled(true)
end

function GeneralSkillUpdatePopUpView:refreshView()
    self:setBtnState()
    self:setText()
end

function GeneralSkillUpdatePopUpView:setText()
    local level = self.m_info:getProperty("level")
    local maxLevel = self.m_info:getProperty("maxLevel")
    local skillId = self.m_info:getProperty("skillId")

    local lvStr = CC_ITOA(level)
    self.m_lvText:setString(lvStr)
    if ( level+1 >= maxLevel ) then
        self.m_nextLVText:setString(CC_ITOA(maxLevel))
    else
        self.m_nextLVText:setString(CC_ITOA(level+1))
    end

    local add = CCCommonUtils:call("getPropById", skillId, "add") --形如：100|100……
    -- Dprint("GeneralSkillUpdatePopUpView:setText() skillId=", skillId, ", add=", add)
    local addAsNumStr = string.match(add, "%d*")
    local addValue = tonumber(addAsNumStr) --double
    if addValue == nil then
        addValue = 0
    end
    local maxLv = maxLevel * addValue
    local current = addValue * level
    local currentStr = CC_ITOA(current)
    local addStr = "+"
    if (self.m_info:getProperty("showType") == 0) then
        currentStr = CC_ITOA_1(current/100.0)
        currentStr = currentStr .."%"
        addStr = addStr  .. CC_ITOA_1(addValue/100.0)
        addStr = addStr .. "%"
    else
        addStr = addStr .. add
    end
    self.m_curProTxt:setString(currentStr)
    self.m_addTxt:setString(addStr)
    local len = current*1.0/maxLv
    if (len>1) then
        len = 1.0
    end
    self.m_progress:setContentSize(cc.size(338.0*len,23))
    
    local next = addValue*(level+1)
    local nextLen = next*1.0/maxLv
    if (nextLen>1) then
        nextLen = 1.0
    end
    self.m_nextPro:setContentSize(cc.size(338.0*nextLen,23))
    if (self.m_info:getProperty("type") >= 10) then--// && self.m_info:type<16
        self.m_proNode:setVisible(false)
    else
        self.m_proNode:setVisible(true)
    end
    
    
    local itemPrice=""
    local itemEffect=""
    if (skillId == "603100") then
        itemEffect=_lang("150775")
        itemPrice=CCCommonUtils:getPropById("603100", "num")
    elseif (skillId == "612400") then
        itemEffect=_lang("150784")
        itemPrice=CCCommonUtils:getPropById("612400", "num")
    elseif (skillId == "622700") then
        itemEffect=_lang("150791")
        itemPrice=CCCommonUtils:getPropById("622700", "num")
    end

    if (string.len(itemEffect) > 0) then
        self.m_itemNode:setVisible(not self.m_info:call("isLocked", self.selectMapIdx))
        self.m_itemEffect:setString(itemEffect)
        self.m_itemPrice:setString(_lang_1("150764", itemPrice))
        
        self.m_itemIcon:removeAllChildren()
        local itemId= CCCommonUtils:getPropById(skillId, "item")
        local info = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
        local iconName = info:getProperty("icon") .. ".png"
        local itemIcon = CCLoadSprite:createSprite(iconName)
        if (itemIcon:getContentSize().width>10) then
            local itemBack = CCLoadSprite:createSprite("icon_duilie_bg.png")
            self.m_itemIcon:addChild(itemBack)
            self.m_itemIcon:addChild(itemIcon)
        end
    end
    
    if (self.m_itemNode:isVisible()) then
        self.m_itemNode:setPositionY(self.m_itemNode:getPositionY()+80)
        self.m_nextRomanNode:setPositionY(self.m_nextRomanNode:getPositionY()-80)
        self.m_curRomanNode:setPositionY(self.m_curRomanNode:getPositionY()-80)
    end

    
    self.m_currentNode:removeAllChildren()
    self.m_nextNode:removeAllChildren()
    self.m_nextRomanNode:setVisible(true)
    self.m_nextRomanNode:setVisible(true)
    self.m_curRomanNode:setPositionX(-65.0)
    self.m_nextRomanNode:setPositionX(56)
    local nextLv = level+1
    if (level >= maxLevel) then
        nextLv = maxLevel
        self.m_curRomanNode:setVisible(false)
        self.m_nextRomanNode:setPositionX(4)
        self.m_addTxt:setString("")
    end
    if (self.m_info:call("isLocked", self.selectMapIdx)) then
        self.m_proNode:setVisible(false)
        self.m_nextRomanNode:setVisible(false)
        self.m_curRomanNode:setVisible(false)
        self.m_hintText:setPositionY(20)
    else
--//        self.m_proNode:setVisible(true)
        self.m_nextRomanNode:setVisible(true)
        self.m_curRomanNode:setVisible(true)
        self.m_hintText:setPositionY(-131.6)
        if (self.m_info:getProperty("type") >=10) then--//&& self.m_info:type<16
            self.m_proNode:setVisible(false)
        else
            self.m_proNode:setVisible(true)
        end
        if (level >= maxLevel) then
            nextLv = maxLevel
            self.m_curRomanNode:setVisible(false)
        end
    end
end

function GeneralSkillUpdatePopUpView:setBtnState()
    self.m_hintText:setString("")
    self.m_lockNode:removeAllChildren()
    local level = self.m_info:getProperty("level")
    local maxLevel = self.m_info:getProperty("maxLevel")
    local skillId = self.m_info:getProperty("skillId")

    -- Dprint("GeneralSkillUpdatePopUpView:setBtnState() level/maxLevel/skillId/selectMapIdx", level, maxLevel, skillId, self.selectMapIdx)
    if (level >= maxLevel) then
        self.m_updateBtn:setVisible(false)
        self.m_maxBtn:setVisible(false)
    elseif(self.m_info:call("isLocked", self.selectMapIdx)) then
        self.m_updateBtn:setVisible(false)
        self.m_maxBtn:setVisible(false)
        local hintStr = ""
        local conditionSkill = CCCommonUtils:getPropById(skillId, "condition_skill")
        local generals = GlobalData:call("shared"):getProperty("generals") --map<string,GeneralInfo>
        -- Dprint("GeneralSkillUpdatePopUpView:setBtnState() conditionSkill/generalsNum ", conditionSkill, table.nums(generals))
        if (conditionSkill ~= "") then
            local vector1 = nil --vec<str>
            local vector = CCCommonUtils:splitString(conditionSkill, "|") --vec<str>
            -- Dprint("#vector = ", #vector)
            local i = 0
            while (i < #vector) do
                vector1 = CCCommonUtils:splitString(vector[i + 1], ";")
                -- for k,v in pairs(vector1) do 
                --    print("vector1 !",v)
                --end
                local requiredskillId = vector1[1]
                local skillInfo = self.m_ginfo:call("getSkill", self.m_info:getProperty("abilityId"), requiredskillId, self.selectMapIdx) --GeneralInfo*
                -- Dprint("GeneralSkillUpdatePopUpView:setBtnState() conditionSkill/requiredskillId/skillInfo/generalsNum ", conditionSkill, requiredskillId, skillInfo, table.nums(generals))
                if (skillInfo ~= nil) then
                    if( table.nums(generals) > 0 ) then
                        local GeneralSkillCell = Drequire("game.general.GeneralSkillCell")
                        local ginfo = table.firstvalue(generals)
                        local cell = GeneralSkillCell:create(skillInfo, ginfo, self.m_lockNode, true, self.selectMapIdx)
                        cell:setPosition(i*150, 0)
                        self.m_lockNode:addChild(cell)
                    end
                end
                i = i + 1
            end
            local num = #vector
            self.m_lockNode:setPositionX(self.m_lockNode:getPositionX() - num*150/2)
            vector = nil
            vector1 = nil
        end
        self.m_hintText:setString(_lang("118007"))
    else
        if(GeneralManager:call("getInstance"):call("getTotalFreeSkillPoint", self.m_ginfo, self.selectMapIdx) < self.m_info:call("getUpgradeSkillPointNeed")) then
            self.m_updateBtn:setEnabled(false)
            self.m_maxBtn:setEnabled(false)
        else
            self.m_updateBtn:setEnabled(true)
            self.m_maxBtn:setEnabled(true)
        end
    end
end

function GeneralSkillUpdatePopUpView:saveSkill(abilityId, skillId, mapIdx) --void|str,str,int
    local generals = GlobalData:call("shared"):getProperty("generals")
    if table.nums(generals) <= 0 then
        return
    end
    
    -- local m_info = table.firstvalue(generals)
    -- map<std::string, map<std::string, GeneralSkillInfo*>>::iterator it = m_info:generalSkillMaps[mapIdx].find(abilityId)
    -- if(it == m_info:generalSkillMaps[mapIdx].end()){
    --     return
    -- }

    local m_info = table.firstvalue(generals)
    local superMap = m_info:getProperty("generalSkillMaps") -- std::map<int,std::map<std::string, std::map<std::string, GeneralSkillInfo*>>>
    local it = superMap[mapIdx][abilityId]
    if it == nil then
        return
    end

    local curMapIdx = m_info:getProperty("curMapIdx")
    local uuid = m_info:getProperty("uuid")

    local dict = CCDictionary:create()
    for k, v in pairs(it) do
        local level = v:getProperty("level")
        local source = atoi(CCCommonUtilsForLua:getPropByIdGroup("sk", k, "source"))
        if level ~= 0 and source ~= 3 then -- 排除列王传技能
            dict:setObject(CCInteger:create(level), k)
        end
    end

    Dprint("GeneralSkillUpdatePopUpView:saveSkill mapIdx=", mapIdx, ", curMapIdx=", curMapIdx)
    if mapIdx == curMapIdx then
        GeneralManager:call("getInstance"):call("resetGeneralSkillEffectValue")
    end

    local GeneralSkillSaveCommand = Drequire("game.command.GeneralSkillSaveCommand")
    local cmd = GeneralSkillSaveCommand:create(uuid, abilityId, dict, true, skillId, mapIdx)
    cmd:send()
end

return GeneralSkillUpdatePopUpView


