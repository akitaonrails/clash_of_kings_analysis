local DragonSkillUpgradeView_New = class("DragonSkillUpgradeView_New", function ()
	return PopupBaseView:create()
end)

DragonSkillUpgradeView_New.__index = DragonSkillUpgradeView_New
local skillExpTable = CCCommonUtilsForLua:getGroupByKey("dragon_skill_exp")
local dragon_exp_tool_ID = 211316

local save_key = "DragonSkillUpgradeViewFilterNode_save_select"
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
--品质筛选
local Quality_Filter = {}
--种类筛选
local Kind_Filter = {}
--阶级筛选
local Class_Filter = {}

--过滤选项
local S_Filter_Cnt = 13

--搜索
local s_show_search_will = false
local s_show_search_now = false
local s_search_clicked = false
local s_search_height = 68

--  _type:0——技能替换 1——升级——2强化
function DragonSkillUpgradeView_New:create(param,_type)
	local view = DragonSkillUpgradeView_New.new()
	Drequire("game.NewDragon.NewDragon_V2.DragonSkillUpgradeView_New_ui"):create(view)
	if view:initView(param,_type) then
		return view
	else
		return nil
	end
end

function DragonSkillUpgradeView_New:ctor()
    self.m_searchName = ""
end


function DragonSkillUpgradeView_New:initView(param,_type)
    if _type == nil then _type = 0 end
    self.type = _type
    self.uuid = param.uuid
    self.parent = param.rootView
    self.curSkill = param.uuid
    self.dragonUuid = param.dragonUuid
    self.fromModel = param.fromModel
    self.modelData = param.modelData
    self.modelSkillArr = param.skillArr

    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    
    if skillInfo == nil then
        --替换模板
        if self.type == 0 and self.fromModel and self.modelData and self.modelData.fake then
            --do nothing
        else
            return false
        end
    end
    self.expEatPro = 1.0
    local dataConfig = DragonController:call("getDragonDataConfig")
    if #dataConfig >= 13 then
        self.expEatPro = tonumber(dataConfig[13])
    end
    --龙同类型技能会互斥
    self.dragon_skill_exclusive = CCCommonUtilsForLua:isFunOpenByKey("dragon_skill_exclusive")
    --龙出征技能生效 龙技能和技能槽限制关系取消
    self.dragon_skill_new = CCCommonUtilsForLua:isFunOpenByKey("dragon_skill_new")
    --新版强化，界面微调整
    if self.type == 2 and self.dragon_skill_new then
        self.strenExpTbl = {}
        self.ui.m_tableUpgrade:setViewSize(CCSize(570,300))
        self.ui.m_tableUpgrade:setPositionY(self.ui.m_tableUpgrade:getPositionY()+70)
        self.haveSkillNum = 0 
        self.costSkillNum = 0
        self:createStrenExpData()       
    else
        self.ui.m_strengthNode:setVisible(false)
    end
    self.ui.m_tableUpgrade._saveOriginOffset = true
    self.ui.btn_label:setString(getLang("102104"))
    --本地获取filter设置
    self:getFilterByLocal()
    self:initSearch() -- 条件筛选界面
    self:initSearchNode()
    self:refreshView()
    self.isFirstIn = true
    self:onSearch()
    
    local parent = self.ui.m_nodeFilter:getParent()
    self.ui.m_nodeFilter:retain()
    self.ui.m_nodeFilter:removeFromParent()
    parent:addChild(self.ui.m_nodeFilter)
    self.ui.m_nodeFilter:release()
    -- self:setSpecialExpToolsData()
	return true
end

function DragonSkillUpgradeView_New:getFilterByLocal()
    Quality_Filter = {}
    Kind_Filter = {}
    Class_Filter = {}

    local mineUid = PlayerInfoController:getUid()
    local quality = cc.UserDefault:getInstance():getStringForKey("DragonQualityFilter" .. mineUid, "1|2|3|4|5|6")
    local kind = cc.UserDefault:getInstance():getStringForKey("DragonKindFilter" .. mineUid, "1|2|3")
    local class = cc.UserDefault:getInstance():getStringForKey("DragonClassFilter" .. mineUid, "1|2|3")
   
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
 
    local cSolt = splitString(class, "|")
    for _, filter in ipairs(cSolt) do
        local k = math.abs(atoi(filter))
        local v = atoi(filter) > 0 and true or false
        Class_Filter[tostring(k)] = v
    end
    --阶级筛选扩容，兼容上边阶级筛选已存储在本地的数据
    local classAllNum = 4
    for i=1,classAllNum do
        if Class_Filter[tostring(i)] == nil then
            Class_Filter[tostring(i)] = true--默认true
        end
    end
    self:refreshFilter()
end

function DragonSkillUpgradeView_New:saveFilterLocal()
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

    local cT = {}
    for k, v in pairs(Class_Filter) do
        local filter = k
        if not v then
            filter = tostring(-1 * atoi(k))
        end

        table.insert(cT, filter)
    end

    local mineUid = PlayerInfoController:getUid()
    cc.UserDefault:getInstance():setStringForKey("DragonQualityFilter" .. mineUid, table.concat(qT, "|"))
    cc.UserDefault:getInstance():setStringForKey("DragonKindFilter" .. mineUid, table.concat(kT, "|"))
    cc.UserDefault:getInstance():setStringForKey("DragonClassFilter" .. mineUid, table.concat(cT, "|"))
    cc.UserDefault:getInstance():flush()
end

--根据type类型初始化界面
function DragonSkillUpgradeView_New:refreshView( )
    self.selectSkillTbl={}--选择源技能列表
    self.selectToolTbl={}--选择经验道具列表
    self.materialTbl={} --cmd:升级目标技能要的uuid列表
    self.expToolTbl={}--cmd:升级目标技能选择的经验道具列表
    self.editLock = false --是否不能再增加技能
    self.currentLevel = 0 --保存当前显示等级
    self.currentExp = 0--保存当前显示Exp
    self.m_overExp = false
    self.m_willHaveExp = 0
    self.totalTableData = {}
    self.ui.m_willProgress:setScaleX(0)
    if self.replaceSkill then
        self.curSkill = self.replaceSkill
        self.uuid = self.replaceSkill
    end
    self.replaceSkill = nil
    if self.type ~= 0 then
        self:generateUpgradeData()    
        if self.type == 2 then
            self:setStrenLimitItem()
        end
    else
        self.ui.m_upgradeBtn:setPositionX(0)
        self.ui.btn_label:setPositionX(0)
        self.ui.n_quickBtn:setVisible(false)
        self:generateReplaceData()
    end
    self:refreshSkillInfo()
end

