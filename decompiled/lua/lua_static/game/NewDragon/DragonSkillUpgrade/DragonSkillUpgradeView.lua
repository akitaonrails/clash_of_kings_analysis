-- @Author:fenghaibin 
-- @Date: 2022-08-11
-- @Description: 龙技能升级&强化 主页面

local DragonSkillUpgradeView = class("DragonSkillUpgradeView", PopupBaseView)
local skillExpTable = CCCommonUtilsForLua:getGroupByKey("dragon_skill_exp")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
--品质筛选
local Quality_Filter = {}
--种类筛选
local Kind_Filter = {}
--过滤选项
local S_Filter_Quality_Cnt = 6
local S_Filter_Kind_Cnt = 3
--搜索
local s_show_search_will = false
local s_show_search_now = false
local s_search_clicked = false
local s_search_height = 68
local MAX_STAR = 6
local dragon_exp_tool_ID = 211316
local STREN_PRO_NODE_OFFSET = 60
local specialSKillIds = {
    ["4910252"] = 1
    ,["4910253"] = 1
    ,["4910254"] = 1
    ,["4910255"] = 1
    ,["4910256"] = 1
    ,["4910257"] = 1
}
-- _type : 1是升级，2是强化
function DragonSkillUpgradeView:ctor(param,_type)
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonSkill_face")
    CCLoadSprite:call("doResourceByCommonIndex", 3, true)
    utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillUpgradeView.ccbi",0,nil,true,
    {"onSelectBtnClick","onClickBtnSelectType1","onClickBtnSelectType2","onClickBtnSelectType3","onClickBtnColor1"
    ,"onClickBtnColor2","onClickBtnColor3","onClickBtnColor4","onClickBtnColor5","onClickBtnColor6","onClickBtnAllQuality"
    ,"onClickBtnAllKind","onClickBtnOk","onClickSearch","onClickQuickLv","onClickUpgrade","onAddClick1","onAddClick2"})
	self:initView(param,_type)
end

function DragonSkillUpgradeView:initView(param,_type)
    if _type == nil then _type = 1 end
    self.type = _type
    self.uuid = param.uuid
    self.parent = param.rootView
    self.dragonUuid = param.dragonUuid
    self.ui.m_sprFrame:setVisible(false)

    self:initLang()
    self:initTableView()
    self.ui.m_speCostTxt:setString(getLang('52512403'))
    self.ui.m_expCostTxt:setString(getLang('52512404'))
    self.ui.m_skillAllTIps:setString(getLang("164827"))
    self.ui.m_curLvDes:setString('<' .. getLang('52512400') .. '>')
    self.ui.btn_label_1:setString(getLang("105149"))

    self.expEatPro = 1.0
    self.starOffset = 0
    self.m_curSelectStrenNum = 0
    local dataConfig = DragonController:call("getDragonDataConfig")
    if #dataConfig >= 13 then
        self.expEatPro = tonumber(dataConfig[13])
    end

    self.showPowerAni = false
    self.curPower = 0
    local parent = self.ui.m_nodeFilter:getParent()
    self.ui.m_nodeFilter:retain()
    self.ui.m_nodeFilter:removeFromParent()
    parent:addChild(self.ui.m_nodeFilter)
    self.ui.m_nodeFilter:release()
    self:initSearchNode()
    self:refeshPageData()
    self:refreshView()
    return true
end

function DragonSkillUpgradeView:checkDataRefesh()
    if self.type == 1 then
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
        if skillInfo then
            local skillId = skillInfo:call("getItemId")
            local skillLevel = skillInfo:call("getLevel")
            local maxLevel = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "maxlv"))
            local boost_level = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "boost_level")
            if boost_level ~= "" and skillLevel >= maxLevel then
                self.type = 2
                self:refeshPageData()
            end
        end
    else
        self:refreshStengthInput()
    end
    self.showPowerAni = true
    self:refreshView()
end

function DragonSkillUpgradeView:refeshPageData()
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    if skillInfo == nil then
        return false
    end
    self.ui.m_noSpeNode:setVisible(self.type == 1)
    self.ui.m_strenStarBG:setVisible(self.type == 2)
    self.ui.m_barRoot:setVisible(false)
    --新版强化，界面微调整
    if self.type == 2 then
        self:resetStrenData()
        self:refreshStengthInput()
        if not self.m_hadInitStrenShow then
            self.m_hadInitStrenShow = true
            self.ui.m_titleTxt:setString(getLang("52145709"))
            self.ui.m_strengthNode:setVisible(true)
            self.ui.m_levelSprBg:setVisible(false)
            self.ui.m_levelLabel:setVisible(false)
            -- self.ui.m_proBaseNode:setPositionX(-25)
            self.ui.n_quickBtn:setPositionX(0)
            self.ui.m_upgradeBtn:setPositionX(0)
            self.ui.btn_label:setPositionX(0)

            if DragonManager.checkCustomTimesOpen() then
                self.ui.m_barRoot:setVisible(true)
                local t_v = self.m_tableView.m_tableView
                local o_s = t_v:getViewSize()
                local t_s = cc.size(o_s.width, o_s.height - STREN_PRO_NODE_OFFSET)
                t_v:setViewSize(t_s)
                self.viewSize = t_s
                self.ui.m_maxDesNode:setPositionY(STREN_PRO_NODE_OFFSET)
                self.m_tableView:setPositionY(STREN_PRO_NODE_OFFSET)
            end
        end
    else
        self.ui.m_titleTxt:setString(getLang("164822"))
        self.ui.m_strengthNode:setVisible(false)
    end
    self.m_tableView._saveOriginOffset = true
    self.ui.btn_label:setString(getLang("102104"))
    --本地获取filter设置
    self:getFilterByLocal()
end

function DragonSkillUpgradeView:resetStrenData()
    self.strenExpTbl = {}
    self.haveSkillNum = 0 
    self.costSkillNum = 0
    self:createStrenExpData() 
end

function DragonSkillUpgradeView:initLang()
	LabelSmoker:setText(self.ui.m_gemFilterColor, "9711872")
	LabelSmoker:setText(self.ui.m_labelGemColor0, "119048")
	LabelSmoker:setText(self.ui.m_labelGemColor1, "119047")
	LabelSmoker:setText(self.ui.m_labelGemColor2, "119046")
	LabelSmoker:setText(self.ui.m_labelGemColor3, "119045")
	LabelSmoker:setText(self.ui.m_labelGemColor4, "119044")
	LabelSmoker:setText(self.ui.m_labelGemColor5, "119043")
	LabelSmoker:setText(self.ui.m_gemFilterType, "670071")
	LabelSmoker:setText(self.ui.m_labelSelectType1, "128000")
	LabelSmoker:setText(self.ui.m_labelSelectType2, "128001")
	LabelSmoker:setText(self.ui.m_labelSelectType3, "128002")
	LabelSmoker:setText(self.ui.m_labelGemAllQuality, "139290")
    LabelSmoker:setText(self.ui.m_labelGemAllKind, "139290")
    LabelSmoker:setText(self.ui.m_noSpeItemTxt, "600115")
    LabelSmoker:setText(self.ui.m_ResLabel, "52512402")
    LabelSmoker:setText(self.ui.m_strenNumDes, "9461031")
	ButtonSmoker:setText(self.ui.n_quickBtn, "105149")
	-- ButtonSmoker:setText(self.ui.m_searchBtn, "106227")
	ButtonSmoker:setText(self.ui.m_btnGemOk, "confirm")
end

