-- 【英雄天赋弹出框】

local HeroTalentPopUpView = class("HeroTalentPopUpView", function()
        return PopupBaseView:create()
    end
)
HeroTalentPopUpView.__index = HeroTalentPopUpView
local HeroManager = require("game.hero.HeroManager")

------------------------------------------ HeroTalentPopUpView Start --------------------------------------------

function HeroTalentPopUpView:create( skillId,heroId,canUseTable,nowGroup, params)
    local view = HeroTalentPopUpView.new()
    Drequire("game.hero.NewUI_v2.HeroTalentPopUpView_ui"):create(view, 0)
    if view:initView( skillId,heroId,canUseTable,nowGroup, params) == false then
        return nil
    end
    return view
end

function HeroTalentPopUpView:initView( skillId,heroId,canUseTable,nowGroup, params)
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 5, true)

    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)

        MyPrint("HeroTalentPopUpView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end

    self.m_heroId = heroId
    self.m_skillId = skillId
    self.m_canUseTable = canUseTable
    self.m_nowGroup = nowGroup
    self.m_isUnlock = false


    if params then
        self.m_params = params
    else
        HeroManager.nowSkillId = self.m_skillId
        self.m_params = {}
    end
    self:getSkillInfo()
    return true
end

-- 有传承技能时用新的技能ID显示技能信息，否则用原技能信息
function HeroTalentPopUpView:getSkillInfo()
    local newSkillId = HeroManager.getInheritSkillId(self.m_heroId, self.m_skillId) 
    self.skillInfo = {
        type = CCCommonUtilsForLua:getPropById(newSkillId,"type"),
        name = CCCommonUtilsForLua:getPropById(newSkillId,"name"),
        icon = CCCommonUtilsForLua:getPropById(newSkillId,"icon"),
        ainfo = HeroManager.getActiveSkillInfoById(newSkillId),
        description1 = CCCommonUtilsForLua:getPropById(newSkillId, "description1"),
        description = CCCommonUtilsForLua:getPropById(newSkillId,"description"),
        add = CCCommonUtilsForLua:getPropById(newSkillId,"add"),
        base = CCCommonUtilsForLua:getPropById(newSkillId,"base"),
        type_value = CCCommonUtilsForLua:getPropById(newSkillId,"type_value"),
        frame = CCCommonUtilsForLua:getPropById(newSkillId,"frame"),
        hide_progress_bar = CCCommonUtilsForLua:getPropById(newSkillId,"hide_progress_bar"),
        des_new = CCCommonUtilsForLua:getPropById(newSkillId,"des_new"),
        des_new_value = CCCommonUtilsForLua:getPropById(newSkillId,"des_new_value"),
    }
    self:initLogic()
    self:updateInheritInfo()
end

function HeroTalentPopUpView:updateInheritInfo()

    if CCCommonUtilsForLua:isFunOpenByKey("hero_talent_skill_inheritance") then
        local config = HeroManager.getInheritSkillConfig(self.m_skillId)
        if not table.isNilOrEmpty(config) then
            self.ui.m_inheritBtn:setVisible(true)
            local itemId = config.item_id
            local max_progress = atoi(config.max_progress)
            local info = ToolController:call("getToolInfoByIdForLua", atoi(itemId))
            local count = info ==nil and 0 or info:call("getCNT")
            local inheritSkill = HeroManager.getHeroInheritSkillInfo(self.m_heroId)
            if not table.isNilOrEmpty(inheritSkill) -- 有传承进度的
            and inheritSkill[self.m_skillId] then
                if atoi(inheritSkill[self.m_skillId].level) == 1 then -- 传承完成
                    CCCommonUtilsForLua:setButtonTitle(self.ui.m_inheritBtn, getLang("115018"))
                    self.ui.m_inheritRedPot:setVisible(false)
                else
                    CCCommonUtilsForLua:setButtonTitle(self.ui.m_inheritBtn, getLang("683485"))
                    local progress = atoi(inheritSkill[self.m_skillId].progress)
                    self.ui.m_inheritRedPot:setVisible(count >= max_progress-progress and self.m_isUnlock)
                end
            else -- 无传承进度
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_inheritBtn, getLang("683485"))
                self.ui.m_inheritRedPot:setVisible(count >= max_progress and self.m_isUnlock)
            end
        end
    end
