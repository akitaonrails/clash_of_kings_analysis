--[[ 
    龙穴
 ]]
local DragonCave_New_V2 = class("DragonCave_New_V2", function() return PopupBaseView:create() end )
DragonCave_New_V2.__index = DragonCave_New_V2

local NewDragonCell = class("NewDragonCell", function() return CCTableViewCell:new() end )
NewDragonCell.__index = NewDragonCell

local NewDragonEggCell = class("NewDragonEggCell", function() return cc.Node:create() end )
NewDragonEggCell.__index = NewDragonEggCell

DragonCave_NewViewOwner = DragonCave_NewViewOwner or {}
ccb["DragonCave_NewViewOwner"] = DragonCave_NewViewOwner

local eggClick = false
local actionDuration = 0
local actionCount = 0
local canTouch = true
local Drequire = Drequire

local NewDragonFunc = Drequire("game.NewDragon.NewDragonFunc")
local DragonConfig = require('game.NewDragon.DragonConfig')
local DragonSkinManager = Drequire("game.NewDragon.DragonSkin.DragonSkinManager")
------------------------------------------ DragonCave_New Start --------------------------------------------
function DragonCave_New_V2:create(params)
	local view = DragonCave_New_V2.new()
    Drequire("game.NewDragon.NewDragon_V2.DragonCave_New_V2_ui"):create(view, 1)
	view:initView(params)
  	return view
end

function DragonCave_New_V2:initView(params)
    CCLoadSprite:call("doResourceByCommonIndex", 6, true)
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonSkill_face")
    
    self:setIsHDPanel(true)
    registerTouchHandler(self)
    self:call("setTouchEnabled", true)
    self.m_uuid = params.uuid
    self.m_tagIndex = 5 -- 龙标签 默认为全兵种
    self.m_dragonId = params.baseId
    self._parent = params.parent
    self.m_currentOpenLayer = nil

    LuaScriptGuideController:getInstance():addUI("DragonData_INF_1", self.ui.m_skillBtn)
    LuaScriptGuideController:getInstance():addUI("DragonL_LevelUp_INF_1", self.ui.m_infoBtnbackground)

    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        local size = self.ui.m_bottomNode:getContentSize()
        self.ui.m_bottomNode:setContentSize(cc.size(size.width, size.height - Cocos_iPhoneXBottomSpace))
        self.ui.m_bottomNode:setPositionY(Cocos_iPhoneXBottomSpace)
        self.ui.m_shareBtn:setPositionY(self.ui.m_shareBtn:getPositionY() - Cocos_iPhoneXBottomSpace)
    end
    self.ui.m_propName:setString(getLang("4200149"))
    --取消分享按钮
    self.ui.m_shareBtn:setVisible(false)
    self.ui.m_sprTag:setVisible(false)
    self:createIntimacyClipNode()
	self.animationManager = ccb["DragonCave_NewViewOwner"]["mAnimationManager"]
    self:refreshView()
    
    if self.m_uuid ~= "" then
        DragonActiveSkillManagerNew.getInstance():reqDataAI(self.m_uuid)
    end
        
    if CCCommonUtilsForLua:call("isIosAndroidPad")then
        self.ui.m_moveNode:setPositionY(self.ui.m_moveNode:getPositionY()+80)
        self.ui.m_propInfoNode:setPositionY(280)
    end
    if isFunOpenByKey("dragon_feature_show") then
        self.ui.m_nodeGet:setPositionY(320)
    end
    self.m_dragonInfo = {}
    self.m_dragonIndexTbl = {}
    self:getDragonUnLockData()
    self.m_pos = self:getDragonIndex()
    self:initDragonTbl()
    self:initLayout()
    self:showDragonProperty()
    self:setLvProgressInfo()
    self.ui.m_descNode:setVisible(false)

    if CCCommonUtilsForLua:isFunOpenByKey("dragon_skill_model") then
        self.ui.m_changeNode:setVisible(true)
    else
        self.ui.m_changeNode:setVisible(false)
        self.ui.m_skillBtnNode:setPositionX(121)
    end

    if PowerCtrl:getInstance():isOpenDragonPower() then
        self.ui.m_nodePower:setVisible(true)
        self.ui.m_nodePowerOld:setVisible(false)
    else
        self.ui.m_nodePower:setVisible(false)
        self.ui.m_nodePowerOld:setVisible(true)
    end
    self:setGreenHide()
end

function DragonCave_New_V2:getDragonUnLockData()
    local XmlData = CCCommonUtilsForLua:getGroupByKey("dragon_new")
    self.dragonItemIdData = {}
    for k,v in pairs(XmlData or {}) do
        if v.nextLevelItemId == nil then
            self.dragonItemIdData[#self.dragonItemIdData+1] = {itemId = v.id,baseId = v.base_id}
        end
    end
end

-- 龙主界面增加部分属性
function DragonCave_New_V2:showDragonProperty()
    self.ui.m_dragonInfo:setVisible(false)
    self.ui.m_nodeFeature:setVisible(false)
    if CCCommonUtilsForLua:isFunOpenByKey('dragon_friend_polish') then
        local itemId
        local baseId = self.m_dragonId
        --未解锁
        if self.m_uuid == "" then
            for k,v in pairs(self.dragonItemIdData or {}) do
                if v.baseId == self.m_dragonId then
                    itemId = v.itemId
                    break
                end
            end
        else
            --已解锁，显示当前等级的
            local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
            if dragonInfo then                
                itemId = dragonInfo:call("getItemId")
                baseId = dragonInfo:call("getBaseId")
            else
                return
            end
        end

        -- 龙特性
    --   

        if  isFunOpenByKey("dragon_feature_show") and self.ui.m_speedNode:isVisible() == false and string.isNilOrEmpty(baseId) == false then
            self.ui.m_nodeFeature:setVisible(true)
           
            
            local featureIcon = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",baseId,"feature_icon")
            if string.isNilOrEmpty(featureIcon) == false then
                local sf = CCLoadSprite:call("getSF", string.format("%s.png", featureIcon))
                self.ui.m_sprFeatureIcon:setSpriteFrame(sf)
                self.ui.m_sprFeatureIcon:setVisible(true)
            else
                self.ui.m_sprFeatureIcon:setVisible(false)
            end
            
            self.ui.m_nodeFeatureArmy:removeAllChildren()
            local featureArmy = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",baseId,"feature_army")
            if string.isNilOrEmpty(featureArmy) then
                self.ui.m_labelFeatureArmy:setVisible(false)
            else
                self.ui.m_labelFeatureArmy:setVisible(true)
                local x = 0
                for i,v in ipairs(string.splitNSep(featureArmy, ";") or {}) do
                    local icon = CCLoadSprite:createSprite(string.format("Icon_army_type%s.png", v))
                    CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 40)
                    icon:setPositionX(x)
                    self.ui.m_nodeFeatureArmy:addChild(icon)
                    x = x + 33
                end
            end

            local featureName = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",baseId,"feature_talent_name")
            local featureDesc = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",baseId,"feature_talent_desc")

            local viewSize = self.ui.m_nodeDesc:getContentSize()
            if self.m_scrollView == nil then
                self.m_scrollView = cc.ScrollView:create()
                self.m_scrollView:setViewSize(viewSize)
                self.m_scrollView:ignoreAnchorPointForPosition(true)
                self.m_scrollView:setDirection(1)
                self.m_scrollView:setClippingToBounds(true)
                self.m_scrollView:setBounceable(true)
                self.ui.m_nodeDesc:addChild(self.m_scrollView)
                self.nodeList = CCNode:create()
                self.m_scrollView:addChild(self.nodeList)
            end
            self.nodeList:removeAllChildren()
            if string.isNilOrEmpty(featureName) == false then
                local listName = string.splitNSep(featureName, ";")
                local listDesc = string.splitNSep(featureDesc, ";")
                local text = ""
                for i,v in ipairs(listName or {}) do
                    text = string.format("%s<c ffc057ff>%s: <c a0a0a0ff>%s\n", text, getLang(v), getLang(listDesc[i]))
                end
                text = string.format("<s 20>%s", text)
                local label = IFHyperlinkText:call("create", text, cc.size(viewSize.width, 0))
                label:setAnchorPoint(ccp(0, 1))
                self.nodeList:addChild(label)
                local height = label:getContentSize().height

                self.nodeList:setPositionY(height)
                self.m_scrollView:setContentSize(cc.size(viewSize.width, height))
                self.m_scrollView:setContentOffset(cc.p(0, viewSize.height - height))
            end


        end

        if itemId == nil then
            return
        end
        
        local attack_xml = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "attack"))
        local critRate_xml = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "crit_rate"))
        local critDamage_xml = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "crit_damage"))
        if self.m_uuid == "" then
            --9200433=攻击力
            self.ui.m_AttackLabel:setString(string.format("%s: %s (MAX)", getLang("9200433"), CC_CMDITOA(attack_xml)))

            --4200056=龙暴击几率         
            self.ui.m_DoubleLabel:setString(string.format("%s: %s%% (MAX)", getLang("4200056"), CC_CMDITOA(critRate_xml)))
            
            --4200057=龙暴击伤害         
            self.ui.m_ValueLabel:setString(string.format("%s: %s%% (MAX)", getLang("4200057"), CC_CMDITOA(critDamage_xml)))
        else
            --9200433=攻击力
            attack_xml = attack_xml + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhancePlus)
            attack_xml = attack_xml + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhance)
            self.ui.m_AttackLabel:setString(string.format("%s: %s", getLang("9200433"), CC_CMDITOA(attack_xml)))

            --4200056=龙暴击几率
            critRate_xml = critRate_xml + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
            self.ui.m_DoubleLabel:setString(string.format("%s: %s%%", getLang("4200056"), CC_CMDITOA(critRate_xml)))
            
            --4200057=龙暴击伤害
            critDamage_xml = critDamage_xml + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritDamageEnhance)
            self.ui.m_ValueLabel:setString(string.format("%s: %s%%", getLang("4200057"), CC_CMDITOA(critDamage_xml)))
        end
    end