function DragonSkillUpgradeView:initTableView( )
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end
    delegate.scrollViewDidScroll = function(tab) return self:scrollViewDidScroll(tab) end

    self.ui.m_tableUpgrade:removeAllChildren()
    local size = self.ui.m_tableUpgrade:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    -- self.m_tableView.m_tableView:setBounceable(false)
    self.ui.m_tableUpgrade:addChild(self.m_tableView)
end

function DragonSkillUpgradeView:refreshStengthInput()
    if not DragonManager.checkCustomTimesOpen() then
        self.m_curSelectStrenNum = 1
        return
    end
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    if skillInfo == nil then
        return
    end
    self.ui.m_inputRoot:removeAllChildren()
    local mineUid = PlayerInfoController:getUid()
    local saveStrenNum = cc.UserDefault:getInstance():getIntegerForKey("DragonSkill_StrenNum" .. mineUid, 1)
    saveStrenNum = math.max(saveStrenNum, 1)
    local strenLevel = skillInfo:call("getStrenLevel")
    local skillId = skillInfo:call("getItemId")
    local skill_max_stren_lv = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "boost_level"))
    local curStrenMaxNum = skill_max_stren_lv - strenLevel
    local curSelectStrenNum = math.min(saveStrenNum, curStrenMaxNum)
    self.ui.m_maxStrenNum:setString('/' .. curStrenMaxNum)
    self.m_curSelectStrenNum = curSelectStrenNum

    local curMinStrenNum = curStrenMaxNum == 0 and 0 or 1
    local inputNumber = utils.getExtendClass( 'inputNumber',true ):create({curMinStrenNum, curStrenMaxNum}, nil, curSelectStrenNum)
    inputNumber:setPosition(ccp(50, 0))
    inputNumber.m_editNode:setPositionX(160)
    inputNumber.m_numNode:setPositionX(20)
    inputNumber:getNumberChangeEvent():add(self.onNumberChange,self)
    inputNumber.m_addSpr:setScale(1)
    inputNumber.m_subSpr:setScale(1)
    inputNumber.m_sprBg:setVisible(false)
    -- inputNumber.m_editBox:setFontColor(cc.c3b(255,228,138))
    self.ui.m_inputRoot:addChild(inputNumber)
    self.m_inputNumber = inputNumber
end

function DragonSkillUpgradeView:onNumberChange()
    local curSelectStrenNum = self.m_inputNumber:getNumber()
    if curSelectStrenNum ~= self.m_curSelectStrenNum and self.m_willHaveExp and self.m_willHaveExp > 0 then
        self.haveClick = true
        self:autoSetMaterial2LvUp()
    end
    self.m_curSelectStrenNum = curSelectStrenNum

    local function refreshStrenShow()
        if self.entry then
            unscheduleScriptFunc(self.entry)
        end
        self:setStrenLimitItem()
        self:refreshSkillInfo()
    end
    if self.entry then
        unscheduleScriptFunc(self.entry)
    end
    self.entry = scheduleScriptFunc(self, refreshStrenShow, 0.1, false)
end

function DragonSkillUpgradeView:onCleanup()
    if self.entry then
        unscheduleScriptFunc(self.entry)
    end
end 

function DragonSkillUpgradeView:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.tableData) then
        return
    end
    local luaIdx = idx + 1
    local curShopData = self.tableData
    if luaIdx > #curShopData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.NewDragon.DragonSkillUpgrade.DragonSkillUpgradeCell"):create() 
    end
    cell:refreshCell(curShopData[luaIdx], idx)
    return cell
end