function DragonSkillUpgradeView_New:initSearch()
    local FilterModelCtrl = Drequire("game.filter.OwnerFilter").FilterModelCtrl
    self.m_modelCtrl = FilterModelCtrl.new() 
     -- 设置龙筛选数据
     self:setFilterModel()
    self.m_modelCtrl:setXmlMode("dragon_skill_select")
    self.m_modelCtrl:loadSelect(save_key)
    local node = Drequire("game.filter.OwnerFilterNode"):create()
    --self.m_selectNode = node
    self.ui.m_selectNode:addChild(node)
    node:setPosition(ccp(-2, 185))
    self.ui.m_selectNode:setVisible(false)
    node:setOnClickConfirmCallback(function()
        self:onSearch()
    end)
    node:setOnClickBgCallback(function()
        self:onClickBtnGemFilter()
    end)
    node:refreshNode(self.m_modelCtrl:getModels(), self.m_modelCtrl)
end

function DragonSkillUpgradeView_New:setFilterModel()
    -- 解锁 未解锁 筛选条件
    local iconNode = {}
    local icon_node = CCNode:create()
    local nameLab = cc.Label:create()
    nameLab:setAnchorPoint(cc.p(0.5, 0.5))
    nameLab:setSystemFontSize(20)
    nameLab:setColor( cc.c3b(255, 255, 255))
    nameLab:setString(getLang("9711895")) --已锁定
    nameLab:setPositionX(10)
    icon_node:addChild(nameLab)
    table.insert(iconNode, icon_node)
    local icon_node = CCNode:create()
    local nameLab = cc.Label:create()
    nameLab:setAnchorPoint(cc.p(0.5, 0.5))
    nameLab:setSystemFontSize(20)
    nameLab:setColor( cc.c3b(255, 255, 255))
    nameLab:setString(getLang("9711894")) --未锁定
    nameLab:setPositionX(10)
    icon_node:addChild(nameLab)
    table.insert(iconNode, icon_node)
    local data = {
        title = "52792080",
        key = "isLock",
        getValue = Filter_GetValueType.FromData,
        compare = Filter_ConditionType.Equal,
        value = {"1","0"},
        iconNode = iconNode,
        hide = false,
        showAll = true,
        tag = 1
    }
    self.m_modelCtrl:addModelByData(data)

    
end

function DragonSkillUpgradeView_New:onSearch()
    self.ui.m_selectNode:setVisible(false)
    if self.m_modelCtrl:isAll() then
        self.tableData = self.totalTableData
    else
        self.tableData = self.m_modelCtrl:filter(self.totalTableData)
    end

   self:refreshTableView()
   
end
function DragonSkillUpgradeView_New:onClickBtnGemFilter()
    self.ui.m_selectNode:setVisible(not self.ui.m_selectNode:isVisible())
end
--技能替换数据封装
function DragonSkillUpgradeView_New:generateReplaceData()
    self.ui.m_downNode:setVisible(false)
    self.ui.m_tableUpgrade:setVisible(false)
    self.ui.m_tableChange:setVisible(true)
    self.ui.m_ResLabel:setString(getLang("164861"))
	local dragonInfo = DragonController:call("getDragonInfoByUuid", self.dragonUuid)
    if dragonInfo == nil then
        return
    end

    local dragonBaseId = dragonInfo:call("getBaseId")
    local dragonSkillTable = {}
    
    
    if self.fromModel then
        for _, skill in ipairs(self.modelSkillArr) do
            table.insert(dragonSkillTable, skill.uuid)
        end
    else
        dragonSkillTable = string.split(dragonInfo:call("getSkill"), "|")
    end

    local dragonSkillItemTable = {}
    local specialCnt = 0
    for i=1, #dragonSkillTable do
        local info = DragonController:call("getDragonSkillInfoByUuid", dragonSkillTable[i])
        if info ~= nil then
            local itemId = info:call("getItemId")
            local special = info:call("getSpecialFlag")
            if special == 1 then
                specialCnt = specialCnt + 1
            end
            table.insert(dragonSkillItemTable, itemId)
        end     
    end


    local checkMap = {}
    for _, itemId in ipairs(dragonSkillItemTable) do
        checkMap[itemId] = true
    end

    self.tableData = {}
    local nowSkillid = ""
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    if skillInfo ~= nil then 
        nowSkillid =  skillInfo:call("getItemId")
    end
    if self.fromModel and self.modelData and self.modelData.fake then
        nowSkillid = self.modelData.skillId
    end

    local totalDragonSkill = DragonController:call("getDragonSkillTotalUuid")
    for i = 1, #totalDragonSkill do
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", totalDragonSkill[i])
        if skillInfo ~= nil then
            local state = skillInfo:call("getState")
            local skillItemId = skillInfo:call("getItemId")
            local find = checkMap[skillItemId]

            --不在模板里面就可以替换
            if not find and self.fromModel then
                state = DragonSkillState.Idle
            end

            local belongId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillItemId, "skill_learn_object")
            local quality = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillItemId, "quality"))
            local subtype = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillItemId, "subtype")
            local advanced_level = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillItemId, "advanced_level")
            if advanced_level == "" then 
                advanced_level = "0"
            end

            local skill_type = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillItemId, "skill_type")
            local boost_id = ""
            if (not find) or skillItemId == self.uuid then
                if DragonSkillState.Idle == tonumber(state) then
                    local name = skillInfo:call("getName")  
                    local isLock = skillInfo:call("getLock")
                    if belongId == "all" and self:checkCanReplaceByType(skill_type) and self:checkName(name) then
                        table.insert(self.totalTableData, {
                            uuid = totalDragonSkill[i], 
                            dragonUuid = self.dragonUuid ,
                            quality = quality, 
                            clickArea = self.ui.m_tableChange,
                            rootView = self, 
                            parent=self.ui.m_tableChange, 
                            specialCnt = specialCnt,
                            boost_condition = boost_id, 
                            fromModel = self.fromModel,
                            subtype = subtype,
                            advanced_level = advanced_level,
                            id = skillItemId,
                            isLock = isLock
                        })
                    else
                        if dragonBaseId ~= "" and string.find(belongId, dragonBaseId) ~= nil and self:checkName(name) then
                            table.insert(self.totalTableData, {
                                uuid = totalDragonSkill[i], 
                                dragonUuid = self.dragonUuid ,
                                quality = quality, 
                                clickArea = self.ui.m_tableChange,
                                rootView = self, 
                                parent=self.ui.m_tableChange,
                                specialCnt = specialCnt,
                                boost_condition = boost_id, 
                                fromModel = self.fromModel,
                                subtype = subtype,
                                advanced_level = advanced_level,
                                id = skillItemId,
                                isLock = isLock
                            })
                        end
                    end
                end
            end
        end
    end
   
end