end

function HeroTalentPopUpView:initLogic()
    --技能名
    self.ui.m_titleText:setString(getLang(self.skillInfo.name))

    -- ui.m_descriptionText：技能说明
    local ainfo = self.skillInfo.ainfo
    if nil ~= ainfo and self.skillInfo.description1 ~= "" then
        local realstr = ainfo:getDesStr()
        MyPrint("id realstr ", self.m_skillId, realstr)
        self.ui.m_descriptionText:setString(realstr)
    else
         MyPrint("id description ", self.m_skillId)
        self.ui.m_descriptionText:setString(getLang(self.skillInfo.description))
    end

    -- 线的位置
    --self.ui.m_lineSprite:setPositionY(-140)

    -- 进度条的位置
    --self.ui.m_proNode:setPositionY(-120)

    self.ui.m_picContainer:removeAllChildren()
    -- frame
    if not string.isNilOrEmpty(self.skillInfo.frame) then
        local frame = self.skillInfo.frame ..".png"
        local frameSpr = CCLoadSprite:createSprite(frame)
        self.ui.m_picContainer:addChild(frameSpr)
    end

    -- m_picContainer：图片
    local icon = self.skillInfo.icon .. ".png"
    local iconSpr = CCLoadSprite:createSprite(icon,13)
    iconSpr:setScale(85/iconSpr:getContentSize().width)
    self.ui.m_picContainer:addChild(iconSpr)

    --按钮置灰
    if self.m_params.leftPoint then
        self.leftPoint = self.m_params.leftPoint
        if self.leftPoint <= 0 then
            self.ui.m_updateBtn:setEnabled(false)
            self.ui.m_maxBtn:setEnabled(false)
        end
    
    else
        local m_heroTable = HeroManager.getHeroInfo()
        self.m_heroInfo = m_heroTable[self.m_heroId]
        if self.m_heroInfo.talentPoint == nil then
            self.leftPoint = 0
        else
            self.leftPoint = self.m_heroInfo.talentPoint
        end
        if self.leftPoint <= 0 then
            self.ui.m_updateBtn:setEnabled(false)
            self.ui.m_maxBtn:setEnabled(false)
        end
        
        if self.m_heroInfo.obtain == true then
            if self.m_heroInfo.state == HeroState.Dead or self.m_heroInfo.state == HeroState.Captured then  
                self.ui.m_updateBtn:setEnabled(false)
                self.ui.m_maxBtn:setEnabled(false)
            end
        end
    end

    --判断解锁类型
    local talent = self.m_params.talent or HeroManager.getHeroTalentInfo(self.m_heroId)    
    local decollator = ";"
    local multipe = 1
    if self.m_heroId == SettingListPlayerId then
        decollator = "|"
        multipe = 100
    end

    local useLevel = 0

    --被动解锁完成
    if  0 == tonumber(self.skillInfo.type) 
    and nil ~= self.m_canUseTable[tostring(self.m_skillId)] 
    and HeroManager.isTalentSatisfiedAwakenLevel(self.m_skillId, self.m_heroId) then
        if talent ~= nil and talent[self.m_skillId] ~= nil and talent[self.m_skillId] == tonumber(CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv")) then

            self.ui.m_curRomanNode:setVisible(false)
            --self.ui.m_nextRomanNode:setPositionX(self.ui.m_nextRomanNode:getPositionX() - 60)
            self.ui.m_nextRomanNode:setPositionX(0)
            self.ui.m_proNode:setPositionY(-150)
            self.ui.m_lineSprite:setVisible(false)
            self.ui.m_updateBtn:setVisible(false)
            self.ui.m_maxBtn:setVisible(false)
            self.ui.m_progress:setScaleX(1)
            self.ui.m_nextLVText:setString(CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv"))
            local addNum = self.skillInfo.add
            local addVectors = string.split(addNum, decollator)--"100""100
            local addStr = atoi(addVectors[1])
            if nil ~= addVectors[2] then
                addStr = math.max(tonumber(addVectors[1]),tonumber(addVectors[2]))
            end
            addStr = addStr / multipe
            addStr = addStr * tonumber(CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv"))

            addStr = string.format("%.1f", addStr)
            if 0 == tonumber(self.skillInfo.type_value) then
                addStr = addStr.."%"
            end

            self.ui.m_curProTxt:setString(addStr)
            self.ui.m_curProTxt:setAnchorPoint(cc.p(0.5,0.5))
            self.m_isUnlock = true
            useLevel = tonumber(CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv"))
    else 
            local nowL = 0
            if talent ~= nil and talent[self.m_skillId] ~= nil then
                nowL = tonumber(talent[self.m_skillId])
            end
            useLevel = nowL
            self.ui.m_lvText:setString(tostring(nowL))
            local nextLevle = nowL + 1
            self.ui.m_nextLVText:setString(tostring(nextLevle))

            self.ui.m_progress:setScaleX((nowL + 0.1) / tonumber(CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv")))
            self.ui.m_nextPro:setScaleX(nextLevle / tonumber(CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv")))

            --base add
            local addNum = self.skillInfo.add
            local addVectors = string.split(addNum, decollator)--"100""100
            local addStr = atoi(addVectors[1])
            if nil ~= addVectors[2] then
                addStr = math.max(tonumber(addVectors[1]),tonumber(addVectors[2]))
            end
            addStr = addStr / multipe
        
            addStr = "+"..string.format("%.1f", addStr)
            if 0 == tonumber(self.skillInfo.type_value) then
                addStr = addStr.."%"
            end

            self.ui.m_addTxt:setString(addStr)

            local baseNum = self.skillInfo.base
            local baseVectors = string.split(baseNum, decollator)
            local baseStr = atoi(baseVectors[1])
            if nil ~= baseVectors[2] then
                baseStr = math.max(tonumber(baseVectors[1]),tonumber(baseVectors[2]))
            end
            baseStr = baseStr / multipe
            baseStr = baseStr * nowL
            baseStr = string.format("%.1f", baseStr)
            if 0 == tonumber(self.skillInfo.type_value) then
                baseStr = baseStr.."%"
            end
            self.ui.m_curProTxt:setString(tostring(baseStr))

            CCCommonUtilsForLua:setButtonTitle(self.ui.m_updateBtn, getLang("105445"))
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_maxBtn, getLang("150251"))

        end
    end

    --未解锁
    if nil == self.m_canUseTable[tostring(self.m_skillId)] 
    or not HeroManager.isTalentSatisfiedAwakenLevel(self.m_skillId, self.m_heroId) then
        local condition_awaken_level = CCCommonUtilsForLua:getPropByIdGroup("general_skill", self.m_skillId, "condition_awaken_level")
        local strTips = ""
        if not string.isNilOrEmpty(condition_awaken_level) then
            if atoi(condition_awaken_level) == 0 then
                strTips = getLang("683487")
            else
                strTips = getLang("683493", condition_awaken_level)
            end
            strTips = strTips .. "\n" .. getLang("118007")
        else
            strTips = getLang("118007")
        end
        self.ui.m_hintText:setString(strTips)
        self.ui.m_curRomanNode:setVisible(false)
        self.ui.m_nextRomanNode:setVisible(false)
        self.ui.m_updateBtn:setVisible(false)
        self.ui.m_maxBtn:setVisible(false)
        self.ui.m_proNode:setVisible(false)
        local lockIconVec = {}

        self.ui.m_lineSprite:setPositionY(-50)

        -- position="1;4|2;2|2;6|3;4"         --vectorPosStr[i]
        -- skill="600000|600100|600200|601000" --vectorSkills[i]
        -- relation="600100;600200|601000|601000|600300|"  --vectorRelationStr[i]

        local groupId = self.m_nowGroup

        local skills = CCCommonUtilsForLua:getPropById(groupId, "skill");
        local relationStr = CCCommonUtilsForLua:getPropById(groupId, "relation");

        local vectorSkills = string.split(skills, "|")
        local vectorRelationStr = string.split(relationStr, "|")

        for i,v in ipairs(vectorRelationStr) do
            if vectorRelationStr[i] == self.m_skillId then
                local needSkill = vectorSkills[i]--"600100"

                table.insert(lockIconVec,needSkill)
            else
                local vectorRelationStrSplit = string.split(vectorRelationStr[i], ";")--"600100;600200"
                if #vectorRelationStrSplit > 1 then

                    for k,v in pairs(vectorRelationStrSplit) do
                        if vectorRelationStrSplit[k] == self.m_skillId then

                            local needSkill1 = vectorSkills[i]--"600100"
                            table.insert(lockIconVec,needSkill1)
                        end
                    end
                end
            end
        end

        local picWidth = 150
        for j,k in ipairs(lockIconVec) do
            --bg
            local iconBg = CCLoadSprite:createSprite("BG_jinengkuang_bai.png")
            local iconRBg = CCLoadSprite:createSprite("K_touxiangkuang01.png")
            iconBg:setPositionX((j - 1) * picWidth)
            iconRBg:setPositionX((j - 1) * picWidth)
            self.ui.m_lockNode:addChild(iconBg)
            self.ui.m_lockNode:addChild(iconRBg)
            --CCCommonUtilsForLua:setSpriteGray(iconBg, true);

             --icon
            local icon = CCCommonUtilsForLua:getPropById(tostring(lockIconVec[j]),"icon")..".png"
            local iconSpr = CCLoadSprite:createSprite(icon,13)
            iconSpr:setPositionX( (j - 1) * picWidth)
            iconSpr:setScale(0.8)
            self.ui.m_lockNode:addChild(iconSpr)
            CCCommonUtilsForLua:setSpriteGray(iconSpr, true);

            --label
            local lableStr = "Lv."
            lableStr = lableStr..CCCommonUtilsForLua:getPropById(tostring(lockIconVec[j]),"max_lv")
            local label = cc.LabelTTF:create(lableStr, "Arial", 18)
            label:setPosition(CCPoint((j - 1) * picWidth,-70))  
            self.ui.m_lockNode:addChild(label)

        end
        
        self.ui.m_lockNode:setPositionX(self.ui.m_lockNode:getPositionX() - picWidth / 2 * (#lockIconVec - 1))

        --未解锁增加最大等级加成效果提示
        self.ui.m_descriptionText:setDimensions(300, 0)
        self.ui.m_maxLvTxt:setVisible(true)
        self.ui.m_maxEffectTxt:setVisible(true)
        local maxLevel = CCCommonUtilsForLua:getPropByIdGroup("general_skill", self.m_skillId, "max_lv")
        useLevel = maxLevel
        self.ui.m_maxLvTxt:setString(string.format("Max Lv(%d)", maxLevel))
        local addNum = self.skillInfo.add
        local addVectors = string.split(addNum, decollator)--"100""100
        local addStr = atoi(addVectors[1])
        if nil ~= addVectors[2] then
            addStr = math.max(tonumber(addVectors[1]),tonumber(addVectors[2]))
        end
        addStr = addStr / multipe
        addStr = addStr * tonumber(CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv"))

        addStr = string.format("%.1f", addStr)
        if 0 == tonumber(self.skillInfo.type_value) then
            addStr = addStr.."%"
        end
        self.ui.m_maxEffectTxt:setString(addStr)

    end

    --主动技能解锁完成
    if 0 ~= tonumber(self.skillInfo.type) 
    and nil ~= self.m_canUseTable[tostring(self.m_skillId)] 
    and HeroManager.isTalentSatisfiedAwakenLevel(self.m_skillId, self.m_heroId) then

        --主动技能解锁未完成
        if talent[self.m_skillId] ~= nil and talent[self.m_skillId] == tonumber(CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv")) then

            self.ui.m_curRomanNode:setVisible(false)
            self.ui.m_nextRomanNode:setPositionX(self.ui.m_nextRomanNode:getPositionX() - 100)
            self.ui.m_updateBtn:setVisible(false)
            self.ui.m_maxBtn:setVisible(false)
            self.ui.m_proNode:setVisible(false)
            self.ui.m_nextLVText:setString(CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv"))
            self.m_isUnlock = true
        else
    
            local nowL = 0
            if talent[self.m_skillId] ~= nil then
                nowL = tonumber(talent[self.m_skillId])
            end
            self.ui.m_lvText:setString(tostring(nowL))
            local nextLevle = nowL + 1
            self.ui.m_nextLVText:setString(tostring(nextLevle))
            self.ui.m_proNode:setVisible(false)

            CCCommonUtilsForLua:setButtonTitle(self.ui.m_updateBtn, getLang("105445"))
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_maxBtn, getLang("150251"))

        end
    end

    if self.skillInfo.hide_progress_bar == "1" then
        self.ui.m_maxEffectTxt:setVisible(false)
        self.ui.m_proNode:setVisible(false)
    end

    self:updateMultiValueDes(useLevel)
end

function HeroTalentPopUpView:onTouchBegan(x, y)
    self.touchInX = x
    self.touchInY = y
    return true
end

function HeroTalentPopUpView:onTouchMoved(x, y)
end

function HeroTalentPopUpView:onTouchEnded(x, y)
    if touchInside(self.ui.m_clickArea, self.touchInX, self.touchInY) == false then
        MyPrint("DragonEffectView:onTouchEnded touchInside m_touchNode")
        self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")
    end
end


function HeroTalentPopUpView:onEnter()
    local function onRefresh( ref )
        self:refreshData()
    end
    
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_info_refresh")
    MyPrint("HeroUseItemView:onEnter registerScriptObserver")    

    registerScriptObserver(self, self.getSkillInfo, "MsgHeroSkillInherit")
end

function HeroTalentPopUpView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_refresh")
    unregisterScriptObserver(self, "MsgHeroSkillInherit")
    
end


function HeroTalentPopUpView:onUpdateOneClick()
    if self.m_params.onUpdateClick then
        self.leftPoint = self.leftPoint - 1
        self.m_params.leftPoint = self.leftPoint
        self.m_params.onUpdateClick(self.m_skillId, 1, self)
    else
        HeroManager.activeTalent(tonumber(self.m_heroId),tonumber(self.m_skillId),0)
    end
end

function HeroTalentPopUpView:onUpdateMaxClick()
    if self.m_params.onUpdateClick then
        local max_lv = tonumber(CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv"))
        local cur_lv = self.m_params.talent[self.m_skillId] or 0
        local addLevel = math.min(self.leftPoint, max_lv - cur_lv)
        self.leftPoint = self.leftPoint - addLevel
        self.m_params.leftPoint = self.leftPoint
        self.m_params.onUpdateClick(self.m_skillId, addLevel, self)
    else
        HeroManager.activeTalent(tonumber(self.m_heroId),tonumber(self.m_skillId),1)
    end
end

function HeroTalentPopUpView:onInheritOneClick()
	local view = Drequire("game.hero.Awaken.Inherit.HeroTalentInheritView"):create(self.m_skillId,self.m_heroId)
    PopupViewController:addPopupView(view)
end

function HeroTalentPopUpView:refreshData()
    --按钮置灰
    if self.m_params.leftPoint then
        self.leftPoint = self.m_params.leftPoint
        if self.leftPoint <= 0 then
            self.ui.m_updateBtn:setEnabled(false)
            self.ui.m_maxBtn:setEnabled(false)
        end
    
    else
        local m_heroTable = HeroManager.getHeroInfo()
        self.m_heroInfo = m_heroTable[self.m_heroId]
        self.leftPoint = self.m_heroInfo.talentPoint
        if self.leftPoint <= 0 then
            self.ui.m_updateBtn:setEnabled(false)
            self.ui.m_maxBtn:setEnabled(false)
        end

        if self.m_heroInfo.obtain == true then
            if self.m_heroInfo.state == HeroState.Dead or self.m_heroInfo.state == HeroState.Captured then  
                self.ui.m_updateBtn:setEnabled(false)
                self.ui.m_maxBtn:setEnabled(false)
            end
        end
    end
    
    local talent = self.m_params.talent or HeroManager.getHeroTalentInfo(self.m_heroId)
    local useLevel = 0

    --如果满级关闭
    if talent[self.m_skillId] ~= nil and talent[self.m_skillId] == tonumber(CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv")) then
        useLevel = tonumber(CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv"))
        self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")
    else
    --未满级，修改进度条scale，修改base参数
        local nowL = 0
        if talent[self.m_skillId] ~= nil then
            nowL = tonumber(talent[self.m_skillId])
        end
        useLevel = nowL
        self.ui.m_lvText:setString(tostring(nowL))
        local nextLevle = nowL + 1
        self.ui.m_nextLVText:setString(tostring(nextLevle))

        self.ui.m_progress:setScaleX((nowL + 0.01) / tonumber(CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv")))
        self.ui.m_nextPro:setScaleX(nextLevle / tonumber(CCCommonUtilsForLua:getPropById(self.m_skillId,"max_lv")))

        local decollator = ";"
        local multipe = 1
        if self.m_heroId == SettingListPlayerId then
            decollator = "|"
            multipe = 100
        end
        --base add
        local addNum = self.skillInfo.add
        local addVectors = string.split(addNum, decollator)--"100""100
        local addStr = atoi(addVectors[1])
        if nil ~= addVectors[2] then
            addStr = math.max(tonumber(addVectors[1]),tonumber(addVectors[2]))
        end
        addStr = addStr / multipe
        addStr = "+"..string.format("%.1f", addStr)
        if 0 == tonumber(self.skillInfo.type_value) then
                addStr = addStr.."%"
        end
        self.ui.m_addTxt:setString(addStr)

        local baseNum = self.skillInfo.base
        local baseVectors = string.split(baseNum, decollator)
        local baseStr = atoi(baseVectors[1])
        if nil ~= baseVectors[2] then
            baseStr = math.max(tonumber(baseVectors[1]),tonumber(baseVectors[2]))
        end
        baseStr = baseStr / multipe
        baseStr = baseStr * nowL
        baseStr = string.format("%.1f", baseStr)
        if 0 == tonumber(self.skillInfo.type_value) then
                baseStr = baseStr.."%"
        end
        self.ui.m_curProTxt:setString(tostring(baseStr))--
    end
    
    self:updateMultiValueDes(useLevel)
end

function HeroTalentPopUpView:updateMultiValueDes(useLevel)
    if not string.isNilOrEmpty(self.skillInfo.des_new)
    and not string.isNilOrEmpty(self.skillInfo.des_new_value) then
        local params = {}
        local level = useLevel
        local tblStr = string.split(self.skillInfo.des_new_value, "|")
        for k, v in ipairs(tblStr) do
            local arr = string.split(v, ";")
            local value = atoi(arr[1]) * (level - 1) + atoi(arr[2])
            if arr[3] == "1" then
                value = value .. "%"
            end
            table.insert(params, value)
        end
        self.ui.m_descriptionText:setString(getLang(self.skillInfo.des_new, unpack(params)))
    end
end

return HeroTalentPopUpView