function DragonSkillUpgradeView:numberOfCellsInTableView()
    local data = self.tableData
    return data and math.ceil(#data / 4) or 4
end

function DragonSkillUpgradeView:numberOfGridsInCell()
    return 4
end

function DragonSkillUpgradeView:gridSizeForTable()
    return 150, 120
end

function DragonSkillUpgradeView:getFilterByLocal()
    Quality_Filter = {}
    Kind_Filter = {}

    local mineUid = PlayerInfoController:getUid()
    local quality = cc.UserDefault:getInstance():getStringForKey("DragonQualityFilter" .. mineUid, "1|2|3|4|5|6")
    local kind = cc.UserDefault:getInstance():getStringForKey("DragonKindFilter" .. mineUid, "1|2|3")
    local qSolt = splitString(quality, "|")
    for _, filter in ipairs(qSolt) do
        local k = math.abs(atoi(filter))
        local v = atoi(filter) > 0 and true or false
        Quality_Filter[tostring(k)] = v
    end

    local kSolt = splitString(kind, "|")
    for _, filter in ipairs(kSolt) do
        local k = math.abs(atoi(filter))
        local v = atoi(filter) > 0 and true or false
        Kind_Filter[tostring(k)] = v
    end

    self:refreshFilter()
end

function DragonSkillUpgradeView:saveFilterLocal()
    local qT = {}
    for k, v in pairs(Quality_Filter) do
        local filter = k
        if not v then
            filter = tostring(-1 * atoi(k))
        end

        table.insert(qT, filter)
    end

    local kT = {}
    for k, v in pairs(Kind_Filter) do
        local filter = k
        if not v then
            filter = tostring(-1 * atoi(k))
        end

        table.insert(kT, filter)
    end

    local mineUid = PlayerInfoController:getUid()
    cc.UserDefault:getInstance():setStringForKey("DragonQualityFilter" .. mineUid, table.concat(qT, "|"))
    cc.UserDefault:getInstance():setStringForKey("DragonKindFilter" .. mineUid, table.concat(kT, "|"))
    cc.UserDefault:getInstance():flush()
end

--根据type类型初始化界面
function DragonSkillUpgradeView:refreshView( )
    self.selectSkillTbl={}--选择源技能列表
    self.selectToolTbl={}--选择经验道具列表
    self.materialTbl={} --cmd:升级目标技能要的uuid列表
    self.expToolTbl={}--cmd:升级目标技能选择的经验道具列表
    self.editLock = false --是否不能再增加技能
    self.currentLevel = 0 --保存当前显示等级
    self.currentExp = 0--保存当前显示Exp
    self.m_overExp = false
    self.m_willHaveExp = 0
    self.ui.m_willProgress:setScaleX(0)
    self:generateUpgradeData()
    if self.type == 2 then
        self:setStrenLimitItem()
    end
    self:refreshSkillInfo()
end

--刷新目标技能界面数据
function DragonSkillUpgradeView:refreshSkillInfo(skill_level)
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    if skillInfo == nil then
        return
    end

    local tag = 1234
    local skillId = ""
    local skillLevel = 1
    local strenLevel = 0

    if skillInfo then
        skillId = skillInfo:call("getItemId")
        skillLevel = skillInfo:call("getLevel")
        strenLevel = skillInfo:call("getStrenLevel")
        self.ui.m_curSkillLv:setString("Lv." .. tostring(skillLevel))
    end

    self.m_showWillHave = false
    if nil ~= skill_level then
        if self.type== 1 then
            skillLevel = skill_level
        elseif self.type == 2 then
            strenLevel = skill_level
        end
        self.m_showWillHave = true
    end 
    self.skillName = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "name"))
    local descDialog = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "desc")
    local descNum = DragonController:getDragonSkillDescValue(skillId, skillLevel, true, true)
    local maxLevel = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "maxlv"))
    self.skill_max_level = maxLevel
    local skill_max_stren_lv = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "boost_level"))
    if self.type == 2 then
        self.skill_max_level = skill_max_stren_lv
    end
    local showNextLv = skillLevel == skillInfo:call("getLevel") and math.min(skillLevel + 1, maxLevel) or skillLevel
    local nextNum = DragonController:getDragonSkillDescValue(skillId, showNextLv, true, true)
    local maxNum = DragonController:getDragonSkillDescValue(skillId, maxLevel, true, true)
    self.ui.m_levelLabel:setString("Lv."..skillLevel)

    self.ui.m_skillPicNode:removeAllChildren()
    DragonSkillUtils.createDragonSkillCircleIcon(self.ui.m_skillPicNode, skillId, 130)

    local dragonSkillSuitId = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "dragon_skill_suit_id")
    local dragonSkillSuitIcon = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "dragon_skill_suit_icon")
    if dragonSkillSuitId ~= nil and dragonSkillSuitId ~= "" then
        self.ui.m_nodeSuit:setVisible(true)
        self.ui.m_sprSuit:setSpriteFrame(CCLoadSprite:call("loadResource", dragonSkillSuitIcon .. ".png"))
    else
        self.ui.m_nodeSuit:setVisible(false)
    end

    local power = DragonController:getDragonSkillPower(skillId, strenLevel, skillLevel)
    self.ui.m_lblPower:setString(CC_CMDITOA(power))
    self.ui.m_nodePower:setVisible(power > 0)

    if self.showPowerAni then
        local subPower = power - self.curPower
        PowerCtrl:getInstance():showPowerAni(self, subPower)
    end
    self.showPowerAni = false
    if self.m_showWillHave == false then
        self.curPower = power
    end
    
    local curSelectStrenNum = self.m_curSelectStrenNum
    local curShowNum = descNum
    local canStrength = false
    self.ui.m_curSkillDesc:setString("")
    self.ui.m_nextSkillDesc:setString("")
    local boost_level = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "boost_level")
    local advanced_level =tonumber(luaXmlController:getPropByIdGroup("dragon_skill", skillId, "advanced_level"))
    if boost_level ~= "" and skillLevel >= maxLevel and self.type == 2 then
        local maxStarNodeNum = DragonSkillUtils.getAdvancedLevelUIStar(advanced_level) or tonumber(boost_level)
        --self.ui.m_starNode:setPositionX(-200-15*maxStarNodeNum)
        self.ui.btn_label:setString(getLang("5000030"))--强化
        canStrength = true
        local maxStrenLv = tonumber(boost_level)
        for i = 1, MAX_STAR do
            local starBg = self.ui['m_starBg'..i]
            starBg:setVisible(i <= maxStarNodeNum)
        end
        if strenLevel > 0 and strenLevel <= tonumber(boost_level) then 
            if strenLevel == tonumber(boost_level) then
                canStrength = false                
            end
            self.ui.m_strenStarBG:setVisible(true) 
            self.starOffset = DragonSkillUtils.setProgressTimer(strenLevel,maxStrenLv,maxStarNodeNum,self.ui.m_sprNode)
        end
        local buffTbl = DragonActiveSkillManager.getInstance():processStrenBuff(skillId) or {}
        if #buffTbl ~= 0 then
            local currentBuff = buffTbl[strenLevel]
            for k,v in pairs(currentBuff or {}) do
                if k == descDialog then
                    curShowNum = utils.addTwoPerNum(v,curShowNum)
                end      
            end
            local nextBuff = {}
            if strenLevel + curSelectStrenNum <= #buffTbl then
                nextBuff = buffTbl[strenLevel+curSelectStrenNum]
            end
            if not table.isNilOrEmpty(nextBuff) then
                nextNum = descNum
                for k,v in pairs(nextBuff) do
                    if k == descDialog then
                        nextNum = utils.addTwoPerNum(v,nextNum)
                    end
                end
            end
        end
    end

    self.ui.m_sprFrame:setVisible(atoi(advanced_level) > 0)
      --品阶背景icon
    DragonSkillUtils.setAdvancedLevelBg(self.ui.m_sprFrame, advanced_level)

    local pro = 0
    local willPro = 0
    local exp = skillInfo and skillInfo:call("getExp") or 0
    if self.type == 2 then
        exp = skillInfo:call("getStrenExp")
    end
    local tempExp = exp + self.m_willHaveExp
    if nil ~= skill_level then
        tempExp = self.m_willHaveExp
    end
    if skillLevel >= maxLevel and self.type == 1 then        
        self.editLock = true
    elseif self.type == 2 and strenLevel == self.skill_max_level then
        self.editLock = true
    else
        self.editLock = false
    end
    local totalExp = 1
    local quality = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "quality"))
    self.ui.m_skillName:setString(self.skillName)
    self.ui.m_skillName:setColor(getRGBByQuality(quality+1))
    self.skill_quality = quality
    if self.type == 1 then
        for key,value in pairs(skillExpTable) do        
            if tonumber(value.quality) == quality and tonumber(value.level) == skillLevel then
                totalExp = tonumber(value.exp)
                break
            end
        end
    elseif self.type == 2 and canStrength then
        totalExp = self:getStrenExpWithTimes(curSelectStrenNum)
    end
    if totalExp > 0 then
        pro = exp / totalExp
        willPro = (tempExp) / totalExp
    end
    pro = math.min(1, pro)
    willPro = math.min(1, willPro)

    self.currentLevel = skillLevel
    if self.type == 2 then
        self.currentLevel = strenLevel
    end
    self.currentExp = tempExp
    self.ui.m_willProgress:setScaleX(willPro)
    
    self.m_remainExp = totalExp - exp
    self.ui.m_progressLabel:setString(CC_ITOA_2K(tempExp).."/"..CC_CMDITOA(totalExp))

    if not self.m_showWillHave then
        self.m_curShowNum = tostring(curShowNum)
    end
    self.ui.m_curSkillDesc:setString(getLang(descDialog))
    self.ui.m_nextSkillDesc:setString(getLang(descDialog, tostring(nextNum)))
    local baseEffect = skillInfo:call("getBase")
    local baseEffectTbl = string.splitNSep(baseEffect, '|;')
    if not table.isNilOrEmpty(baseEffectTbl) then
        local subStr = utils.subTwoPerNum( nextNum, self.m_curShowNum )
        subStr = atoi(string.gsub(subStr,"%%",""))
        local strFormat = subStr == math.floor(subStr) and '%0d' or nil
        subStr = DataController.LuaEffectController:getEffectFormatStr(baseEffectTbl[1][1], subStr, strFormat)
        self.ui.m_nextLevelParaLabel:setString(subStr)

        --当前加成
        local curStr = atoi(string.gsub(self.m_curShowNum,"%%",""))
        local curStrFormat = curStr == math.floor(curStr) and '%0d' or nil
        local curStr = DataController.LuaEffectController:getEffectFormatStr(baseEffectTbl[1][1], curStr, curStrFormat)
        self.ui.m_curSkillNum:setString(curStr)
    end
    if self.type == 1 then
        if skillLevel == skillInfo:call("getLevel")  then
            self.ui.m_nextLvDes:setString('<' .. getLang('52512401') .. '>')
        else
            self.ui.m_nextLvDes:setString('<' .. getLang('52512415', showNextLv)..'>')
        end
    else
        self.ui.m_nextLvDes:setString('<' .. getLang('52512415', strenLevel+curSelectStrenNum) .. '>')
    end
    self.ui.m_maxDesNode:setVisible(false)
    self.ui.m_progressLabel:setColor(cc.c3b(255,255,255))
    self.ui.m_curProgress:setVisible(false)
    self.ui.m_willProgress:setVisible(true)
    if skillLevel < maxLevel then
        self.ui.m_upgradeBtn:setEnabled(true)
    elseif not canStrength or self.type ~= 2 then
        if self.m_willHaveExp > 0 
        or not table.isNilOrEmpty(self.expToolTbl) 
        or not table.isNilOrEmpty(self.materialTbl) then
            self.ui.m_upgradeBtn:setEnabled(true)
        else
            self.ui.m_upgradeBtn:setEnabled(false)
        end
        self.ui.m_progressLabel:setString("(Max)")
        self.ui.m_curProgress:setVisible(true)
        self.ui.m_willProgress:setVisible(false)
        -- self.ui.m_progressLabel:setColor(cc.c3b(25,25,23))
        if not self.m_showWillHave then
            self.ui.m_maxDesNode:setVisible(true)
            self.ui.m_nextSkillDesc:setVisible(false)
            self.ui.m_nextLvDes:setVisible(false)
            self.ui.m_strengthNode:setVisible(false)
            self.ui.m_strengthItemNode:setVisible(false)
            self.ui.m_noSpeNode:setVisible(true)
            self.ui.m_label_base:setVisible(false)
        end
    end
    if self.type == 2 then
        local canShowUpdate = tempExp >= totalExp
        self.ui.n_quickBtn:setVisible(not canShowUpdate)
        self.ui.m_upgradeBtn:setVisible(canShowUpdate)
        self.ui.btn_label:setVisible(canShowUpdate)
        if strenLevel ~= self.skill_max_level then
            self.editLock = tempExp >= totalExp
        end
    end