function DragonSkillUpgradeView_New:refreshTableView()
    if #self.tableData > 0 then
        if self.type ~= 0 then
            self:sortTableData()
        else
            function sort(a,b)
                return a.quality > b.quality
            end
            table.sort(self.tableData, sort)
        end
        
        local tableName = self.type ~= 0 and "m_tableUpgrade" or "m_tableChange"
        MyPrint("NewDragonSkillView:generateReplaceData set tableView data")
        self.ui:setTableViewDataSource(tableName, self.tableData)
        self.ui.m_pNode40:setVisible(false)
        self.ui.m_pNode40:setVisible(false)
        self.ui.m_upgradeBtn:setVisible(true)
        self.ui[tableName]:setVisible(true)

        --首次打开界面默认选中第一个
        if self.isFirstIn then
            self:refreshSelectStatus(CCString:create(self.tableData[1].uuid))
            self.isFirstIn = false
        end
    else
        self.ui.m_tableChange:setVisible(false)
        self.ui.m_tableUpgrade:setVisible(false)
        self.ui.m_noSkillTip1:setString(self.type ~= 0 and getLang("165023") or getLang("165022") )
        self.ui.m_pNode40:setVisible(true)
        self.ui.m_upgradeBtn:setVisible(false)
    end
end

--检查该技能是否符合替换规则 true:可替换 false:不可替换
function DragonSkillUpgradeView_New:checkCanReplaceByType(skill_type)
    if nil == skill_type or skill_type == "" then
        return true
    end
    if not self.dragon_skill_exclusive then
        return true
    end

    if tonumber(skill_type) == 1 then
        return true
    end

    if nil ~= self.parent.skillTypeTbl[skill_type] then
        return not self.parent.skillTypeTbl[skill_type] == 1
    end
    return true
end