end

function DragonCave_New_V2:setLvProgressInfo()
    if self.m_uuid == "" then
        self.ui.m_progressNode:setVisible(false)
        return
    end
    local dragonInfo = DragonController:call("getDragonInfoByUuid",self.m_uuid)
    if dragonInfo == nil then return end
    self.ui.m_progressNode:setVisible(true)
    local totalExp = atoi(CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "exp"))
    local exp = dragonInfo:call("getExp")
    local pro = 0
    if totalExp > 0 then
        pro = exp / totalExp
        pro = math.min(1, pro)
    end
    self.ui.m_expToLvLabel:setString(string.format("%d/%d", exp, totalExp))
    self.ui.dy_expBar:setScaleX(pro)
end

function DragonCave_New_V2:getDragonIndex( )
    self.m_dragonData = self._parent.m_dragonData
    local index = 1
    self.m_dragonInfo={}
    for k,v in pairs(self.m_dragonData or {}) do
        local baseId = v.info.baseId
        if baseId == self.m_dragonId then
            index = k
        end
        self.m_dragonInfo[#self.m_dragonInfo+1] = {dragonId = baseId,obtain = v.info.obtain,uuid = v.info.uuid,baseInfo = v.info.baseInfo}      
    end
    return index
end

--重组数组顺序，锁定当前龙顺序为第一个
function DragonCave_New_V2:initDragonTbl()
    local size = #self.m_dragonInfo
    self.m_dragonIndexTbl = {}
    if size <= 1 then
        self.m_dragonIndexTbl = {1}
        return
    end

    local dx = self.m_pos - 1

    for k,v in pairs(self.m_dragonInfo) do
        local index = k + dx
        if index > size then
            index = index - size
        end
        self.m_dragonIndexTbl[#self.m_dragonIndexTbl+1] = index
    end
end

function DragonCave_New_V2:changeTabInfo(index)
    if index <= 0 or index > #self.m_dragonInfo then
        index = 1
    end
    self.m_tagIndex = 5
    local info = self.m_dragonInfo[self.m_dragonIndexTbl[index]]
    --已解锁
    if info.obtain == 1 and info.uuid ~="" then
        self.m_uuid = info.uuid
        self.m_dragonId = info.dragonId
        self:refreshView()
    else    --未解锁
        self.m_dragonId = info.dragonId
        self.m_uuid = ""
        self.m_getMethodId = info.baseInfo.egg_id
        self:refreshUnlockView()
        self.ui.m_dlsNode:setVisible(false)
    end
    self:setLvProgressInfo()
    self.m_pos = index
end

function DragonCave_New_V2:initLayout()
    self.ui.m_dragonNode:setVisible(false)
    local function createFunc(index)
        return NewDragonCell.new():create(self.m_dragonInfo[self.m_dragonIndexTbl[index + 1]],self)
    end

    local function refreshFunc(cell, index)
        cell:refresh(self.m_dragonInfo[self.m_dragonIndexTbl[index + 1]])
    end

    local function cellMoveEvent(cell, index)
        self:changeTabInfo(index + 1)
    end

    local function cellTouchedEvent(cell, index)
    end

    self.m_tableViewList = require("game.utility.TableViewCircle").new({
        size = cc.size(640, 852),
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        -- cellTouchedEvent = cellTouchedEvent,
        cellNum     = #self.m_dragonInfo,
        cellSize    = cc.size(900, 852),
    })
    self.ui.m_dragonList:addChild(self.m_tableViewList)
    self.m_tableViewList:moveNextCell(math.numInRange(self.m_pos - 1, 0, #self.m_dragonInfo - 1), true)
end

function DragonCave_New_V2:createIntimacyClipNode()
    if self.clipNode then
        self.clipNode:removeFromParent()
    end
    self.clipNode = nil
    self.clipNode = CCClipNode:call("create", 240, 204)
    self.clipNode = tolua.cast(self.clipNode, "cc.Node")
    self.clipNode:setAnchorPoint(cc.p(0.5, 0))
    self.clipNode:setContentSize(CCSize(self.clipNode:getContentSize().width, 0))
    self.ui.m_progress:addChild(self.clipNode)

    local spr = CCLoadSprite:call("createSprite", "dragonHeartFull.png")
    spr:setScale(1.5)
    spr:setAnchorPoint(cc.p(0.5, 0))
    spr:setPosition(cc.p(self.clipNode:getContentSize().width / 2, 0))
    self.clipNode:addChild(spr)

    self.intimacyParNode = cc.Node:create()
    local line = CCLoadSprite:call("createSprite", "dragonHeartLine.png")
    line:setAnchorPoint(cc.p(0.5, 1))
    self.intimacyParNode:addChild(line)
    for i=0,1 do
        local par = ParticleController:call("createParticle", "DragonHeartUI_"..tostring(i))
        self.intimacyParNode:addChild(par)
    end
    self.clipNode:addChild(self.intimacyParNode)
    self.intimacyParNode:setPosition(cc.p(self.clipNode:getContentSize().width / 2, 0))
end

function DragonCave_New_V2:setGreenHide()
    
    if isFunOpenByKey("onNostalgicDragon") then 
        self.ui.m_pNode42:setVisible(false)
        self.ui.m_AttackLabel:setVisible(false)
        self.ui.m_AimLabel:setVisible(false)
        self.ui.m_DoubleLabel:setVisible(false)
        self.ui.m_ValueLabel:setVisible(false)
        self.ui.m_propName:setVisible(false)
        
        self.ui.m_pNodeButtonInfo1:setVisible(true)
        self.ui.m_pNodeButtonInfo:setVisible(false)
    end 
end 
function DragonCave_New_V2:refreshUnlockView()
    self.m_skillTbl = {}
    self.m_skillLvTbl = {}
    self.m_nameTbl = {}
    self.m_descTbl = {}
    self.ui.m_descNode:setVisible(false)
    self.ui.m_bottomNode:setVisible(false)
    self.ui.m_levelUpNode:setVisible(false)
    self.ui.m_unLockNode:setVisible(true)
    self.ui.m_powerNode:setVisible(false)
    self.ui.m_speedNode:setVisible(false)
    self.ui.m_upLevelNode:setVisible(false)
    self.ui.m_talentRedPoint:setVisible(false)
    self.ui.m_upLevelNode:setVisible(false)
    self.ui.m_titleTxt:setString(CCCommonUtilsForLua:call("getNameById", self.m_dragonId))
    self.ui.m_sprTag:setVisible(false)
   
    
    if self.m_fromShare == 1 then
        self.m_skillTbl = string.split(self.m_skill, "|")
        self.m_skillLvTbl = string.split(self.m_skillLv, "|")
        if #self.m_skillLvTbl < #self.m_skillTbl then
            for i=#self.m_skillLvTbl,#self.m_skillTbl do
                self.m_skillLvTbl[i] = 1
            end
        end
    else
        local skill = CCCommonUtilsForLua:call("getPropById", self.m_dragonId, "skill")
        self.m_skillTbl = string.split(skill, "|")

        for i=1,#self.m_skillTbl do
            self.m_skillLvTbl[i] = atoi(CCCommonUtilsForLua:call("getPropById", self.m_skillTbl[i], "init_lv"))
        end
    end
    local data = {}
    for i=1,#self.m_skillTbl do
        data[#data +1] = { skillId = self.m_skillTbl[i], rootView = self}
    end

    self.ui:setTableViewDataSource("m_pTableView36", data)

    if #self.m_skillTbl > 4 then
        self.ui.m_moreNode:setVisible(true)
    end

    for i=1,#self.m_skillTbl do
        local name = CCCommonUtilsForLua:call("getPropById", self.m_skillTbl[i], "name")
        self.m_nameTbl[i] = getLang(name)

        local desc = CCCommonUtilsForLua:call("getPropById", self.m_skillTbl[i], "desc_long")
        local descNum = DragonController:getDragonSkillDescValue(self.m_skillTbl[i], tonumber(self.m_skillLvTbl[i]))

        self.m_descTbl[i] = getLang(desc, descNum)
    end
    self.ui.m_civilizationTypeLabel:setString("")
    self.ui.m_civilizationTypeLabel:getParent():setVisible(true)
    local str = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", self.m_dragonId, "reputation_condition")
    if str ~= "" then
        local t = string.split(str, ";")
        if #t == 2 then
            needType = math.tonumber(t[1])
            local needLevel = math.tonumber(t[2])
            local curType = CivilizationController:getCivilizationType()
            local curLevel = CivilizationController:getCurCivilizationPrestigeLevel()  -- 当前文明等级
            local civData = CivilizationController:getCivilizationXMLData()    -- 文明数据
            local needName = ""
            if civData and civData[needType] then
                needName = getLang(civData[needType].name) -- 文明名称
            end
            local levelData = CivilizationController:getReputationLevelDatabyLevel(needLevel)
            local needLevelName = ""
            if levelData and levelData.dialog then
                needLevelName = getLang(levelData.dialog) -- 等级名字
                if levelData.value then
                    needLevelName = needLevelName .. getLang(levelData.value)
                end
            end
            needName = needName..needLevelName
            self.ui.m_civilizationTypeLabel:setString(needName)
        else
            self.ui.m_civilizationTypeLabel:getParent():setVisible(false)
        end
    else
        self.ui.m_civilizationTypeLabel:getParent():setVisible(false)
    end
    --刷新属性
    self:showDragonProperty()
end

function DragonCave_New_V2:refreshPower()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil or self.m_uuid == "" then
        return
    end

    if PowerCtrl:getInstance():isOpenDragonPower() then
        local power = DragonController:getSingleDragonPower(dragonInfo)
        self.ui.m_lblPower:setString(CC_CMDITOA(power))
        self.ui.m_sprPower:setPositionX(self.ui.m_lblPower:getPositionX() - self.ui.m_lblPower:getContentSize().width/2 - 10)
    else
        self.ui.m_powerTxt:setString(getLang("164430", CC_CMDITOA(dragonInfo:call("getPower"))))
    end
end

function DragonCave_New_V2:refreshView()
    self.ui.m_bottomNode:setVisible(true)
    self.ui.m_levelUpNode:setVisible(true)
    self.ui.m_unLockNode:setVisible(false)
    if DragonController:call("getIntimacyTipsFlagByUuid", self.m_uuid) then
        self.ui.m_intimacyTipBG:setVisible(true)
        self.animationManager:runAnimationsForSequenceNamed("Default Timeline")
    end

    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil or self.m_uuid == "" then
        self.ui.m_speedNode:setVisible(false)
        self.ui.m_upLevelNode:setVisible(false)
        self.ui.m_talentRedPoint:setVisible(false)
        self.ui.m_powerNode:setVisible(false)
        self.ui.m_upLevelNode:setVisible(false)
        return
    end
   
    if CCCommonUtilsForLua:isFunOpenByKey("one_key_load_tag") then
        local tagId =  dragonInfo:call('getTagId')
        self:refreshTag(tagId)
    end
   
    self.ui.m_powerNode:setVisible(true)
    local name = dragonInfo:call("getName")
    self.ui.m_titleTxt:setString(getLang(name))
    eggClick = false
    canTouch = true
    self.ui.m_intimacyTipBG:setVisible(false)
    if dragonInfo:call("getState") == DragonState.Hatching then
        self.ui.m_speedNode:setVisible(true)
    else
        self.ui.m_speedNode:setVisible(false)
    end

    --刷新战力
    self:refreshPower()

    local level =  dragonInfo:call("getLevel")
    self.ui.m_levelLabel:setString("Lv."..level)
    self:showDragonProperty()
    local totalIntimacy = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", dragonInfo:call("getItemId"), "friendship"))
    if totalIntimacy > 0 then
        local pro = dragonInfo:call("getIntimacy") / totalIntimacy
        pro = math.min(pro, 1)
        self.clipNode:setContentSize(CCSize(self.clipNode:getContentSize().width, 204 * pro))
        self.intimacyParNode:setPositionY(self.clipNode:getContentSize().height)
        if self.clipNode:getContentSize().height >= 170 or self.clipNode:getContentSize().height < 30 then
            self.intimacyParNode:setVisible(false)
        else
            self.intimacyParNode:setVisible(true)
        end
    else
        self.clipNode:setContentSize(CCSize(self.clipNode:getContentSize().width, 0))
        self.intimacyParNode:setVisible(false)
    end        
    -- 龙语秘典
    self:showDlCode()
    --【awen】龙友好度改百分比
    if CCCommonUtilsForLua:isFunOpenByKey('dragon_friend_polish') then
        if totalIntimacy > 0 then
            self.ui.m_intimacy:setString(string.format('%0.1f%%', math.min(dragonInfo:call("getIntimacy") * 100 / totalIntimacy, 100)))
        else
            self.ui.m_intimacy:setString('0.0%')
        end
    else
        self.ui.m_intimacy:setString(string.format("%d/%d", dragonInfo:call("getIntimacy"), totalIntimacy))
    end
    
    self.ui.m_talentBtnNode:setVisible(isFunOpenByKey("dragon_talentskill"))
    self.ui.m_talentTxt:setString(getLang("169619"))    -- 169619=天赋

    self.ui.m_upLevelNode:setVisible(false)
    self.ui.m_talentRedPoint:setVisible(false)

    self:updateTalentRedPoint()
    -- 【awen】当前龙是否允许进阶
    if DragonConfig:isUpgradeOpen(dragonInfo:call("getBaseId"), dragonInfo:call("getLevel")) then
        local dragonStage = dragonInfo:call("getGrade")             --当前阶
        local dragonMaxGrade = dragonInfo:call("getMaxGrade")       --当前最大阶
        local dragonExchgGrade = dragonInfo:call("getExchgGrade")   --当前已兑换的阶
        -- 【awen】是否显示升阶按钮：当前龙满足进阶并且还未进阶
        if dragonStage < dragonMaxGrade then
            local _iconFrame =  CCLoadSprite:call("getSF", 'dragon_upgrade_entry.png')
            if _iconFrame then
                self.ui.m_upIcon:setSpriteFrame(_iconFrame)
            end
            self.ui.m_upPaticle:removeAllChildren()
            for i=1,2 do
                local par = ParticleController:call("createParticle", "QueueGlow_"..tostring(i))
                self.ui.m_upPaticle:addChild(par)
            end
            if dragonInfo:call("getState") == DragonState.Normal then
                self.ui.m_upLevelNode:setVisible(dragonStage < dragonMaxGrade)
            end
        end
    end
end

function DragonCave_New_V2:updateTalentRedPoint(  )
    self.ui.m_talentRedPoint:setVisible(false)
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end
    local dragonId = dragonInfo:call("getBaseId")
    if DragonConfig:isUpgradeOpen(dragonId, dragonInfo:call("getLevel")) then
        local dragonStage = dragonInfo:call("getGrade")             --当前阶
        local dragonMaxGrade = dragonInfo:call("getMaxGrade")       --当前最大阶
        local dragonExchgGrade = dragonInfo:call("getExchgGrade")   --当前已兑换的阶
        -- 【awen】如果当前有未分配到天赋点，显示红点
        local point = atoi(DragonActiveSkillManagerNew.getInstance():getTalentPoints(dragonId))
        self.ui.m_talentRedPoint:setVisible(point > 0 or (dragonStage>=dragonMaxGrade) and (dragonExchgGrade < dragonMaxGrade))
    end
end

function DragonCave_New_V2:upgradeGradeCallback(  )
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if DragonConfig:isUpgradeOpen(dragonInfo:call("getBaseId"), dragonInfo:call("getLevel")) then
        local dragonStage = dragonInfo:call("getGrade")             --当前阶
        local dragonMaxGrade = dragonInfo:call("getMaxGrade")       --当前最大阶
        local dragonExchgGrade = dragonInfo:call("getExchgGrade")   --当前已兑换的阶

        -- 【awen】是否显示天赋红点：当前龙已进阶并且未兑换
        if (dragonStage>=dragonMaxGrade) and (dragonExchgGrade < dragonMaxGrade) then
            self.ui.m_upLevelButton:setEnabled(false)
            self._parent:refreshView()--成功升阶，刷新列表，看看是否满足红点显示情况
            local nodeParticle = {self.ui.m_nodeParticle1, self.ui.m_nodeParticle2, self.ui.m_nodeParticle3}
            for i=1,3 do
                for j=1,3 do
                    local particle = callItSelfCallFunc(LuaController, "createParticleForLua", string.format('particle/Collection_expF_%d', j))
                    if nil ~=  particle then
                        if (j==1) then
                            particle:setStartColor(cc.c4f(1.0, 0.77, 0, 1.0))
                            particle:setEndColor(cc.c4f(0, 0, 0, 0))
                            particle:setPositionType(1)
                        elseif (j==2) then
                            particle:setStartColor(cc.c4f(1.0, 0.55, 0, 1.0))
                            particle:setEndColor(cc.c4f(1, 0.96, 0.5, 0))
                            particle:setPositionType(0)
                        else                        
                            particle:setStartColor(cc.c4f(1.0, 0.9, 0, 1.0))
                            particle:setEndColor(cc.c4f(0, 0, 0, 0))
                            particle:setPositionType(1)
                        end

                        particle:setAutoRemoveOnFinish(true)
                        nodeParticle[i]:addChild(particle)

                        local srcNodeX = nodeParticle[i]:getPositionX()
                        local srcNodeY = nodeParticle[i]:getPositionY()
                        local desNodeX = self.ui.m_upLevelNode:getPositionX()
                        local desNodeY = self.ui.m_upLevelNode:getPositionY()
                        -- Dprint('DragonCave_New_V2:upgradeGradeCallback srcNodePos',i, srcNodeX,srcNodeY, desNodeX, desNodeY)
                        local move1 = cc.MoveTo:create(2.5, cc.p(desNodeX - srcNodeX, desNodeY - srcNodeY))
                        local ease1 = cc.EaseExponentialOut:create(move1)
                        local scale1 = cc.ScaleTo:create(0.5, 1.5)

                        local function callback() self.ui.m_upLevelNode:setVisible(false) end
                        local call1 = cc.CallFunc:create(callback)

                        local scale2 = cc.ScaleTo:create(0.5, 1)
                        local desNodeX2 = self.ui.m_talentBtnNode:getPositionX() - self.ui.m_moveNode:getPositionX()
                        local desNodeY2 = self.ui.m_talentBtnNode:getPositionY() - self.ui.m_moveNode:getPositionY()
                        local move2 = cc.MoveTo:create(2.5, cc.p(desNodeX2 - srcNodeX, desNodeY2 - srcNodeY))
                        local ease2 = cc.EaseExponentialOut:create(move2)

                        local function callback2() self.ui.m_talentRedPoint:setVisible(true) end
                        local call2 = cc.CallFunc:create(callback2)
                        local rmv = cc.RemoveSelf:create()

                        particle:runAction(cc.Sequence:create(ease1, scale1, call1, scale2, ease2, call2, rmv))
                    end
                end
            end
        end
    end
end

function DragonCave_New_V2:onEnter()
    UIComponent:call("hideReturnBtn")
    self:call("showCloseBtn", true)
    if self.m_uuid == "" then
        self:refreshUnlockView()
    else
        self:refreshView()
    end
    DragonActiveSkillManager.getInstance():startRequestData()
    registerScriptObserver(self, self.refreshPower, "msg_dragon_refresh_power")
    registerScriptObserver(self, self.refreshView, "msg_dragon_refresh_view")
    registerScriptObserver(self, self.onPopupReturnClick, "msg_dragon_cave_return")
    registerScriptObserver(self, self.upgradeGradeCallback, "DragonCave_New_V2.upgradeGrade")
    registerScriptObserver(self, self.updateTalentRedPoint, "DragonCave_New_V2.talentRedPoint")
    registerScriptObserver(self, self.upgradeGradeCallback, "DragonCave_New.upgradeGrade")
    registerScriptObserver(self, self.setSkillDesc, "dragonPreviewCell_touched")
    gNotifierCenter:listen("MSG_EQUIP_MOVE_CODE", self.upERemoveCodeCallback, self)

    local function refreshParentView()
        self._parent:refreshView()
    end
    local handler = self:registerHandler(refreshParentView)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg_dragon_upgrade_success")

    if self.entry == nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        self.entry = scheduler:scheduleScriptFunc(function() self:onEnterFrame() end, 1.0, false)
    end
    self:onEnterFrame()
    MyPrint("[GUIDE_DBG] DragonCave_New_V2 addUI Equip_Dragon_Spell_Entrance node="..tostring(self.ui.m_pControlButton85))
    if self.ui.m_pControlButton85 then
        LuaScriptGuideController:getInstance():addUI("Equip_Dragon_Spell_Entrance",self.ui.m_pControlButton85)
    else
        MyPrint("[GUIDE_DBG] ERROR: m_pControlButton85 is nil! addUI skipped")
    end

    -- 龙穴第一条龙引导已移至 DragonListNewView 中触发，此处为详情页弹窗，列表cell不可见
    -- if GlobalDataCtr.checkIsGreenServer() and CCCommonUtilsForLua:isFunOpenByKey("dragon_spell") and (tonumber(FunBuildController:call("getBuildLvByType", 431000)) or 0) > 0 then
    --     local scatter = require("unlock_system.UnlockConditionSettingStore").getScatterByName("dragon_spell_unlock_condition")
    --     local  shouldPushGuide = scatter ~= "" and require("unlock_system.UnlockController").getInstance():checkWithDetail({ scatter_spec_detail = scatter })
    --    
    --     if shouldPushGuide then
    --         LuaScriptGuideController:getInstance():push("54073601")
    --     end
    -- end

     registerScriptObserver(self, self.onClickInformation, "Msg_x_dragon_upgrade_UI")
end

function DragonCave_New_V2:onEnterFrame()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if dragonInfo:call("getState") == DragonState.Hatching then
        local now = LuaController:call("getTimeStamp")
        local left = dragonInfo:call("getHatchFinishTime") - now
        local total = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", dragonInfo:call("getBaseId"), "hatch_time"))
        if left <= 0 then
            DragonController:call("updateDragonInfoByUuid", self.m_uuid)
            return
        end

        if total > 0 then
            local pro = 1 - left / total
            pro = math.max(0, pro)
            pro = math.min(1, pro)
            self.ui.m_progressTxt:setString(format_time(left))
            self.ui.m_speedProgress:setScaleX(pro)
        end
    elseif dragonInfo:call("getState") == DragonState.Normal and canTouch == false then
        actionCount = actionCount + 1
        if actionCount >= actionDuration then
            canTouch = true
        end
    end
end

function DragonCave_New_V2:onExit()
    gNotifierCenter:ignore("MSG_EQUIP_MOVE_CODE", self.upERemoveCodeCallback, self)
    unregisterScriptObserver(self, "msg_dragon_refresh_power")
    unregisterScriptObserver(self, "msg_dragon_refresh_view")
    unregisterScriptObserver(self, "msg_dragon_cave_return")
    unregisterScriptObserver(self, 'DragonCave_New_V2.upgradeGrade')
    unregisterScriptObserver(self, 'DragonCave_New_V2.talentRedPoint')
    unregisterScriptObserver(self, 'DragonCave_New.upgradeGrade')
    unregisterScriptObserver(self, "dragonPreviewCell_touched")
    unregisterScriptObserver(self, "Msg_x_dragon_upgrade_UI")
    CCSafeNotificationCenter:unregisterScriptObserver(self,"msg_dragon_upgrade_success")
    if self.entry ~= nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        scheduler:unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    self:call("showCloseBtn", false)
end
-- 刷新标签
function DragonCave_New_V2:refreshTag(id)
    self.ui.m_sprTag:setVisible(true)
    local info = nil
    local xmlData = CCCommonUtilsForLua:getGroupByKey('filter_tag')
	for _,v in pairs(xmlData) do
		if v.id == id then
            info = v
            break
        end
	end
    if id == "0" or id == "" then
        self.ui.m_sprTag:setSpriteFrame(CCLoadSprite:call("loadResource", "icon_onekey_quan1.png"))
    end
    if info == nil then
        return
    end
    self.m_tagIndex = info.index
    self.ui.m_sprTag:setSpriteFrame(CCLoadSprite:call("loadResource", info.pic..".png"))
end
-- 向服务器发送申请标签
function DragonCave_New_V2:sendTag(id)
    utils.requestServer("add.tag",{{"type",CCInteger:create(0)},{"uuid",CCString:create(self.m_uuid)},{"tagId",CCString:create(id)}},nil,function ( tbl )
        local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
        dragonInfo:call("setTagId", tbl.tagId)
        self:refreshTag(tbl.tagId)
    end)
   
end
-- 修改标签
function DragonCave_New_V2:onClickChangeTag()
    local view = Drequire("game.CommonPopup.TagSelectPopUp"):create( 0,function (id)
       self:sendTag(id)
    end,self.m_uuid,self.m_tagIndex)
    PopupViewController:addPopupView(view)
end

function DragonCave_New_V2:onClickInformation()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if dragonInfo:call("getState") ~= DragonState.Normal then
        return
    end
    local nextLevelItemId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", dragonInfo:call("getItemId"), "nextLevelItemId")
    if nextLevelItemId == "" or nextLevelItemId == "0" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164504"))
        return
    end

    local view = Drequire("game.NewDragon.DragonInfo_New"):create({uuid = self.m_uuid})

    if CCCommonUtilsForLua:isFunOpenByKey("dragon_upgrade_interface_switch") then -- 新龙升级界面
        view = Drequire("game.NewDragon.NewDragon_V2.DragonInfoView_New"):create({uuid = self.m_uuid})
        PopupViewController:call("addPopupView",view)
    else
        self.ui.m_layerNode:addChild(view)
        self.m_currentOpenLayer = view
    end   
end

function DragonCave_New_V2:onListShare()
    --[[local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    local name = CCCommonUtilsForLua:call("getNameById", dragonInfo:call("getBaseId"))
    local function shareConfirm()
        local dialog = "164930"
        local msg = getLang(dialog, name)

        if dragonInfo:call("getNickName") ~= "" then
            name = dragonInfo:call("getNickName")
        end
        local dragonSkill = dragonInfo:call("getSkill")
        local skillTbl = string.split(dragonSkill, "|")
        local skillStr = ""
        local skillLevel = ""
        for i=1,#skillTbl do
            local skillInfo = DragonController:call("getDragonSkillInfoByUuid", skillTbl[i])
            if skillInfo ~= nil then
                skillStr = skillStr..skillInfo:call("getItemId")
                skillLevel = skillLevel..tostring(skillInfo:call("getLevel"))
                if i ~= #skillTbl then
                    skillStr = skillStr.."|"
                    skillLevel = skillLevel.."|"
                end
            end
        end

        local param = {
            {
                type = 0,
                text = name,
            },
        }

        local attachmentTbl = {
            description = {
                useDialog = true,
                text = dialog,
                dialogExtra = param
            },
            actionArgs = {
                dragonInfo:call("getBaseId"),
                dragonInfo:call("getItemId"),
                "1",
                CC_CMDITOA(dragonInfo:call("getPower")),
                GlobalData:call("shared"):getProperty("playerInfo"):getProperty("name"),
                name,
                skillStr,
                skillLevel,
            },
        }
        local json = require("CommonLib.dkjson")
        local attachmentId = json.encode(attachmentTbl)

        -- 暂未完成，先注掉
        ChatController:call("getInstance"):call("sendCountryOldChatFromStandalone", channel, 30, msg, dialog, "", attachmentId);
    end

    YesNoDialog:show(getLang("164932", name), shareConfirm)--]]
end

function DragonCave_New_V2:onPopupReturnClick()
    if self.m_currentOpenLayer ~= nil then
        self.m_currentOpenLayer:removeFromParent()
        self.m_currentOpenLayer = nil
        return
    end
    PopupViewController:call("goBackPopupView")
end

function DragonCave_New_V2:OnClickChange()
    if self.m_currentOpenLayer then
        return
    end
    
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    local view = Drequire("game.NewDragon.NewDragon_V2.DragonSkillSwitchView").new(self.m_uuid)
    PopupViewController:addPopupInView(view)
end

function DragonCave_New_V2:OnClickSkill()
    if self.m_currentOpenLayer then
        return
    end
    
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if dragonInfo:call("getState") ~= DragonState.Normal then
        return
    end

    local veiwSize = self:getContentSize()
    if CCCommonUtilsForLua:call("isFunOpenByKey","dragon_new_ui_switch") then
        --新版的技能吞噬界面
        local view = myRequire("game.NewDragon.NewDragon_V2.DragonSkillTblView"):create(self.m_uuid, veiwSize)
        self.ui.m_layerNode:addChild(view)
        self.m_currentOpenLayer = view
        return
    else
        if CCCommonUtilsForLua:call("isFunOpenByKey", "dragon_skill_one_key_swallowed") then 
            --旧版的一键吞噬界面
            local view = myRequire("game.NewDragon.NewDragonSkillView"):create({uuid = self.m_uuid}, veiwSize)
            self.ui.m_layerNode:addChild(view)
            self.m_currentOpenLayer = view
        else
            --老版的技能升级界面
            local view = myRequire("game.NewDragon.DragonSkill_New"):create({uuid = self.m_uuid}, veiwSize)
            self.ui.m_layerNode:addChild(view)
            self.m_currentOpenLayer = view
        end
    end
end

function DragonCave_New_V2:OnClicktalent(  )
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if dragonInfo:call("getState") ~= DragonState.Normal then
        return
    end

    -- 【awen】是否使用新天赋
    local isUseNew = false
    if CCCommonUtilsForLua:call("isFunOpenByKey", "new_dragon_talentskill") then
        local dragonId = dragonInfo:call("getBaseId")
        if DragonConfig:isUpgradeOpen(dragonId, dragonInfo:call("getLevel")) then
            local dragonStage = dragonInfo:call("getGrade")             --当前阶
            local dragonMaxGrade = dragonInfo:call("getMaxGrade")       --当前最大阶

            isUseNew = dragonStage>=dragonMaxGrade
        end
    end

    if isUseNew then
        local DragonTalentView = Drequire("game.NewDragon.DragonTalentView")
        local view = DragonTalentView:create(self.m_uuid, self)
        PopupViewController:call("addPopupInView", view)
    else
        local DragonActiveSkillView = myRequire("game.NewDragon.DragonActiveSkillView")
        local view = DragonActiveSkillView.create(self.m_uuid, self)
        --dump(view, "view is: ")
        --PopupViewController:call("addPopupInView", view)
        local winsize = cc.Director:getInstance():getIFWinSize()
        local dh = winsize.height - 852
        if CCCommonUtilsForLua:call("isIosAndroidPad") then
            dh = winsize.height - 2048
            dh = dh / 2.4
        end
        if view then
            view:setPositionY(dh)
            self.ui.m_layerNode:addChild(view)
            self.m_currentOpenLayer = view
        end
    end
    
end

function DragonCave_New_V2:onClickIntimacy()
    if self.m_currentOpenLayer then
        return
    end

    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    if dragonInfo:call("getState") ~= DragonState.Normal then
        return
    end

    local viewSize = self:getContentSize()
    local view = myRequire("game.NewDragon.DragonFriendly_New"):create({uuid = self.m_uuid}, viewSize)
    self.ui.m_layerNode:addChild(view)
    self.m_currentOpenLayer = view
end

function DragonCave_New_V2:OnClickSpeed()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    PropSpeedupView:call("show", 1, 0, 0, 3, DragonController:call("getDragonIndexByUuid", self.m_uuid), dragonInfo:call("getHatchFinishTime"))
end

function DragonCave_New_V2:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_dragonNode, x, y) then
        return true
    end
    return false
end

function DragonCave_New_V2:onTouchMoved(x, y)
end

function DragonCave_New_V2:onTouchEnded(x, y)
    -- if isTouchInside(self.ui.m_dragonNode, x, y) then
    --     if self.m_dragonEgg and not eggClick then
    --         self:showBornAnimation()
    --         return
    --     end

    --     if self.m_dragon3dModel and canTouch then
    --         self:showClickAnimation()
    --         return
    --     end
    -- end
end

--打开龙属性详情界面
function DragonCave_New_V2:onClickDetail()
    local veiwSize = self:getContentSize()
    local view = myRequire("game.NewDragon.NewDragon_V2.DragonBuffView"):create(self.m_uuid,veiwSize)
    self.ui.m_layerNode:addChild(view)
    self.m_currentOpenLayer = view
end

function DragonCave_New_V2:onLeftClick()
    if (self.m_tableViewList and self.m_pos) then
        local index = self.m_pos - 2
        self.m_tableViewList:getContainer():stopAllActions()
        self.m_tableViewList:moveNextCell(index, false)
    end
end

function DragonCave_New_V2:onRightClick()
    if (self.m_tableViewList and self.m_pos) then
        local index = self.m_pos
        self.m_tableViewList:getContainer():stopAllActions()
        self.m_tableViewList:moveNextCell(index, false)
    end
end
function DragonCave_New_V2:onChooseCodeClick()
    local data = {
        uuid = self.m_uuid,
        boodUid = self.m_dragonSpellBook
    }
    local view = Drequire("game.CommonPopup.DLSCode.ui.DLSCodePopup"):create(data)
    PopupViewController:addPopupView(view) 
end

-- 【awen】点击进阶按钮
function DragonCave_New_V2:onUpLevelButtonClick(  )
    local view = Drequire("game.NewDragon.DragonAdvancedStageView").create(self.m_uuid)
    PopupViewController:call("addPopupView", view)
end

function DragonCave_New_V2:upERemoveCodeCallback(tbl)
    if tbl then
        local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
        local uuid = tbl.putId == "" and "" or tbl.uuid
        dragonInfo:call('setDragonSpellBook',uuid)
    end
    self:showDlCode()
end

function DragonCave_New_V2:showDlCode()
    if not isFunOpenByKey("dragon_spell") then
        self.ui.m_dlsNode:setVisible(false)
        return
    end
    self.ui.m_dlsNode:setVisible(true)
    self.ui.m_nameLab:setString(getLang("52660820"))
    --self.ui.m_nameNode:setVisible(false)
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    local dragonSpellBook =  dragonInfo:call('getDragonSpellBook')
    if dragonSpellBook ~= "" then
        self.ui.m_dlsEquipNode:setVisible(true)
        local model = DLSCodeController:getInstance():getModel():getBookByUuid(dragonSpellBook)
        if model then
            local progress = math.floor((tonumber(model.curLevel) / tonumber(model.maxLevel))*100)
            local name = model.name == "" and getLang("52660801")..model.index or model.name
            self.ui.m_nameLab:setString(name)
            self.ui.m_progressLab:setString(progress.."%")
        end
        self.ui.m_nameNode:setVisible(true)
    else
        self.ui.m_progressLab:setString("")
        self.ui.m_dlsEquipNode:setVisible(false)
    end

    if PowerCtrl:getInstance():isOpenDragonPower() then
            local power = DragonController:getSingleDragonPower(dragonInfo)
            self.ui.m_lblPower:setString(CC_CMDITOA(power))
            self.ui.m_sprPower:setPositionX(self.ui.m_lblPower:getPositionX() - self.ui.m_lblPower:getContentSize().width/2 - 10)
    end
    
    self.m_dragonSpellBook = dragonSpellBook
end

function DragonCave_New_V2:setSkillDesc(ref)
    if ref == nil then
        return
    end
    local skillId = ref:getCString()
    if self.m_selectSkillId ~= nil and self.m_selectSkillId == skillId then
        self.ui.m_descNode:setVisible(false)
        self.m_selectSkillId = nil
        return
    end
    self.m_selectSkillId = skillId
    local index = -1
    for i=1,#self.m_skillTbl do
        if skillId == self.m_skillTbl[i] then
            index = i
        end
    end
    if index == -1 or index > #self.m_nameTbl or index > #self.m_descTbl then
        return
    end

    self.ui.m_descNode:setVisible(true)

    self.ui.m_skillNameTxt:setString(self.m_nameTbl[index])
    self.ui.m_skillDescTxt:setString(self.m_descTbl[index])
    self.ui.m_skillUnlockTxt:setString("")
    self.ui.m_skillDescTxt:setPositionY(self.ui.m_skillUnlockTxt:getPositionY());
    local height = self.ui.m_skillDescTxt:getContentSize().height + 2;
    self.ui.m_skillDescLine:setPositionY(self.ui.m_skillDescTxt:getPositionY() + height);
    self.ui.m_skillNameTxt:setPositionY(self.ui.m_skillDescLine:getPositionY() + 22);
    self.ui.m_skillDescBg:setContentSize(CCSize(self.ui.m_skillDescBg:getContentSize().width, height + 50));
end

function DragonCave_New_V2:onClickGet()  
    if CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", self.m_dragonId, "reputation_condition") == "" then
        local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        PopupViewController:addPopupView(ItemGetMethodView:create(self.m_getMethodId))
    else
        local str = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", self.m_dragonId, "reputation_condition")
        if str ~= "" then
            local t = string.split(str, ";")
            local needType = math.tonumber(t[1])
            local curType = CivilizationController:getCivilizationType()
            if curType ~= needType then
                CivilizationController:fireCommonEvent("openRaceSettingViewForLua",needType)
            else
                CivilizationController:fireCommonEvent("openPrestigeMainView")
            end            
        end
    end
end

-------------------------NewDragonCell Start-------------------------
function NewDragonCell:create(info,parent)
    self._parent = parent
    self.obtain = info.obtain
    self.baseId = info.dragonId
    self.uuid = info.uuid
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y) 
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else     
            return self:onTouchEnded(x, y)  
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)

    self:initDragonModel()
    return self
end

function NewDragonCell:refresh(info)
    self.obtain = info.obtain
    self.baseId = info.dragonId
    self.uuid = info.uuid
    self:initDragonModel()
end

function NewDragonCell:initDragonModel()
    if self.m_dragon3dModel then
        self.m_dragon3dModel:removeFromParent()
    end
    self.m_dragon3dModel = nil
    if self.m_dragonEgg then
        self.m_dragonEgg:removeFromParent()
    end
    self.m_dragonEgg = nil
    self._parent.ui.m_handGuide:setVisible(false)

    if self.dragonEgg then
        self.dragonEgg:removeFromParent()
    end
    self.dragonEgg = nil

    if self.spr then
        self.spr:removeFromParent()
    end
    self.spr = nil

    if self.obtain == 1 then
        local dragonInfo = DragonController:call("getDragonInfoByUuid", self.uuid)
        if dragonInfo == nil then
            return
        end
        if dragonInfo:call("getState") == DragonState.Normal then
            local actionName = "exploreDaiji"
            local pro = dragonInfo:call("getIntimacy") / math.max(1, dragonInfo:call("getIntimacyTopLimit"))
            if pro < 0.3 then
                actionName = "freeDaiji"
            end

            if not IFDDNodeBase:call("IsDownOk", "scroll_bk") then
                actionName = "daiji"
            end

            local baseId = dragonInfo:call("getBaseId")

            local dragon3dModel
            local skinId = dragonInfo:call("getSkinId")
            if skinId ~= "" then
                dragon3dModel = DragonSkinManager:getSkinSpineModel(skinId,  self._parent:getContentSize().width, actionName)
            else
                dragon3dModel = NewDragonFunc.getDragonTexture(baseId, actionName, self._parent:getContentSize().width, pro)
            end
            
            if dragon3dModel then
                self.m_dragon3dModel = dragon3dModel
                self:addChild(self.m_dragon3dModel)
                self.m_dragon3dModel:setPosition(ccp(self._parent.ui.m_dragonList:getContentSize().width/2, 130))
                local _baseId = atoi(baseId)
                if _baseId == 109006 then
                    self.m_dragon3dModel:setPosition(ccp(self._parent.ui.m_dragonList:getContentSize().width/2 + 60,140))
                elseif _baseId == 109008 then
                    self.m_dragon3dModel:setScale(self.m_dragon3dModel:getScale() / 2)
                elseif _baseId == 109010 then
                    self.m_dragon3dModel:setScale(0.8)
                end
                self:setDragon3dModelPosScale( self.m_dragon3dModel,baseId)
            end
        elseif dragonInfo:call("getState") == DragonState.Hatching or dragonInfo:call("getState") == DragonState.Hatched then
            local packageName = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",dragonInfo:call("getBaseId"), "package_name")           
            local json = DragonController:call("getDragonEggJson", packageName)
            local atlas = DragonController:call("getDragonEggAtlas", packageName)
            if atlas == "Imperial/Imperial_31.atlas" then
                local path = string.format("%sdresource/sk_%s.atlas", cc.FileUtils:getInstance():getWritablePath(), packageName)
                if cc.FileUtils:getInstance():isFileExist(path) then
                    atlas = path
                end
            end
            self.m_dragonEgg = IFSkeletonAnimation:call("create", json, atlas)
            self.m_dragonEgg:setContentSize(CCSize(2000, 2000))
            self.m_dragonEgg:setToSetupPose()
            self.m_dragonEgg:setAnimation(0, "daiji", true)
            self.m_dragonEgg:setPosition(cc.p(self._parent.ui.m_dragonList:getContentSize().width/2 + 17, 150))
            self.m_dragonEgg:setScale(2)
            self:addChild(self.m_dragonEgg)
            self._parent.ui.m_handGuide:setVisible(true)
            --self._parent.ui.m_handGuide动画
            self._parent.animationManager:runAnimationsForSequenceNamed("Untitled_1")
        end
        if not IFDDNodeBase:call("IsDownOk", "dragonCave") then
            return
        end

        local bgPath = "dExploreBgNew.png"
        local sf = CCLoadSprite:call("getSF", bgPath)
        if sf ~= nil then
            self._parent.ui.m_dragonBg:initWithSpriteFrame(sf)
            self._parent.ui.m_dragonBg:setContentSize(sf:getOriginalSize())
        end

        sf = CCLoadSprite:call("getSF", "dragonShadow.png")
        if sf ~= nil then
            local shadow = CCLoadSprite:call("createSprite", "dragonShadow.png")
            shadow:setPosition(ccp(self._parent.ui.m_dragonList:getContentSize().width/2, 110))
            self:addChild(shadow, -1)
        end
    else
        --未解锁
        local packageName = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", self.baseId, "package_name")
        local json = DragonController:call("getDragonEggJson", packageName)
        local atlas = DragonController:call("getDragonEggAtlas", packageName)
        if atlas == "Imperial/Imperial_31.atlas" then
            local path = string.format("%sdresource/sk_%s.atlas", cc.FileUtils:getInstance():getWritablePath(), packageName)
            if cc.FileUtils:getInstance():isFileExist(path) then
                atlas = path
            end
        end
        self.dragonEgg = IFSkeletonAnimation:call("create", json, atlas)
        self.dragonEgg:setScale(1.5)
        self.dragonEgg:setContentSize(CCSize(2000, 2000))
        self.dragonEgg:setToSetupPose()
        self.dragonEgg:setAnimation(0, "daiji", true)                
        self.dragonEgg:setPosition(cc.p(self._parent.ui.m_dragonList:getContentSize().width / 2 + 17, 150))
        self:addChild(self.dragonEgg)

        self.spr = CCLoadSprite:call("createSprite", "daily-icon_kuang2.png")
        self:addChild(self.spr)
        local add_x = -17
        local add_y = 75
        if self.baseId == "109007" then
            add_x = -5
            add_y = 68
        elseif self.baseId == "109008" or self.baseId == "109010" then
            add_x = 0
        end
        self.spr:setPosition(cc.p(self.dragonEgg:getPositionX()+add_x , self.dragonEgg:getPositionY() + add_y))

        local bgPath = "dCaveBgNew.png"
        local sf = CCLoadSprite:call("getSF", bgPath)
        if sf ~= nil then
            self._parent.ui.m_dragonBg:initWithSpriteFrame(sf)
            self._parent.ui.m_dragonBg:setContentSize(sf:getOriginalSize())
        end
    end
end
function NewDragonCell:setDragon3dModelPosScale(model,baseId)
    --龙穴界面上龙大小位置支持配置--
    local cave_modelScale = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",baseId, "cave_modelScale") 
    if cave_modelScale ~= "" then
        model:setScale(tonumber(cave_modelScale))
    end
    local cave_position = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",baseId, "cave_position")   
    if cave_position ~= "" then
        local pos = string.split(cave_position,",")
        if #pos > 1 then
            local x = self._parent.ui.m_dragonList:getContentSize().width/2
            model:setPosition(ccp(x + tonumber(pos[1]),130 + tonumber(pos[2])))
        end
    end
    ----------------------------
end
function NewDragonCell:onTouchBegan(x,y)
    if isTouchInside(self._parent.ui.m_dragonNode, x, y) then
        return true
    end
    return false
end

function NewDragonCell:onTouchMoved(x,y)
end

function NewDragonCell:onTouchEnded(x,y)
    if isTouchInside(self._parent.ui.m_dragonNode, x, y) then
        if self.m_dragonEgg and not eggClick then
            self:showBornAnimation()
            return
        end

        if self.m_dragon3dModel and canTouch then
            self:showClickAnimation()
            return
        end
    end
end

function NewDragonCell:showBornAnimation()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.uuid)
    if dragonInfo == nil then
        return
    end

    if dragonInfo:call("getState") ~= DragonState.Hatched then
        return
    end
    eggClick = true
    self._parent.ui.m_handGuide:setVisible(false)
    self.m_dragonEgg:setAnimation(0, "zhakai", false)
    self.m_dragonEgg:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
    --DragonListNewView:refreshView
    self._parent._parent:refreshView()
end

function NewDragonCell:spineEventHandler(event)
    if event.animation == "zhakai" then
        self.m_dragonEgg:setAnimation(0, "liekai", false)
        self:addBornParticle()
    elseif event.animation == "liekai" then
        self:bornAnimationEnd()
    end

    --lua里注册spine的事件需要调用registerSpineEventHandler,参数event会有一些动画相关的参数，如animation,track,loopCount,evnet
    --通过event的参数去进行相关的操作
    --切记unregisterSpineEventHandler完全无用，不要使用，如果最终想清除注册的事件需要把spinet移除
end

function NewDragonCell:addBornParticle()
    if self.m_dragonEgg == nil then
        return
    end

    for i=0,3 do
        local particle = ParticleController:call("createParticle", "Eggbreake_"..tostring(i))
        particle:setPosition(cc.p(0, 60))
        particle:setAutoRemoveOnFinish(true)
        self._parent.ui.m_dragonNode:addChild(particle)
    end

    local particle1 = ParticleController:call("createParticle", "DragonEgg_0")
    particle1:setPosition(cc.p(135 + self._parent.ui.m_dragonNode:getContentSize().width / 2, 60))
    particle1:setAutoRemoveOnFinish(true)
    self._parent.ui.m_dragonNode:addChild(particle1)

    local particle2 = ParticleController:call("createParticle", "DragonEgg_0")
    particle2:setPosition(cc.p(-90 + self._parent.ui.m_dragonNode:getContentSize().width / 2, 60))
    particle2:setAutoRemoveOnFinish(true)
    self._parent.ui.m_dragonNode:addChild(particle2)
end

function NewDragonCell:bornAnimationEnd()
    if self.m_dragonEgg then
        self.m_dragonEgg:setVisible(false)
    end
    DragonController:call("dragonHatchingFinish", self.uuid)

    --播放完破蛋的动画，添加新生龙,因为cell的刷新放到了移动事件中，所以DragonCave_New_V2:refreshView()中没有刷新cell
    if self.m_dragon3dModel then
        self.m_dragon3dModel:removeFromParent()
    end
    self.m_dragon3dModel = nil
    local actionName = "exploreDaiji"
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.uuid)
    if dragonInfo == nil then
        return
    end

    if not IFDDNodeBase:call("IsDownOk", "scroll_bk") then
        actionName = "daiji"
    end

    local baseId = dragonInfo:call("getBaseId")

    local dragon3dModel 
    local skinId = dragonInfo:call("getSkinId")
    if skinId ~= "" then
        dragon3dModel = DragonSkinManager:getSkinSpineModel(skinId,  self._parent:getContentSize().width, actionName)
    else
        dragon3dModel = NewDragonFunc.getDragonTexture(baseId, actionName, self._parent:getContentSize().width, 1)
    end

    if dragon3dModel then
        self.m_dragon3dModel = dragon3dModel
        self:addChild(self.m_dragon3dModel)
        self.m_dragon3dModel:setPosition(ccp(self._parent.ui.m_dragonList:getContentSize().width/2, 130))
        local _baseId = atoi(baseId)
        if _baseId == 109006 then
            self.m_dragon3dModel:setPosition(ccp(self._parent.ui.m_dragonList:getContentSize().width/2+60,140))
        elseif _baseId == 109008 then
            self.m_dragon3dModel:setScale(self.m_dragon3dModel:getScale() / 2)
        elseif _baseId == 109010 then
            self.m_dragon3dModel:setScale(0.8)
        end
        self:setDragon3dModelPosScale( self.m_dragon3dModel,baseId)
    end
end

function NewDragonCell:showClickAnimation()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.uuid)
    if dragonInfo == nil then
        return
    end

    local actionName = "exploreTouch"
    -- if dragonInfo:call("getExploreState") == DragonExploreState.Resting then
        -- actionName = "freeTouch"
    -- end
    local pro = dragonInfo:call("getIntimacy") / math.max(1, dragonInfo:call("getIntimacyTopLimit"))
    if pro < 0.3 then
        actionName = "freeTouch"
    end

    if not IFDDNodeBase:call("IsDownOk", "scroll_bk") then
        return
    end
    if self.m_dragon3dModel.resource_type == 1 then
        return
    end

    self.m_dragon3dModel:call("setAction", actionName, false)
    actionDuration = self.m_dragon3dModel:call("getActionDurationTime")
    actionCount = 0
    canTouch = false
    SoundController:call("playEffects", "ui_dragon_v5")
end
-------------------------NewDragonCell End-------------------------

return DragonCave_New_V2