end

--技能升级数据封装
function DragonSkillUpgradeView:generateUpgradeData()
    self.haveSkillNum = 0
    self.m_tableView:setVisible(true)
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    local nowSkillid = ""
    local strenLevel = 0
    if skillInfo ~= nil then
        local skillUuid = skillInfo:call("getUuid")
        local itemId = skillInfo:call("getItemId")

        local quality = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", itemId, "quality"))
        local skillUuid = skillInfo:call("getUuid")
        local born = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", itemId, "born_dragon")
        local level = skillInfo:call("getLevel")
        strenLevel = skillInfo:call("getStrenLevel")
        nowSkillid = itemId
    end
    self.upgradeData = {}
    local totalDragonSkill = DragonController:call("getDragonSkillTotalUuid")
    local needSkillId = self:getStrenCostSkillId()
    for i=1,#totalDragonSkill do
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", totalDragonSkill[i])
        if skillInfo ~= nil then
            local state = skillInfo:call("getState")
            local itemId = skillInfo:call("getItemId")
            local quality = skillInfo:call("getQuality")
            local skillUuid = skillInfo:call("getUuid")
            local isLock = skillInfo:call("getLock")
            local born = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", itemId, "born_dragon") 
            local subtype = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", itemId, "subtype")
            local level = skillInfo:call("getLevel")
            local totalExp = skillInfo:call("getTotalExp")            
            local strenExp = skillInfo:call("getStrenTotalExp")
            totalExp = totalExp + strenExp
            local icon = skillInfo:call("getPic")
            local descDialog = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", itemId, "desc")
            local name = skillInfo:call("getName")
            local boost_condition = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", itemId, "boost_condition")
            local boost_id = ""
            local strenLevel = skillInfo:call("getStrenLevel")

            --根据策划需求，可当作经验龙技能去掉强化等级为0的限制
            if skillUuid ~= self.uuid and DragonSkillState.Idle == tonumber(state) and born == "" then       
                --强化的时候需要消耗的技能
                if itemId == needSkillId and strenLevel == 0 then
                    self.haveSkillNum = self.haveSkillNum + 1
                elseif itemId ~= needSkillId then
                    local nameFilter = true
                    if s_search_clicked then
                        nameFilter = string.find(name, self.m_searchName)
                    end
                    if Quality_Filter[tostring(quality + 1)] and Kind_Filter[subtype] and nameFilter then
                        table.insert(self.upgradeData, 
                        {
                            uuid = skillUuid, 
                            dragonUuid = self.dragonUuid ,
                            quality = quality, 
                            rootView = self, 
                            itemId = itemId,
                            lock = isLock, 
                            level = level,
                            total_exp = totalExp,
                            boost_condition = boost_id, 
                            selectNum = 0,
                            exp_type=0,
                            icon=icon,
                            desc=descDialog,
                            name=name
                        })                    
                    end       
                end         
            end
        end
    end

    self:reSetData() --对相同等级，相同品质的技能书进行整合
    self:setSpecialExpToolsData() --添加背包中的经验道具

    if #self.tableData > 0 then
        function sort(a,b)
            if a.itemId == 211316 and a.itemId ~= b.itemId then
                return false
            end

            --特殊经验技能在前
            local a_isSp = specialSKillIds[a.itemId] or 0
            local b_isSp = specialSKillIds[b.itemId] or 0
            if a_isSp ~= b_isSp then
                return a_isSp < b_isSp
            elseif a_isSp == 0 then   
                local qualityA = tonumber(a.quality) or 0
                local qualityB = tonumber(b.quality) or 0
                return qualityA < qualityB          
            end

            if a.exp_type ~= b.exp_type then
                return a.exp_type < b.exp_type
            end
            
            --只按品质排序
            if a.quality == b.quality then
                return a.level > b.level
            else
                local qualityA = tonumber(a.quality) or 0
                local qualityB = tonumber(b.quality) or 0
                return qualityA < qualityB
            end
        end
        table.sort(self.upgradeData, sort)
        table.sort(self.tableData,sort)
        self:refreshTableView()
        self.ui.m_upgradeBtn:setVisible(true)
    else
        self.m_tableView:setVisible(false)
        --self.ui.m_downNode:setVisible(false)
    end
end