--刷新目标技能界面数据
function DragonSkillUpgradeView_New:refreshSkillInfo(skill_level)
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    --52034825=技能已不存在
    if self.type == 0 and self.fromModel and self.modelData and self.modelData.fake then
        --do nothing
    elseif skillInfo == nil then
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
    else
        skillId = self.modelData.skillId
        skillLevel = self.modelData.level
        strenLevel = self.modelData.strengthenLevel
    end

    if nil ~= skill_level then
        if self.type== 1 then
            skillLevel = skill_level
        elseif self.type == 2 then
            strenLevel = skill_level
        end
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
    local nextNum = DragonController:getDragonSkillDescValue(skillId, skillLevel + 1, true, true)
    local maxNum = DragonController:getDragonSkillDescValue(skillId, maxLevel, true, true)
    local skillDesc = DragonController:getDragonSkillDesc(getLang(descDialog), descNum, skillId)
    self.ui.m_skillName:setString(skillDesc)

    --战斗力
    local power = DragonController:getDragonSkillPower(skillId, strenLevel, skillLevel)
    self.ui.m_lblPower:setString(CC_CMDITOA(power))
    self.ui.m_nodePower:setVisible(power > 0)

    self.ui.m_label_base:removeChildByTag(tag)
    -- self.ui.m_skillAddDesc:setVisible(false)
    self.ui.m_levelLabel:setString("Lv."..skillLevel)

    local pic = CCCommonUtilsForLua:call("getIcon", skillId)
    local sf = CCLoadSprite:call("getSF", pic)
    if sf == nil then
        pic = "dragon_skill_1.png"
    end

    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 129, true)
    local quality = CCCommonUtilsForLua:call("getPropById", skillId, "quality")
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 135, true)
    self.ui.m_skillPicNode:removeAllChildren()
    self.ui.m_skillPicNode:addChild(sprBg)
    self.ui.m_skillPicNode:addChild(spr)
    local canStrength = false
    local can_strength = ""
    local strength_desc = ""

    --星级
    self.ui.m_sprNode:removeAllChildren()
    self.ui.m_strenStarBG:setVisible(false)
    local boost_level = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "boost_level") --最高强化等级
    local advanced_level = tonumber(luaXmlController:getPropByIdGroup("dragon_skill", skillId, "advanced_level"))
    local maxLevel = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "maxlv"))
    if boost_level ~= "" and skillLevel >= maxLevel then
        self.ui.m_strenStarBG:setVisible(true)
        local maxStrenLv = tonumber(boost_level)
        local maxStarNodeNum = DragonSkillUtils.getAdvancedLevelUIStar(advanced_level) or tonumber(boost_level)
        local MAX_STAR = 6
        for i = 1, MAX_STAR do
            local starBg = self.ui['m_starBg'..i]
            starBg:setVisible(i <= maxStarNodeNum)
        end
        if strenLevel > 0 then
            DragonSkillUtils.setProgressTimer(strenLevel,maxStrenLv, maxStarNodeNum, self.ui.m_sprNode)
        else
            if skillLevel >= maxLevel then
                self.ui.m_sprNode:removeAllChildren()
            end
        end
    end

    self.ui.m_sprFrame:setVisible(atoi(advanced_level) > 0)
      --品阶背景icon
    DragonSkillUtils.setAdvancedLevelBg(self.ui.m_sprFrame, advanced_level)

    local dragonSkillSuitId = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "dragon_skill_suit_id")
    local dragonSkillSuitIcon = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "dragon_skill_suit_icon")
    if dragonSkillSuitId ~= nil and dragonSkillSuitId ~= "" then
        self.ui.m_nodeSuit:setVisible(true)
        self.ui.m_sprSuit:setSpriteFrame(CCLoadSprite:call("loadResource", dragonSkillSuitIcon .. ".png"))
    else
        self.ui.m_nodeSuit:setVisible(false)
    end

    --local boost_level = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "boost_level")    
    if boost_level ~= "" then        
        if self.type == 2 then
            self.ui.btn_label:setString(getLang("5000030"))--强化
        end
        local tmp = ""
        canStrength = true        
        if strenLevel > 0 and strenLevel <= tonumber(boost_level) then 
            tmp = " Lv"..strenLevel
            can_strength = "<c F9AD29ff>(".._lang_1("139247",tmp)..")"--139247=强化 +{0}
            if strenLevel == tonumber(boost_level) then
                canStrength = false                
            end

        elseif strenLevel == 0 then
            can_strength = "<c d70000ff>(".._lang("139246")..")"--139246=可强化 
        end
       
        local str_strengthen = ""


        local unLockIndex = 0
        local buffTbl = DragonActiveSkillManager.getInstance():processStrenBuff(skillId) or {}
        if #buffTbl ~= 0 then
            local currentBuff = buffTbl[strenLevel]
            local nextBuff = {}
            if strenLevel < #buffTbl then
                nextBuff = buffTbl[strenLevel+1]
            end
            local str_line = ""
            for k,v in pairs(currentBuff or {}) do
                if k == descDialog then
                    local showPer = string.find(descNum,"%%") and "%" or ""
                    descNum = string.gsub(descNum,"%%","")
                    v = string.gsub(v,"%%","")
                    local value = (tonumber(descNum) or 0) +(tonumber(v) or 0)
                    local skillDesc = DragonController:getDragonSkillDesc(getLang(descDialog), tostring(value)..showPer, skillId)
                    self.ui.m_skillName:setString(skillDesc)
                else
                    str_line = str_line.."<s 16><c 21a010ff >".. _lang_1(k,tostring(v)).."\n"
                end          
            end
            if self.type == 2 then
                for k,v in pairs(nextBuff) do
                    str_line = str_line.."<s 18><c 21a010ff >"..getLang("4200013").. _lang_1(k,tostring(v)).."\n" 
                end
            end
            strength_desc = strength_desc..str_line
        end
    end

    --战斗力
    local power = DragonController:getDragonSkillPower(skillId, strenLevel, skillLevel)
    self.ui.m_lblPower:setString(CC_CMDITOA(power))
    self.ui.m_nodePower:setVisible(power > 0)

    local ifhy_str = IFHyperlinkText:call("create",strength_desc,cc.size(300,0), true, false)
    if ifhy_str ~= nil then 
        self.ui.m_label_base:addChild(ifhy_str)
        ifhy_str:setAnchorPoint(cc.p(0.5,0.5))
        ifhy_str:setTag(tag)
    end
    --165135
    self.ui.m_skillNameNode:removeAllChildren()
    local str = "<s 20><c b69e77ff>"..self.skillName.." Lv."..tostring(skillLevel)..can_strength
    if not string.isNilOrEmpty(self.dragonUuid) then
        local dragonInfo = DragonController:call("getDragonInfoByUuid", self.dragonUuid)
        if dragonInfo == nil then
            return
        end
        local dragonLevel = dragonInfo:call("getLevel")
        local index = skillInfo and skillInfo:call("getIndex") or self.modelData.index
        local skillUnlockLevel = DragonController:call("getDragonSkillUnlockLevel", self.dragonUuid, index)
        if dragonLevel < skillUnlockLevel then
            str = str.."<c d70000ff> ("..getLang("165135")..")"
        end
    end
    local dateLabel = IFHyperlinkText:call("create",str,cc.size(400,0),false,false)
    dateLabel:setAnchorPoint(cc.p(0,0.5))
    self.ui.m_skillNameNode:addChild(dateLabel)

    local totalExp = 1
    --CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "quality")
    local quality = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "quality"))
    self.skill_quality = quality
    if self.type == 1 then
        for key,value in pairs(skillExpTable) do        
            if tonumber(value.quality) == quality and tonumber(value.level) == skillLevel then
                totalExp = tonumber(value.exp)
                break
            end
        end
    elseif self.type == 2 and canStrength then
        if self.dragon_skill_new then
            totalExp = self.strenExpTbl[strenLevel+1]
        else
            totalExp = 0
        end
    end
    self.ui.m_skillDescEx:setString("")
    self.ui.m_maxSkillDescEx:setString("")
    if skillLevel < maxLevel then
        --local str = getLang("164450", getLang(descDialog, tostring(nextNum)))
        self:setShowValue2(self.ui.m_nodeSkillDescEx, getLang("167020", getLang(descDialog)), nextNum, skillId)
        -- str = str.."\n"..getLang("167020", getLang(descDialog, tostring(maxNum)))
        self.ui.m_skillDescEx:setString("")

        --local maxSkillDes = getLang("167020", getLang(descDialog, tostring(maxNum)))
        self.ui.m_maxSkillDescEx:setString("")
        self:setShowValue2(self.ui.m_nodeMaxSkillDescEx, getLang("167020", getLang(descDialog)), maxNum, skillId)

        self.ui.m_upgradeBtn:setEnabled(true)
        self.ui.m_skillAllTIps:setVisible(false)
        self.ui.m_progressLabel:setColor(cc.c3b(255,255,255))
        self.ui.m_curProgress:setVisible(false)
        self.ui.m_willProgress:setVisible(true)
    elseif not canStrength or self.type ~= 2 then
        if self.m_willHaveExp > 0 then
            self.ui.m_upgradeBtn:setEnabled(true)
        else
            self.ui.m_upgradeBtn:setEnabled(false)
        end        
        self.ui.m_skillAllTIps:setString(getLang("164827"))
        self.ui.m_skillAllTIps:setVisible(true)
        self.ui.m_progressLabel:setString("(Max)")
        self.ui.m_curProgress:setVisible(true)
        self.ui.m_willProgress:setVisible(false)
        self.ui.m_progressLabel:setColor(cc.c3b(25,25,23))
        -- self.ui.m_label_base:setPosition(cc.p(150,0))
    end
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
    -- self.ui.m_curProgress:setScaleX(pro)
    self.ui.m_willProgress:setScaleX(willPro)

    if skillLevel == maxLevel then
        if self.type ~= 2 then
            self.ui.m_progressLabel:setString("(Max)")
        else
            if self.dragon_skill_new and  canStrength then
                self.ui.m_progressLabel:setString(tostring(tempExp).."/"..tostring(totalExp))
            else
                self.ui.m_progressLabel:setString("(Max)")
            end
        end        
    else
        self.ui.m_progressLabel:setString(tostring(tempExp).."/"..tostring(totalExp))
    end
    
    if self.type == 2 and self.dragon_skill_new then
        local canStren = tempExp >= totalExp and self.haveSkillNum >= self.costSkillNum 
                        and strenLevel < self.skill_max_level and self.m_strenCostItemEnough
        self.ui.m_upgradeBtn:setEnabled(canStren)
        if strenLevel ~= self.skill_max_level then
            self.editLock = tempExp >= totalExp
        end
    end

    self.m_remainExp = totalExp - exp
    if boost_level ~= "" then 
        MyPrint("boost_level =",boost_level)
        -- self.ui.m_skillName:setString(_lang("139249"))
        -- self.ui.m_skillName:setVisible(true)
        -- self.ui.m_skillAddEx:setString(strength_desc)      
    end

    if self.type == 0 and self.fromModel and self.modelData and self.modelData.fake then
        self.ui.m_skillAllTIps:setString(getLang("52034825"))
        self.ui.m_skillAllTIps:setVisible(true)
    end
end

--技能升级数据封装
function DragonSkillUpgradeView_New:generateUpgradeData()
    self.haveSkillNum = 0
    self.ui.m_tableUpgrade:setVisible(true)
    self.ui.m_tableChange:setVisible(false)
    
    self.upgradeData = {}
    local totalDragonSkill = DragonController:call("getDragonSkillTotalUuid")
    local needSkillId = self:getStrenCostSkillId()
    -- dump(needSkillId,"hxq needSkillId is ")
    for i=1,#totalDragonSkill do
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", totalDragonSkill[i])
        if skillInfo ~= nil then
            local state = skillInfo:call("getState")
            local itemId = skillInfo:call("getItemId")   
            local skillUuid = skillInfo:call("getUuid")
            local born = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", itemId, "born_dragon") 
            local advanced_level = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", itemId, "advanced_level")
            if advanced_level == "" then 
                advanced_level = 0 
            end
            local totalExp = skillInfo:call("getTotalExp")            
            local strenExp = skillInfo:call("getStrenTotalExp")
            totalExp = totalExp + strenExp
            local strenLevel = skillInfo:call("getStrenLevel")
            local data = {}
            table.insert(data, {
                total_exp = totalExp,   
                advanced_level = advanced_level,
            }) 
            --根据策划需求，可当作经验龙技能去掉强化等级为0的限制
            if CCCommonUtilsForLua:isFunOpenByKey('dragon_skill_strengthen') then
                if skillUuid ~= self.uuid and DragonSkillState.Idle == tonumber(state) and born == "" then       
                    --强化的时候需要消耗的技能
                    if itemId == needSkillId and strenLevel == 0 then
                        self.haveSkillNum = self.haveSkillNum + 1
                    elseif itemId ~= needSkillId and self:checkName() then                                          
                       self:insertTable(skillInfo,self.upgradeData,data)              
                              
                    end         
                end
            else 
                -- 安全起见策划要求加开关，后续没问题这块可以删掉
                if skillUuid ~= self.uuid and DragonSkillState.Idle == tonumber(state) and born == "" and strenLevel == 0 then       
                    --强化的时候需要消耗的技能
                    if itemId == needSkillId then
                        self.haveSkillNum = self.haveSkillNum + 1
                    elseif self:checkName() then 
                        self:insertTable(skillInfo,self.upgradeData,data) 
                    end         
                end
            end
        end
    end

    self:reSetData() --对相同等级，相同品质的技能书进行整合
    if CCCommonUtilsForLua:isFunOpenByKey("dragon_skill_arcane") then
        self:setSpecialExpToolsData() --添加背包中的经验道具
    end
  
    -- if #self.tableData > 0 then
    --     self:sortTableData()
    --     self.ui:setTableViewDataSource("m_tableUpgrade",self.tableData)--self.upgradeData
    --     self.ui.m_pNode40:setVisible(false)
    --     self.ui.m_upgradeBtn:setVisible(true)
    -- else
    --     self.ui.m_tableChange:setVisible(false)
    --     self.ui.m_tableUpgrade:setVisible(false)

    --     self.ui.m_noSkillTip1:setString(getLang("165023"))
    --     self.ui.m_pNode40:setVisible(true)
    --     self.ui.m_downNode:setVisible(false)
    -- end
end

function DragonSkillUpgradeView_New:sortTableData()
    local specialSKillIds = {
        ["4910252"] = 1
        ,["4910253"] = 1
        ,["4910254"] = 1
        ,["4910255"] = 1
        ,["4910256"] = 1
        ,["4910257"] = 1
    }
    if #self.tableData > 0 then
        function sort(a,b)
            --经验道具最前
            if a.exp_type ~= b.exp_type then
                return a.exp_type > b.exp_type
            end

            --特殊经验技能在前
            local a_isSp = specialSKillIds[a.itemId] or 0
            local b_isSp = specialSKillIds[b.itemId] or 0
            if a_isSp ~= b_isSp then
                return a_isSp > b_isSp
            elseif a_isSp == 1 then               
                return tonumber(a.itemId) < tonumber(b.itemId)
            end

            --解锁在前
            if a.lock == b.lock then
                if a.quality == b.quality then
                    return a.level < b.level
                else
                    local qualityA = tonumber(a.quality) or 0
                    local qualityB = tonumber(b.quality) or 0
                    return qualityA < qualityB
                end
            else
                return a.lock == 0
            end            
        end
        table.sort(self.upgradeData, sort)
        table.sort(self.tableData,sort)
    end
end

function DragonSkillUpgradeView_New:insertTable(skillInfo,tableData,data)
    local itemId = skillInfo:call("getItemId")
    local quality = skillInfo:call("getQuality")
    local skillUuid = skillInfo:call("getUuid")
    local isLock = skillInfo:call("getLock")
    local subtype = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", itemId, "subtype")
    local level = skillInfo:call("getLevel")
    local icon = skillInfo:call("getPic")
    local descDialog = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", itemId, "desc")
    local name = skillInfo:call("getName")
    local boost_id = ""

    table.insert(tableData, {
        uuid = skillUuid, 
        dragonUuid = self.dragonUuid ,
        quality = quality, 
        rootView = self, 
        itemId = itemId,
        lock = isLock, 
        level = level,
        total_exp = data.totalExp,
        boost_condition = boost_id, 
        selectNum = 0,
        exp_type=0,
        icon=icon,
        desc=descDialog,
        name=name,
        subtype = subtype,
        advanced_level = data.advanced_level,
        id = itemId
    }) 
                   
end

function DragonSkillUpgradeView_New:checkName(name)
    local nameFilter = true
    if s_search_clicked then

        if  not string.find(name, self.m_searchName) then
            nameFilter = false 
        end
       
    end
    return nameFilter
end