--更改源技能选择数量后计算预升级 exp_type:0 技能书 1:道具
function DragonSkillUpgradeView:selectSkillTools(_itemId,_level,_num,exp_type)
    local willGetExp = self.m_willHaveExp or 0
    if exp_type == 0 then   --技能书  
        for k,v in pairs(self.selectSkillTbl or {}) do                   
            if v.itemId == _itemId and v.level == _level then
                local m_Key = string.join('', v.itemId, ';' , v.level)
                local uuids = self.uuidArr[m_Key] or {}--{{uuid,totalExp},{},{}}
                v.count = math.min(_num,#uuids)
                for i,value in pairs(uuids) do
                    if i > 0 and i <= v.count then
                        local addExp = tonumber(value[2]) * self.expEatPro        
                        willGetExp = willGetExp + addExp
                        table.insert(self.materialTbl,value[1])
                    end
                end
                break
            end
        end
    elseif exp_type == 1 then  --经验道具 
        for k,v in pairs(self.selectToolTbl) do  
            if v.itemId == _itemId then
                local cnt = self.total_exp_tools[tostring(_itemId)].count or 0
                v.count = math.min(_num,cnt)
                local addExp = v.exp * v.count * self.expEatPro
                willGetExp = willGetExp + addExp
                local uid = v.uuid
                local count = v.count
                local itemId = v.itemId
                local originCount = v.originCount
                if count > 0 then
                    local tmp_s = string.join('', uid, ":", count)
                    table.insert(self.expToolTbl, tmp_s)
                end
                break
            end
        end
    end
    self.m_willHaveExp = willGetExp
end

-- 重设选择道具数据，并计算将要获取的经验值刷页面
function DragonSkillUpgradeView:refreshSelectSkillTools(_itemId,_level,_num,exp_type)
    self.materialTbl = {}
    self.expToolTbl = {}
    local willGetExp = 0
    for k,v in pairs(self.selectSkillTbl or {}) do                   
        local m_Key = string.join('', v.itemId, ';' , v.level)
        local uuids = self.uuidArr[m_Key] or {}--{{uuid,totalExp},{},{}}
        if exp_type == 0 and v.itemId == _itemId and v.level == _level then
            v.count = math.min(_num,#uuids)
        end
        for i,value in pairs(uuids) do
            if i > 0 and i <= v.count then
                local addExp = tonumber(value[2]) * self.expEatPro        
                willGetExp = willGetExp + addExp
                table.insert(self.materialTbl,value[1])
            end
        end
    end

    for k,v in pairs(self.selectToolTbl) do  
        if exp_type == 1 and v.itemId == _itemId then  --经验道具 
            local cnt = self.total_exp_tools[tostring(_itemId)].count or 0
            v.count = math.min(_num,cnt)
        end
        local addExp = v.exp * v.count * self.expEatPro
        willGetExp = willGetExp + addExp
        local uid = v.uuid
        local count = v.count
        local itemId = v.itemId
        local originCount = v.originCount
        if count > 0 then
            local tmp_s = string.join('', uid, ":", count)
            table.insert(self.expToolTbl, tmp_s)
        end
    end
    self.m_willHaveExp = willGetExp
    self:refreshTableView()
    self:refreshExpAndProgress()
end

--计算当前某一技能可以用于升级的最大数量 exp_type:0 技能书 1:道具
function DragonSkillUpgradeView:getCanUseSkillMaxNum(_itemId,_level,_num,exp_type,_index,curTempExp)
    curTempExp = curTempExp or 0
    local total_max_exp = 0
    local total_current_exp = self.currentExp + curTempExp
    local res = 0
    --升级
    if self.type == 1 then
        for key,value in pairs(skillExpTable) do
            local xml_level = tonumber(value.level)
            if tonumber(value.quality) == self.skill_quality and xml_level < self.skill_max_level then
                local exp = tonumber(value.exp)
                total_max_exp = total_max_exp + exp
                if tonumber(value.level) < self.currentLevel then
                    total_current_exp = total_current_exp + exp
                end
            end
        end
    elseif self.type == 2 then
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
        if skillInfo == nil then
            return
        end
        total_max_exp = self:getStrenExpWithTimes(self.m_curSelectStrenNum)
    end
    local surplus_exp = total_max_exp - total_current_exp
   
    if exp_type == 0 then
        local m_Key = string.join('', _itemId, ';' , _level)
        local uuids = self.uuidArr[m_Key] or {}--{{uuid,totalExp},{},{}} 
        if specialSKillIds[_itemId] then
            --优先消耗技能类龙焰·密典从高到低品质，经验溢出使用低等级龙焰·密典,2023.2.28
            for index,info in pairs (uuids) do
                if surplus_exp <= 0 then
                    break
                end
                local addExp = tonumber(info[2]) * self.expEatPro
                surplus_exp = surplus_exp - addExp
              
                if surplus_exp < 0 then
                    --经验溢出
                     --找到下一个解锁的龙焰·密典技能
                    local isHaveNext = false
                    local next_idx = _index
                    while next_idx <  #self.tableData do
                        next_idx = next_idx + 1
                        local nextSkill = self.tableData[next_idx]
                        if not nextSkill then
                            break
                        end
                        if not specialSKillIds[nextSkill.itemId] then
                            break
                        end
                        if nextSkill.lock == 0 then
                            isHaveNext = true
                            break
                        end
                    end
                    if isHaveNext then
                        break
                    end
                    
                end
                
                res = res + 1
            end
        else
            for index,info in pairs (uuids) do
                if surplus_exp <= 0 then
                    break
                else
                    local addExp = tonumber(info[2]) * self.expEatPro
                    surplus_exp = surplus_exp - addExp
                    res = res + 1
                end
            end
        end
    elseif exp_type == 1 then
        local tool_exp = -1
        for k,v in pairs(self.selectToolTbl) do            
            if v.itemId == _itemId then
                tool_exp = v.exp
                break
            end
        end
        if tool_exp == nil or tool_exp <= 0 then
            return 0
        end
        
        for i=0, _num do
            if surplus_exp <= 0 then
                break
            else
                local addExp = tool_exp * self.expEatPro
                surplus_exp = surplus_exp - addExp
                res = res + 1
            end
        end
    end
    res = math.min(_num,res)
    return res
end

--刷新进度条等数据
function DragonSkillUpgradeView:refreshExpAndProgress()
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    if skillInfo == nil then
        return
    end
    local skillId = skillInfo:call("getItemId")
    local skillLevel = skillInfo:call("getLevel")
    local strenLevel = skillInfo:call("getStrenLevel")
    local maxLevel = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "maxlv"))
    local boost_level = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "boost_level"))
    local baseExp = skillInfo:call("getExp")
    if self.type == 2 then
        baseExp = skillInfo:call("getStrenExp")
    end
    local quality = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "quality"))
    local currentLv = 0 --预升级等级
    local limitLv = 0 --预升级上限
    if self.type == 1 then--普通升级
        currentLv = skillLevel
        limitLv = maxLevel
    elseif self.type == 2 then--强化
        currentLv = strenLevel
        limitLv = boost_level
    end

    --递归，技能吞噬预览
    local function getWillLvAndExp(nowLv,getExp)
        if nowLv >= limitLv then
            return nowLv,getExp
        end
        if self.type == 1 then
            for key,value in pairs(skillExpTable) do
                if tonumber(value.quality) == quality and tonumber(value.level) == nowLv then
                    if getExp >= tonumber(value.exp) then
                        getExp = getExp - tonumber(value.exp)
                        nowLv = nowLv + 1
                        nowLv,getExp = getWillLvAndExp(nowLv,getExp)
                        break                    
                    end
                end
            end
        elseif self.type == 2 then
            totalExp = self:getStrenExpWithTimes(self.m_curSelectStrenNum, nowLv)
            if getExp > totalExp then               
                return nowLv,getExp --= getWillLvAndExp(nowLv,getExp)        
            end
        end
        return nowLv,getExp
    end
    if currentLv < limitLv and self.m_willHaveExp > 0 then
        if currentLv == 0 and self.type == 1 then 
            currentLv = 1 
        end
        currentLv,self.m_willHaveExp = getWillLvAndExp(currentLv,self.m_willHaveExp + baseExp)
        self:refreshSkillInfo(currentLv)
    else
        self:refreshSkillInfo()
    end    
end