--更改源技能选择数量后计算预升级
function DragonSkillUpgradeView_New:selectSkillTools(_itemId,_level,_num,_type)
    local willGetExp = 0    
    --技能书  
    self.materialTbl = {}
    for k,v in pairs(self.selectSkillTbl or {}) do
        local m_Key = tostring(v.itemId)..";"..tostring(v.level)
        local uuids = self.uuidArr[m_Key] or {}--{{uuid,totalExp},{},{}}                      
        --先更新最大数量
        if _type == 0 then
            if v.itemId == _itemId and v.level == _level then
                v.count = math.min(_num,#uuids)
            end
        end
        
        for i,value in pairs(uuids) do
            if i>0 and i <= v.count then
                local addExp = tonumber(value[2]) * self.expEatPro        
                willGetExp = willGetExp + addExp
                table.insert(self.materialTbl,value[1])
            end
        end
    end

    --经验道具 
    self.expToolTbl = {}  
    for k,v in pairs(self.selectToolTbl) do  
        if _type == 1 then             
            local cnt = self.total_exp_tools[tostring(_itemId)].count or 0
            if v.itemId == _itemId then
                v.count = math.min(_num,cnt)                
            end
        end
        local addExp = v.exp * v.count * self.expEatPro
        willGetExp = willGetExp + addExp
        local uid = v.uuid
        local count = v.count
        local itemId = v.itemId
        local originCount = v.originCount
        if count > 0 then
            table.insert(self.expToolTbl,uid..":"..tostring(count))
        end
    end
   
    self.m_willHaveExp = willGetExp
    self:refreshExpAndProgress(_num)
end

--计算当前某一技能可以用于升级的最大数量 _type:0 技能书 1:道具
function DragonSkillUpgradeView_New:getCanUseSkillMaxNum(_itemId,_level,_num,_type)
    local total_max_exp = 0
    local total_current_exp = self.currentExp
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
        local strenLevel = skillInfo:call("getStrenLevel")--强化等级
        total_max_exp = self.strenExpTbl[strenLevel+1]
    end
    local surplus_exp = total_max_exp - total_current_exp
    if _type == 0 then
        local m_Key = tostring(_itemId)..";"..tostring(_level)
        local uuids = self.uuidArr[m_Key] or {}--{{uuid,totalExp},{},{}} 

        for index,info in pairs (uuids) do
            if surplus_exp < 0 then
                break
            else
                local addExp = tonumber(info[2]) * self.expEatPro
                surplus_exp = surplus_exp - addExp
                res = res + 1
            end
        end
    elseif _type == 1 then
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
            if surplus_exp < 0 then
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
function DragonSkillUpgradeView_New:refreshExpAndProgress(streng_num)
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
        if self.dragon_skill_new then
            currentLv = strenLevel
            limitLv = boost_level
        else
            currentLv = strenLevel + streng_num
            if currentLv <= boost_level then
                self:refreshSkillInfo(currentLv)                       
            end
            return
    
        end
    end

    --递归，技能吞噬预览
    local function getWillLvAndExp(nowLv,getExp)
        if nowLv >= limitLv then
            return nowLv,getExp
        end
        if self.type == 1 then
            for key,value in pairs(skillExpTable) do
                if tonumber(value.quality) == quality and tonumber(value.level) == nowLv then
                    if getExp > tonumber(value.exp) then
                        getExp = getExp - tonumber(value.exp)
                        nowLv = nowLv + 1
                        nowLv,getExp = getWillLvAndExp(nowLv,getExp)
                        break                    
                    end
                end
            end
        elseif self.type == 2 and self.dragon_skill_new  then            
            totalExp = self.strenExpTbl[nowLv+1]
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
function DragonSkillUpgradeView_New:onClickUpgrade()     
    if self.type == 1 or (not self.dragon_skill_new and self.type == 2 ) then
        if not CCCommonUtilsForLua:isFunOpenByKey("dragon_skill_arcane") then
            if #self.materialTbl < 1 then
                return
            end
            DragonController:call("upgradeDragonSkill", self.uuid, self.materialTbl)
        else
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
        end
    --开关打开，强化走新协议
    else
        DragonController:call("strenDragonSkill", self.uuid, self.materialTbl,self.expToolTbl) 
    end
    CCSafeNotificationCenter:postNotification("msg.DragonSkillUpgradeCell_New.reset") 
end

--获取途径
function DragonSkillUpgradeView_New:onClickGetBtn( )
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("DragonFlame")
    PopupViewController:call("addPopupView", view)
end

function DragonSkillUpgradeView_New:onEnter(  )
    registerScriptObserver(self, self.refreshView, "dragonSkill_refresh_view")
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshSelectStatus, "msg_dragon_skill_selected")
end

function DragonSkillUpgradeView_New:onExit()
    unregisterScriptObserver(self, "dragonSkill_refresh_view")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "msg_dragon_skill_selected")
    self.m_modelCtrl:saveSelect(save_key)
end

function DragonSkillUpgradeView_New:reSetData( ... )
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
    --{uuid = skillUuid, exp_type=0,dragonUuid = self.dragonUuid ,quality = quality, rootView = self, itemId = itemId, level = level,boost_condition = boost_id, lock = lock}
    if self.dragon_skill_new then
        for k, v in pairs(self.upgradeData or {}) do
            local uuids = ""
            local itemId = v.itemId
            local level = v.level
            local isLock = v.lock
            m_Key = itemId..";"..tostring(level)            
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
                table.insert( self.uuidArr[m_Key],{v.uuid,v.total_exp})
            end
        end
    else
        for k, v in pairs(self.upgradeData or {}) do
            --强化
            if self.type == 2 then  
                if boost_condition_idTbl == nil then
                    return
                end
                local itemId = v.itemId
                local level = v.level
                local isLock = v.lock
                for key,value in pairs(boost_condition_idTbl or {}) do
                    if itemId == value then
                        m_Key = itemId..";"..tostring(level)                    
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
                            table.insert( self.uuidArr[m_Key],{v.uuid,v.total_exp})                       
                        end
                    end
                end
            --升级
            else
                local itemId = v.itemId
                local level = v.level
                local isLock = v.lock
                m_Key = itemId..";"..tostring(level)            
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
                    table.insert( self.uuidArr[m_Key],{v.uuid,v.total_exp})
                end
            end
        end     
    end

    for k,v in pairs(tempData or {}) do
        table.insert(self.totalTableData,v)
        table.insert(self.selectSkillTbl,{itemId=v.itemId,count=0,level=v.level}) --改表记录每个cell使用数量，默认为0
    end
end

--特殊经验道具直接放入可吞噬列表
function DragonSkillUpgradeView_New:setSpecialExpToolsData()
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
                    self.total_exp_tools[tostring(itemId)]={exp_type=1,uuid=uid,itemId=itemId,count=cnt,dragonUuid = self.dragonUuid,name=name,desc=des,exp=exp,level = level,icon=icon,lock=0,quality=1,selectNum=0,rootView = self}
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
        table.insert(self.totalTableData,v)
        table.insert(self.selectToolTbl,{itemId=v.itemId,count=0,exp=v.exp,uuid=v.uuid,originCount=v.count}) --改表记录每个cell使用数量，默认为0
    end
    -- dump(total_exp_tools,"hxq total_exp_tools is ")

end

function DragonSkillUpgradeView_New:onClickBack(  )
	self:call("closeSelf")
end

--技能强化必备条件
function DragonSkillUpgradeView_New:setStrenLimitItem() 
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    local skillId = ""
    local strenLevel = 0
    if skillInfo ~= nil then
        local itemId = skillInfo:call("getItemId")
        strenLevel = skillInfo:call("getStrenLevel")
        skillId = itemId
    end
    -- 进阶后 消耗道具
    self.m_strenCostItemEnough = true
    self.ui.m_strengthItemNode:setVisible(false)
    local costItemStr = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "stren_cost_item")
    if not string.isNilOrEmpty(costItemStr) then
        local costItmeTbl = string.splitNSep(costItemStr, '|;,')
        local tblIdx = strenLevel+1
        tblIdx = tblIdx > #costItmeTbl and #costItmeTbl or tblIdx
        local costData = costItmeTbl[tblIdx]
        if not table.isNilOrEmpty(costData) then
            self.ui.m_strengthItemNode:setVisible(true)
            self.m_strenCostData = costData
            for k,v in ipairs(costData) do
                local nameLabel = self.ui['m_strCostItem'..k]
                local numLabel = self.ui['m_costItemNum'..k]
                local baseNode = self.ui['m_costSprBase'..k]
                local itemId = v[1]
                local costNum = atoi(v[2])
                local itemData = {type = 0, itemId = itemId}
                LibaoCommonFunc.createItemInfoShow(itemData, baseNode, 40, nil, nil, nil, true)
                local currComp = utils.getExtendClass( "currencyComponent" ):create(nil, '3' ,itemId)
                nameLabel:setString(currComp:getName())
                numLabel:setString(currComp:getNum()..'/'..costNum)
                if currComp:getNum() < costNum then
                    self.m_strenCostItemEnough = false
                    numLabel:setColor(cc.c3b(222,25,25))
                else
                    numLabel:setColor(cc.c3b(25,222,25))
                end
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
    if strenLevel+1 <= #res then
        local info = res[strenLevel+1]
        local needId = info.skillId
        local cost = tonumber(info.cost) or 0

        local pic = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", needId, "icon")..".png"
        local sf = CCLoadSprite:call("getSF", pic)
        if sf == nil then
            pic = "dragon_skill_1.png"
        end

        local spr = CCLoadSprite:call("createSprite", pic)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 65, true)        
        local quality = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", needId, "quality")
        local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
        local sprBg = CCLoadSprite:call("createSprite", colorBg)
        CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 65, true)
        --icon
        self.ui.m_strPicNode:addChild(sprBg)
        self.ui.m_strPicNode:addChild(spr)
        --name
        local name = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", needId, "name") 
        self.ui.m_strTipsLabel:setString(getLang(name))   

        --cost
        self.ui.m_strNumLabel:setString(tostring(cost).."/"..self.haveSkillNum)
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
function DragonSkillUpgradeView_New:getStrenCostSkillId()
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
function DragonSkillUpgradeView_New:createStrenExpData()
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

function DragonSkillUpgradeView_New:onClickQuickLv()
   self:autoSetMaterial2LvUp() 
end

--材料一键全选
function DragonSkillUpgradeView_New:autoSetMaterial2LvUp()
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", self.uuid)
    local function reInitData()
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
    end
    reInitData()       
    if self.haveClick then                
        self.materialTbl = {}
        self.expToolTbl = {}      
        self:refreshExpAndProgress()  
        self.haveClick = false
    else
        self.haveClick = true
        for index, cellData in pairs(self.tableData) do  
            if self.editLock or self.currentLevel >= self.skill_max_level then
                break
            end             
            --清除之前的记录
            self:selectSkillTools(cellData.itemId,cellData.level,0,cellData.exp_type)
            if cellData.lock == 0 then                         
                local type = cellData.exp_type                
                local maxNum = cellData.count
                local num = self:getCanUseSkillMaxNum(cellData.itemId,cellData.level,maxNum,type) 
                cellData.selectNum = num                
                self:selectSkillTools(cellData.itemId,cellData.level,num,type)                 
            end
        end 
    end
    self.ui.m_tableUpgrade:reloadData()
end

function DragonSkillUpgradeView_New:refreshFilter()
    local cnt = 0

    for k, v in pairs(Kind_Filter) do
        self.ui["m_spSelectType" .. k]:setVisible(v)

        if v then cnt = cnt + 1 end
    end

    for k, v in pairs(Quality_Filter) do
        self.ui["m_selectColor" .. k]:setVisible(v)

        if v then cnt = cnt + 1 end
    end

    for k, v in pairs(Class_Filter) do
        self.ui["m_spSelectClass" .. k]:setVisible(v)

        if v then cnt = cnt + 1 end
    end

    
    self.ui.m_selectAll:setVisible(cnt == S_Filter_Cnt)
end

function DragonSkillUpgradeView_New:onSelectBtnClick()
    -- local isVisible = self.ui.m_nodeFilter:isVisible()
    -- self.ui.m_nodeFilter:setVisible(not isVisible)
    self:onClickBtnGemFilter()
end

function DragonSkillUpgradeView_New:onClickBtnOk()
    self.ui.m_nodeFilter:setVisible(false)
    self.haveClick = false
    self.ui.m_tableUpgrade._saveOriginOffset = false
    self:refreshView()
    self.ui.m_tableUpgrade._saveOriginOffset = true
    self:saveFilterLocal()
end

function DragonSkillUpgradeView_New:onClickBtnAll()
    local isVisible = self.ui.m_selectAll:isVisible()
    
    local filter = not isVisible

    for k, v in pairs(Kind_Filter) do
        Kind_Filter[k] = filter
    end

    for k, v in pairs(Quality_Filter) do
        Quality_Filter[k] = filter
    end 

    for k, v in pairs(Class_Filter) do
        Class_Filter[k] = filter
    end 

    self:refreshFilter()
end

function DragonSkillUpgradeView_New:refreshKindFilter(idx)
    if Kind_Filter[tostring(idx)] then
        Kind_Filter[tostring(idx)] = false
    else
        Kind_Filter[tostring(idx)] = true
    end
    
    self:refreshFilter()
end

function DragonSkillUpgradeView_New:refreshColorFilter(idx)
    if Quality_Filter[tostring(idx)] then
        Quality_Filter[tostring(idx)] = false
    else
        Quality_Filter[tostring(idx)] = true
    end
    self:refreshFilter()
end

function DragonSkillUpgradeView_New:refreshClassFilter(idx)
    if Class_Filter[tostring(idx)] then
        Class_Filter[tostring(idx)] = false
    else
        Class_Filter[tostring(idx)] = true
    end
    self:refreshFilter()
end


function DragonSkillUpgradeView_New:onClickBtnSelectType1()
    self:refreshKindFilter(1)
end

function DragonSkillUpgradeView_New:onClickBtnSelectType2()
    self:refreshKindFilter(2)
end

function DragonSkillUpgradeView_New:onClickBtnSelectType3()
    self:refreshKindFilter(3)
end

function DragonSkillUpgradeView_New:onClickBtnSelectClass1()
    self:refreshClassFilter(1)
end

function DragonSkillUpgradeView_New:onClickBtnSelectClass2()
    self:refreshClassFilter(2)
end

function DragonSkillUpgradeView_New:onClickBtnSelectClass3()
    self:refreshClassFilter(3)
end
function DragonSkillUpgradeView_New:onClickBtnSelectClass4()
    self:refreshClassFilter(4)
end

function DragonSkillUpgradeView_New:onClickBtnColor1()
    self:refreshColorFilter(1)
end

function DragonSkillUpgradeView_New:onClickBtnColor2()
    self:refreshColorFilter(2)
end

function DragonSkillUpgradeView_New:onClickBtnColor3()
    self:refreshColorFilter(3)
end

function DragonSkillUpgradeView_New:onClickBtnColor4()
    self:refreshColorFilter(4)
end

function DragonSkillUpgradeView_New:onClickBtnColor5()
    self:refreshColorFilter(5)
end

function DragonSkillUpgradeView_New:onClickBtnColor6()
    self:refreshColorFilter(6)
end