--升级按钮
function DragonSkillUpgradeView:onClickUpgrade(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    if table.isNilOrEmpty(self.tableData) then
        return
    end

    if self.type == 2 and not self:checkCanStren() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9711429"))
        return
    end

    local function doReq()
        self.m_hadInit = false
        if self.type == 1 then
            if #self.materialTbl < 1 and #self.expToolTbl < 1 then
                return
            end

            local showWarnning = false
            for _, uuid in ipairs(self.materialTbl) do
                local skillInfo = DragonController:call("getDragonSkillInfoByUuid", uuid)
                if skillInfo then
                    local skillId = atoi(skillInfo:call("getItemId"))
                    local quality = skillInfo:call("getQuality")
                    --紫色及以上品质且不是龙炎-秘典给警告
                    if quality > 2 and skillId ~= 4906136 
                        and (skillId < 4910252 or skillId > 4910257) then
                        showWarnning = true
                        break
                    end
                end
            end

            local function confirm()
                DragonController:call("upgradeDragonSkillSP", self.uuid, self.materialTbl,self.expToolTbl)
            end

            if showWarnning then
                YesNoDialog:call("showYesNoFun", getLang("41576320"), 
                    cc.CallFunc:create(confirm), getLang("confirm"), 
                    nil, getLang("cancel_btn_label"))
            else
                confirm()
            end
        else
            DragonController:call("strenDragonSkill", self.uuid, self.materialTbl,self.expToolTbl) 
            self:playFlyAction()
            local mineUid = PlayerInfoController:getUid()
            cc.UserDefault:getInstance():setIntegerForKey("DragonSkill_StrenNum" .. mineUid, self.m_curSelectStrenNum)
        end
    end

    local willUseTbl = table.findAll(self.tableData, function(cur)
        return cur.selectNum > 0
    end) 
    if table.isNilOrEmpty(willUseTbl) then
        doReq()
    else
        local params = {
            data = willUseTbl,
            callback = doReq,
            strenNum = self.m_curSelectStrenNum
        }
        local view = Drequire("game.NewDragon.DragonSkillUpgrade.DragonSkillUpgradeConfirm"):create(params)
        PopupViewController:addPopupView(view)
    end
end

function DragonSkillUpgradeView:checkCanStren()
    local totalExp = self:getStrenExpWithTimes(self.m_curSelectStrenNum)
    local tempExp = self.currentExp
    local strenLevel = self.currentLevel
    return tempExp >= totalExp and self.haveSkillNum >= self.costSkillNum 
                    and strenLevel < self.skill_max_level and self.m_strenCostItemEnough
end

function DragonSkillUpgradeView:playFlyAction()
    if  not self.ui.m_strengthItemNode:isVisible() then
        return
    end
    if not self.strengtPar then
        local Utils = Drequire('game.formationTrain.utils.Utils')
        local node = Utils.createParticle('petupgrade_lizituowei1')
        self.strengtPar = node
        self.ui.m_strengthItemNode:addChild(node)
    end
    local fromPos = ccp(0,50)
    self.strengtPar:setVisible(true)

    local toPos = self.ui.m_strengthItemNode:convertToNodeSpace(self.ui.m_sprNode:convertToWorldSpace(cc.p(0,0)))
    toPos.x = toPos.x + self.starOffset
    local moveto = cc.MoveTo:create(0.5, toPos)
    local callFunc = cc.CallFunc:create(function ( ... )
        self.strengtPar:setVisible(false)
        self.strengtPar:setPosition(fromPos)
    end)
    self.strengtPar:stopAllActions()
    self.strengtPar:runAction(cc.Sequence:create(moveto,callFunc))
end

--获取途径
function DragonSkillUpgradeView:onClickGetBtn( )
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("DragonFlame")
    PopupViewController:call("addPopupView", view)
end

function DragonSkillUpgradeView:onEnter(  )
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.checkDataRefesh, "dragonSkill_refresh_view")
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
end

function DragonSkillUpgradeView:onExit()
    unregisterScriptObserver(self, "dragonSkill_refresh_view")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function DragonSkillUpgradeView:reSetData( ... )
    self.lockArrTbl={} --解锁/加锁表 key=itemId;level value="uuid;uuid;uuid..."
    self.tableData = {} --tableCell数据表
    self.uuidArr = {}
    self.selectSkillTbl = {}--选择吞噬材料表
    local tempData = {}
    --唯一识别id,itemId..;..level
    local m_Key
    --计数
    local count
    --强化 --如果是强化技能,只能吞噬指定的技能 boost_condition
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    if skillInfo ~= nil then 
        nowSkillid =  skillInfo:call("getItemId")
    end

    local boost_condition_idTbl = string.split(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", nowSkillid, "boost_condition"),";")
    for k, v in pairs(self.upgradeData or {}) do
        local uuids = ""
        local itemId = v.itemId
        local level = v.level
        local isLock = v.lock
        m_Key = string.join('', itemId, ';' , level)
        if tempData[m_Key] == nil then
            local _count = 1
            v.count = _count
            tempData[m_Key] = v
            self.lockArrTbl[m_Key] = v.uuid
            self.uuidArr[m_Key]={{v.uuid,v.total_exp}}
        else
            local data = tempData[m_Key]
            local _count = data.count + 1
            tempData[m_Key].count = _count
            if isLock == 1 then
                tempData[m_Key].lock = isLock
            end
            self.lockArrTbl[m_Key] = self.lockArrTbl[m_Key]..";"..v.uuid
            table.insert(self.uuidArr[m_Key],{v.uuid,v.total_exp})
        end
    end

    for k,v in pairs(tempData or {}) do
        table.insert(self.tableData,v)
        table.insert(self.selectSkillTbl,{itemId=v.itemId,count=0,level=v.level}) --改表记录每个cell使用数量，默认为0
    end
end

--特殊经验道具直接放入可吞噬列表
function DragonSkillUpgradeView:setSpecialExpToolsData()
    self.total_exp_tools = {} --可供选择的经验道具列表
    self.selectToolTbl = {} --选择的经验道具列表{{itemId,count},{},{}}

    local function insertTblByToolId(itemId)
        local tinfo = ToolController:call("getToolInfoByIdForLua",itemId)
        if tinfo then
            local cnt = tinfo:call("getCNT")
            if cnt > 0 then
                local uid = tinfo:getProperty("uuid")
                local icon = tinfo:getProperty("icon")..".png"
                local des = tinfo:getProperty("des")
                local exp = tonumber(tinfo:getProperty("para2")) or 0
                local name = tinfo:call("getName")
                local level = tinfo:getProperty("limitLv")
                if exp > 0 then
                    self.total_exp_tools[tostring(itemId)] = {
                        exp_type=1,
                        uuid=uid,
                        itemId=itemId,
                        count=cnt,
                        dragonUuid = self.dragonUuid,
                        name=name,
                        desc=des,
                        exp=exp,
                        level = level,
                        icon=icon,
                        lock=0,
                        quality=1,
                        selectNum=0,
                        rootView = self
                    }
                end
            end
        end
    end
    --旧版龙焰密典 211316
    insertTblByToolId(211316)
 
    --新版龙经验道具
    local arr = ToolController:call("getToolIdsByType", ToolItemType.DragonExp_tType)
    local exp_tool_tbl = arrayToLuaTable(arr) or {}
    for k,v in pairs(exp_tool_tbl) do
         insertTblByToolId(tonumber(v)) 
    end

    for k, v in pairs(self.total_exp_tools) do
        table.insert(self.tableData,v)
        table.insert(self.selectToolTbl,{itemId=v.itemId,count=0,exp=v.exp,uuid=v.uuid,originCount=v.count}) --改表记录每个cell使用数量，默认为0
    end
end

--技能强化必备条件
function DragonSkillUpgradeView:setStrenLimitItem() 
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    local skillId = ""
    local strenLevel = 0
    if skillInfo ~= nil then
        local itemId = skillInfo:call("getItemId")
        strenLevel = skillInfo:call("getStrenLevel")
        skillId = itemId
    end

    local curSelectStrenNum = self.m_curSelectStrenNum
    -- 进阶后 消耗道具
    self.m_strenCostItemEnough = true
    self.ui.m_strengthItemNode:setVisible(false)
    local costItemStr = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "stren_cost_item")
    if not string.isNilOrEmpty(costItemStr) then
        local costItmeTbl = string.splitNSep(costItemStr, '|;,')

        local costData = {}
        if curSelectStrenNum > 1 then
            local costItemData = {}
            for i = 1, curSelectStrenNum do
                local tblIdx = strenLevel + i
                tblIdx = tblIdx > #costItmeTbl and #costItmeTbl or tblIdx
                local tmpCost = costItmeTbl[tblIdx]
                for k,v in ipairs(tmpCost) do
                    local itemId = v[1]
                    local costNum = atoi(v[2])
                    costItemData[itemId] = atoi(costItemData[itemId]) + costNum
                end
            end

            for itm_id,itm_cost in pairs(costItemData) do
                table.insert(costData, {itm_id, itm_cost})
            end
        else
            local tblIdx = strenLevel+1
            tblIdx = tblIdx > #costItmeTbl and #costItmeTbl or tblIdx
            costData = costItmeTbl[tblIdx]
        end
        if not table.isNilOrEmpty(costData) then
            self.ui.m_strengthItemNode:setVisible(true)
            self.ui.m_pNodeCostItem2:setVisible(false)
            self.ui.m_pNodeCostItem1:setVisible(false)
            self.m_strenCostData = costData
            local itemsNum = 0
            for k,v in ipairs(costData) do
                itemsNum = itemsNum +1
                local rootNode = self.ui['m_pNodeCostItem'..k]
                if rootNode then 
                    rootNode:setVisible(true)
                end 
            
                local nameLabel = self.ui['m_strCostItem'..k]
                local numLabel = self.ui['m_costItemNum'..k]
                local baseNode = self.ui['m_costSprBase'..k]
                
                local itemId = v[1]
                local costNum = atoi(v[2])
                local itemData = {type = 0, itemId = itemId}
                LibaoCommonFunc.createItemInfoShow(itemData, baseNode, 50, nil, nil, nil, true)
                local currComp = utils.getExtendClass( "currencyComponent" ):create(nil, '3' ,itemId)
                nameLabel:setString(currComp:getName())
                numLabel:setString(CC_ITOA_2K(currComp:getNum())..'/'..CC_CMDITOA(costNum))
                if currComp:getNum() < costNum then
                    self.m_strenCostItemEnough = false
                    numLabel:setColor(cc.c3b(222,25,25))
                else
                    numLabel:setColor(cc.c3b(25,222,25))
                end
            end

            if itemsNum == 1 then 
                self.ui.m_pNodeCostItem1:setPositionX(110)
            end 
        end
    end

    -- 消耗龙技能
    self.ui.m_strPicNode:removeAllChildren() 
    self.ui.m_strTipsLabel:setString("")
    self.ui.m_strNumLabel:setString("")
    local res = {}
    local skillStr = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "stren_cost_skill")
    if skillStr == "" then
        self.ui.m_strengthNode:setVisible(false)
        return
    end
    local tempTbl = string.split(skillStr,"|")
    for i=1,#tempTbl do
        local per_data = tempTbl[i] or ""
        local info = string.split(per_data,";")
        local skillId = info[1]
        local cost = info[2]
        res[#res+1] = {skillId = skillId, cost = cost}
    end

    if strenLevel + curSelectStrenNum <= #res then
        local info = res[strenLevel+1]
        local needId = info.skillId
        local cost = tonumber(info.cost) or 0
        if curSelectStrenNum > 1 then
            for i = 2, curSelectStrenNum do
                local tmp_info = res[strenLevel + i]
                cost = cost + atoi(tmp_info.cost)
            end
        end

        --icon
        local itemData = {type = 2, itemId = needId}
        LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_strPicNode, 50, nil, nil, nil, true)

        --name
        local name = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", needId, "name") 
        self.ui.m_strTipsLabel:setString(getLang(name))   

        --cost
        self.ui.m_strNumLabel:setString(CC_ITOA_2K(self.haveSkillNum).."/"..CC_CMDITOA(cost))
        self.costSkillNum = cost
        if self.haveSkillNum < cost then
            self.ui.m_strNumLabel:setColor(cc.c3b(222,25,25))            
        else
            self.ui.m_strNumLabel:setColor(cc.c3b(25,222,25))
        end
    else
        self.ui.m_strengthNode:setVisible(false)
    end