function DragonSkillUpgradeView_New:initSearchNode()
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
    clearBtn:setPosition(440, 32)
    clearBtn:addHandleOfControlEvent(function ( pSender )
        self:onClickClear(pSender)
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    self.ui.m_searchNode:addChild(clearBtn)

    if self.type ~= 0 then
        self.viewSize = self.ui.m_tableUpgrade:getViewSize()
    else
        self.viewSize = self.ui.m_tableChange:getViewSize()
    end
end

function DragonSkillUpgradeView_New:scrollViewDidScroll(view)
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

function DragonSkillUpgradeView_New:showSearchNode(view)
    self.ui.m_searchNode:setScale(1.0)

    local newSize = cc.size(self.viewSize.width, self.viewSize.height - s_search_height)
    view:setViewSize(newSize)
    view:updateInset()

    s_show_search_now = true
end

function DragonSkillUpgradeView_New:hideSearchNode(view)
    local scale = cc.ScaleTo:create(0.05, 0.0)
    self.ui.m_searchNode:stopAllActions()
    self.ui.m_searchNode:runAction(scale)

    view:setViewSize(self.viewSize)
    view:updateInset()

    local minOffset = view:minContainerOffset()
    view:getContainer():setPosition(minOffset)

    s_show_search_now = false
end

function DragonSkillUpgradeView_New:onClickSearch()
    s_search_clicked = true
    self.m_searchName = self.m_editBox:call("getText")
    self:refreshView() 
    self.tableData = self.totalTableData
    self:refreshTableView()
end

function DragonSkillUpgradeView_New:onClickClear()
    self.m_searchName = ""
    self.m_editBox:call("setText", "")
end

function DragonSkillUpgradeView_New:onAddClick1(pSender, event)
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

function DragonSkillUpgradeView_New:onBtnChangeClick(pSender, event)

    local info = nil
    if self.tableData then
        for i, v in ipairs(self.tableData) do
            if v.uuid == self.selectedUUID then
                info = v
                break
            end
        end
    end
    if info == nil then
        return
    end

    local dragonInfo = DragonController:call("getDragonInfoByUuid", info.dragonUuid)
    if dragonInfo == nil then
        return
    end
    local dragonLevel = dragonInfo:call("getLevel")
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", info.uuid)
    if skillInfo == nil then
        return
    end
    local skillId = skillInfo:call("getItemId")        
    local skillType = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "type"))
    if skillType == 2 then -- 特殊技能不能更换
        LuaController:flyHint("", "", getLang("164828"))
        return
    end

    local index = skillInfo:call("getIndex")
    local special = skillInfo:call("getSpecialFlag")
    local skillQuality = skillInfo:call("getQuality")
    local skillUnlockLevel = DragonController:call("getDragonSkillUnlockLevel", info.dragonUuid, index)
    if dragonLevel < skillUnlockLevel then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164831"))
        return
    end

    -- local cost = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillId, "learn_gold")
    local cost = self:getCost(skillId)
    if not info.fromModel then
        if GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") < tonumber(cost) then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("104912"))
            return
        end
    end


    local curInfo = DragonController:call("getDragonSkillInfoByUuid", info.uuid)
    local curQuality = curInfo:call("getQuality")

    local curSpecial = curInfo:call("getSpecialFlag")
    -- 判断特殊技能是否达到数量上限
    if info.specialCnt > 0 and curSpecial == 1 and special ~= 1 then
        LuaController:flyHint("", "", getLang("164830"))
        return
    end

    local function fun()
        info.rootView.replaceSkill = info.uuid

        if info.fromModel then
            info.rootView.modelData = nil

            local passer = CCDictionary:create()
            passer:setObject(CCString:create(info.dragonUuid), "dragonUuid")
            passer:setObject(CCString:create(info.uuid), "replaceUuid")
            passer:setObject(CCString:create(info.rootView.curSkill), "uuid")
            CCSafeNotificationCenter:postNotification("msg.skillSwitch.replace", passer)
        else
            DragonController:call("replaceDragonSkill", info.rootView.curSkill, info.uuid, info.dragonUuid)
        end
    end
    local sourceSkillName = info.rootView.skillName
    local skillItemId = skillInfo:call("getItemId")
    local targetSkillName = CCCommonUtilsForLua:call("getNameById", skillItemId)

    if info.fromModel then
        fun()
    else
        YesNoDialog:call("showButtonAndGold", getLang("4200156",targetSkillName,sourceSkillName), cc.CallFunc:create(fun),getLang("4200157"),tonumber(cost))
    end
end

function DragonSkillUpgradeView_New:onAddClick2(pSender, event)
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

function DragonSkillUpgradeView_New:payFinished()
    if self.type == 2 then
        self:setStrenLimitItem()
        self:refreshSkillInfo()
    end
end

function DragonSkillUpgradeView_New:refreshSelectStatus(params)
    local uuid = params:getCString()
    self.selectedUUID = uuid
    local info = nil
    if self.tableData then
        for i, v in ipairs(self.tableData) do
            if v.uuid == uuid then
                v.isSelected = true
                info = v
            else
                v.isSelected = false
            end
        end
        local tableName = self.type ~= 0 and "m_tableUpgrade" or "m_tableChange"
        local offSet = self.ui[tableName]:getContentOffset()
        self.ui:setTableViewDataSource(tableName, self.tableData)
        self.ui[tableName]:setContentOffset(offSet)
    end

    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", uuid)
    if skillInfo == nil then
        return
    end
    local skillItemId = skillInfo:call("getItemId")
    local cost = self:getCost(skillItemId)
    self.ui.m_goldLabel:setString(cost)

    if not info then
        return
    end
    if info.fromModel then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnChange, getLang("681982"))
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnChange, getLang("110113"))
        if GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") < tonumber(cost) then
            self.ui.m_btnChange:setEnabled(false)
        else
            self.ui.m_btnChange:setEnabled(true)
        end
    end
    self.ui.m_goldSp:setVisible(not info.fromModel)
    self.ui.m_goldLabel:setVisible(not info.fromModel)    
    
end

function DragonSkillUpgradeView_New:getCost(skillItemId)
    local cost = CCCommonUtilsForLua:call("getPropById", skillItemId, "learn_gold")
    local fix = CCCommonUtilsForLua:call("getEffectValueByNum", 6250)
    if  fix > 0 then
        local baseValue = cost
        local checkValue = math.max(0, baseValue * (1 - fix/100))
        cost = math.floor(checkValue)
    end
    return cost
end

function DragonSkillUpgradeView_New:setShowValue2(parent, descDialog, value, skillId)
    local baseCfg = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "base")
    local baseData = string.split(baseCfg,"|")
    local effectId = ""
    if #baseData > 0 then
        for i, v in ipairs(baseData) do
            -- body
            local temp = string.split(v,";")
            if effectId ~= "" then
                effectId = effectId .. ";"
            end
            effectId = effectId..temp[1]
        end
    end

    local curStr = atoi(string.gsub(value,"%%",""))
    local curStrFormat = curStr == math.floor(curStr) and '%0d' or nil

    parent:removeAllChildren()
    local markStr = DataController.LuaEffectController:getMarkByEffect(effectId)
    local text = '<s 16><c 898989FF>' .. descDialog .. '<s 16><c 12c326ff> ' .. markStr .. tostring(value) .. '<s 16><c 898989FF>'
    local contentLabel = IFHyperlinkText:call("create",text,cc.size(300,0), false, false)
    contentLabel:setAnchorPoint(ccp(0,0.5))
    parent:addChild(contentLabel)
end

return DragonSkillUpgradeView_New