end

--获取强化技能必需的技能
function DragonSkillUpgradeView:getStrenCostSkillId()
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    local skillId = ""
    local strenLevel = 0
    if skillInfo ~= nil then
        local itemId = skillInfo:call("getItemId")
        strenLevel = skillInfo:call("getStrenLevel")
        skillId = itemId
    end
    local res = {}
    local skillStr = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "stren_cost_skill")
    if skillStr == "" then
        return {}
    end
    local tempTbl = string.split(skillStr,"|")
    if #tempTbl >= strenLevel+1 then
        local info = string.split(tempTbl[strenLevel+1],";")
        return info[1]
    end
end

--强化经验
function DragonSkillUpgradeView:createStrenExpData()
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    local skillId = ""
    local strenLevel = 0
    if skillInfo ~= nil then
        local itemId = skillInfo:call("getItemId")
        strenLevel = skillInfo:call("getStrenLevel")
        skillId = itemId
    end
    local res = {}
    local maxStrenLv = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "boost_level")) or 0
    local expStr = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "stren_exp")
    --stren_exp="625;2081;5184;10313;17782;27870;40826;56882;76250;99134"
    local expTbl = string.split(expStr,";")
    for i=1,#expTbl do
        res[#res+1] = tonumber(expTbl[i])
    end
    self.strenExpTbl = res
end

function DragonSkillUpgradeView:getStrenExpWithTimes(stren_times, strenLevel)
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    if skillInfo == nil then
        return
    end
    strenLevel = strenLevel or skillInfo:call("getStrenLevel")
    local totalExp = 0
    if strenLevel + stren_times <= #self.strenExpTbl then
        for i = 1, stren_times do
            totalExp = totalExp + self.strenExpTbl[strenLevel+i]
        end
    end
    return totalExp
end

function DragonSkillUpgradeView:onClickQuickLv(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    self:autoSetMaterial2LvUp() 
    if self.type == 2 and self.m_willHaveExp > 0 and self.currentExp > 0 then
        local totalExp = self:getStrenExpWithTimes(self.m_curSelectStrenNum)
        if self.currentExp < totalExp then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52512717"))
        end
    end
end

function DragonSkillUpgradeView:reInitMaterial2LvUpData()
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    self.m_willHaveExp = 0
    self.currentExp = self.type == 1 and skillInfo:call("getExp") or skillInfo:call("getStrenExp")
    self.currentLevel = self.type == 1 and skillInfo:call("getLevel") or skillInfo:call("getStrenLevel")
    for k,v in pairs(self.selectToolTbl) do
        v.count = 0
    end
    for k,v in pairs(self.selectSkillTbl) do
        v.count = 0
    end
    for k, v in pairs(self.tableData) do
        v.selectNum = 0
    end

    self.materialTbl = {}
    self.expToolTbl = {}
end

--材料一键全选
function DragonSkillUpgradeView:autoSetMaterial2LvUp()
    self:reInitMaterial2LvUpData()
    if not self.haveClick then
        for index, cellData in pairs(self.tableData) do
            if self.editLock or self.currentLevel >= self.skill_max_level then
                break
            end
            if cellData.lock == 0 then
                local exp_type = cellData.exp_type
                local maxNum = cellData.count
                local num = self:getCanUseSkillMaxNum(cellData.itemId,cellData.level,maxNum,exp_type,index,self.m_willHaveExp)
                cellData.selectNum = num
                self:selectSkillTools(cellData.itemId,cellData.level,num,exp_type)
            end
        end 
    end
    self.haveClick = not self.haveClick
    self:refreshTableView()
    self:refreshExpAndProgress()
end

function DragonSkillUpgradeView:refreshTableView()
    local offset = self.m_tableView.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        self.m_tableView.m_tableView:setContentOffset(offset)
    end
end

function DragonSkillUpgradeView:refreshFilter()
    local cnt_q = 0
    local cnt_k = 0

    for k, v in pairs(Quality_Filter) do
        self.ui["m_selectColor" .. k]:setVisible(v)

        if v then cnt_q = cnt_q + 1 end
    end
    
    for k, v in pairs(Kind_Filter) do
        self.ui["m_spSelectType" .. k]:setVisible(v)

        if v then cnt_k = cnt_k + 1 end
    end

    self.ui.m_selectAllQuality:setVisible(cnt_q == S_Filter_Quality_Cnt)
    self.ui.m_selectAllKind:setVisible(cnt_k == S_Filter_Kind_Cnt)
end

function DragonSkillUpgradeView:onSelectBtnClick()
    local isVisible = self.ui.m_nodeFilter:isVisible()
    self.ui.m_nodeFilter:setVisible(not isVisible)
end

function DragonSkillUpgradeView:onClickBtnOk()
    self.ui.m_nodeFilter:setVisible(false)
    self.haveClick = false
    self.m_tableView._saveOriginOffset = false
    self.m_hadInit = false
    self:refreshView()
    self.m_tableView._saveOriginOffset = true
    self:saveFilterLocal()
end

function DragonSkillUpgradeView:onClickBtnAllQuality()
    local isVisible = self.ui.m_selectAllQuality:isVisible()
    
    local filter = not isVisible

    for k, v in pairs(Quality_Filter) do
        Quality_Filter[k] = filter
    end 

    self:refreshFilter()
end

function DragonSkillUpgradeView:onClickBtnAllKind()
    local isVisible = self.ui.m_selectAllKind:isVisible()
    
    local filter = not isVisible

    for k, v in pairs(Kind_Filter) do
        Kind_Filter[k] = filter
    end

    self:refreshFilter()
end

function DragonSkillUpgradeView:refreshKindFilter(idx)
    if Kind_Filter[tostring(idx)] then
        Kind_Filter[tostring(idx)] = false
    else
        Kind_Filter[tostring(idx)] = true
    end
    
    self:refreshFilter()
end

function DragonSkillUpgradeView:refreshColorFilter(idx)
    if Quality_Filter[tostring(idx)] then
        Quality_Filter[tostring(idx)] = false
    else
        Quality_Filter[tostring(idx)] = true
    end
    self:refreshFilter()
end

function DragonSkillUpgradeView:onClickBtnSelectType1()
    self:refreshKindFilter(1)
end

function DragonSkillUpgradeView:onClickBtnSelectType2()
    self:refreshKindFilter(2)
end

function DragonSkillUpgradeView:onClickBtnSelectType3()
    self:refreshKindFilter(3)
end

function DragonSkillUpgradeView:onClickBtnColor1()
    self:refreshColorFilter(1)
end

function DragonSkillUpgradeView:onClickBtnColor2()
    self:refreshColorFilter(2)
end

function DragonSkillUpgradeView:onClickBtnColor3()
    self:refreshColorFilter(3)
end

function DragonSkillUpgradeView:onClickBtnColor4()
    self:refreshColorFilter(4)
end

function DragonSkillUpgradeView:onClickBtnColor5()
    self:refreshColorFilter(5)
end

function DragonSkillUpgradeView:onClickBtnColor6()
    self:refreshColorFilter(6)
end

function DragonSkillUpgradeView:initSearchNode()
    self.ui.m_searchNode:setScale(0)

    local editSize = self.ui.m_editNode:getContentSize()
    self.m_editBox = InputFieldMultiLine:call("create", editSize, "Common666_affair_reward_bg.png", 22)
    self.m_editBox:call("setAddH", 5)
    self.m_editBox:call("setMaxChars", 68)
    self.m_editBox:call("setLineNumber", 1)  
    self.m_editBox:call("setMoveFlag", true)
    self.m_editBox:call("setcalCharLen", true)
    self.m_editBox:call("setOnlySingleLine", true)
    self.m_editBox:call("setFontColor", cc.c3b(188,188,188))
    self.m_editBox:call("setPlaceHolder", getLang("52376241"))

    local editNode = tolua.cast(self.m_editBox, "cc.Node")
    if editNode then
        editNode:setPosition(ccp(0, 0))
        editNode:setAnchorPoint(ccp(0, 0))
        self.ui.m_editNode:addChild(editNode)
    end

    tolua.cast(self.m_editBox, "InputFieldMultiLine")

    local clearBtn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "Common666_xiaoguanbianniu.png"))
    clearBtn:setPreferredSize(cc.size(28, 28))
    clearBtn:setPosition(445, 32)
    clearBtn:addHandleOfControlEvent(function ( pSender )
        self:onClickClear(pSender)
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    self.ui.m_searchNode:addChild(clearBtn)
    self.viewSize = self.m_tableView.m_tableView:getViewSize()
end

function DragonSkillUpgradeView:scrollViewDidScroll(view)
    local minOffset = view:minContainerOffset()
    local offset = view:getContentOffset()
    local sub = minOffset.y - offset.y
    sub = sub > 0 and sub or 0

    local scale = sub / s_search_height
    
    if sub > 0 and view:isDragging() then
        s_show_search_will = true

        if not s_show_search_now then
            local s = scale < 1 and scale or 1
            self.ui.m_searchNode:setScale(s)
        end
    end

    if s_show_search_will and (not view:isDragging()) and sub >= s_search_height then
        self:showSearchNode(view)
        s_show_search_will = false
    elseif s_show_search_will and (not view:isDragging()) and sub < s_search_height then
        s_show_search_now = false
        self.ui.m_searchNode:setScale(scale)
        if sub < 6 then
            self:hideSearchNode(view)
            s_show_search_will = false
        end
    end
end

function DragonSkillUpgradeView:showSearchNode(view)
    self.ui.m_searchNode:setScale(1.0)

    local newSize = cc.size(self.viewSize.width, self.viewSize.height - s_search_height)
    view:setViewSize(newSize)
    view:updateInset()

    s_show_search_now = true
end

function DragonSkillUpgradeView:hideSearchNode(view)
    local scale = cc.ScaleTo:create(0.05, 0.0)
    self.ui.m_searchNode:stopAllActions()
    self.ui.m_searchNode:runAction(scale)

    view:setViewSize(self.viewSize)
    view:updateInset()

    local minOffset = view:minContainerOffset()
    view:getContainer():setPosition(minOffset)

    s_show_search_now = false
end

function DragonSkillUpgradeView:onClickSearch()
    s_search_clicked = true
    self.m_searchName = self.m_editBox:call("getText")
    self.m_hadInit = false
    self:refreshView()
end

function DragonSkillUpgradeView:onClickClear()
    self.m_searchName = ""
    self.m_editBox:call("setText", "")
end

function DragonSkillUpgradeView:onAddClick1(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) or table.isNilOrEmpty(self.m_strenCostData) then
        return
    end
    local itemId = self.m_strenCostData[1][1]
    if not string.isNilOrEmpty(itemId) then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
        if view then
            PopupViewController:addPopupView(view)
        end
    end
end

function DragonSkillUpgradeView:onAddClick2(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) or table.isNilOrEmpty(self.m_strenCostData) then
        return
    end
    local itemId = self.m_strenCostData[2] and self.m_strenCostData[2][1]
    if not string.isNilOrEmpty(itemId) then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
        if view then
            PopupViewController:addPopupView(view)
        end
    end
end

function DragonSkillUpgradeView:payFinished()
    if self.type == 2 then
        self:setStrenLimitItem()
        self:refreshSkillInfo()
    end
end

return DragonSkillUpgradeView
