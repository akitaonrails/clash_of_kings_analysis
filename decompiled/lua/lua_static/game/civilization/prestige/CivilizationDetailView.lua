CivilizationDetailView = class("CivilizationDetailView", function() return PopupBaseView:call("create") end)
CivilizationDetailView.__index = CivilizationDetailView
-- tab状态
tabState = 
{
    Detail = 1, -- 内容
    Rule = 2, -- 规则
    Earning = 3 -- 收益详情
}

function CivilizationDetailView:create()
    local ret = CivilizationDetailView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
    if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
        CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
    end
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    Drequire("game.civilization.prestige.CivilizationDetailView_ui"):create(ret, 1)
    if ret:initView() == false then
        return nil
    end
    return ret
end

function CivilizationDetailView:initView()
    CCLoadSprite:call("doResourceByCommonIndex",105, true);
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_ruleButton, getLang("190371"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_detailButton, getLang("190370"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_earningsButton, getLang("175650"))
    self.ui.m_titleTxt:setString(getLang("190366"))

    --rule
    self.ui.m_typeLabel1:setString(getLang("190372"))
    self.ui.m_typeLabel2:setString(getLang("190373"))
    self.ui.m_typeLabel3:setString(getLang("190374"))
    self.ui.m_typeLabel4:setString(getLang("190407"))

    local xmlDataRule = CCCommonUtilsForLua:getGroupByKey("reputation_rule")
    if xmlDataRule == nil then
        MyPrint("CivilizationDetailView xmlData error! ")
        return false
    end
    local xmlDataTbl = {}
    local curCivType = tonumber(CivilizationController:getCivilizationType())
    for k,v in pairs(xmlDataRule) do
        if v.type and tonumber(v.type) == curCivType then
            table.insert(xmlDataTbl , v)
        end
    end
    table.sort(xmlDataTbl, function(a, b)
            return tonumber(a.id) < tonumber(b.id)
        end)
    self.ui:setTableViewDataSource("m_ruleListTableView", xmlDataTbl)
    
    local function _touchFunc(beShow, name, content, pos)
        if beShow then
            self.descNode:setVisible(true)
            self.descNode:call("setItemNameAndContent", name, content)
            local contentSize = self.descNode:getContentSize()
            local newPos = self.ui.m_detailListTableView:convertToNodeSpace(pos)
            local y = newPos.y + contentSize.height*0.7
            if y < 40 then
                y = 40
            end
            local x = newPos.x
            if x - contentSize.width * 0.5 < 10 then
                x = contentSize.width * 0.5 + 10
            elseif  x + contentSize.width * 0.5 > 630 then
                x = 630 - contentSize.width * 0.5
            end
            self.descNode:setPosition(cc.p(x, y))
        else
            self.descNode:setVisible(false)
        end
    end

    self.m_nowData = {}
    local data = CivilizationController:getCivilizationXMLData()
    if data[curCivType] and data[curCivType].feature then
        local newInfo = {}
        for _, feature in pairs(data[curCivType].feature) do
            local tbl = newInfo[feature.unlock_level] or {}
            tbl[#tbl + 1] = feature
            newInfo[feature.unlock_level] = tbl
        end
        for level, info in pairs(newInfo) do
            self.m_nowData[#self.m_nowData + 1] = {
                data = info,
                level = level,
                touchFunc = _touchFunc,
                parent = self.ui.m_detailListNode,
            }
        end
        table.sort(self.m_nowData, function(a, b)
                return a.level < b.level
            end)
    end
    local curLevel = CivilizationController:getCurCivilizationPrestigeLevel()
    local index = 0
    for i, data in pairs(self.m_nowData) do
        if curLevel > data.level then
            index = i
        else
            break
        end
    end
    self.ui:setTableViewDataSource("m_detailListTableView", self.m_nowData)

    local srcPos = self.ui.m_detailListTableView:getContentOffset()
    local cellHeight = 240
    local viewSize = self.ui.m_detailListNode:getContentSize()
    local offsetY = srcPos.y + index * 240 - (viewSize.height - cellHeight)/2
    self.ui.m_detailListTableView:setContentOffset(cc.p(srcPos.x, offsetY))
    checkTableViewOffsetRange(self.ui.m_detailListTableView)


    self:refreshTab(tabState.Detail)

    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_descBaseNode:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode
    
    --earning
    local curCivType = CivilizationController:getCivilizationType()
    local curPrestige = CivilizationController:getCivilizationPrestige()
    local behaviorData = CivilizationController:getCivilizationBehaviorLimit()
    if curCivType ~= 0 then
        -- 声望等级数据
        local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
        local data = CivilizationController:getReputationLevelDatabyPoint(curPrestige)
        if data then
            --行文声望数据
            local effect2275 = CCCommonUtilsForLua:call("getEffectValueByNum",2275)--2275：行为声望上限值增加
            local effect2276 = CCCommonUtilsForLua:call("getEffectValueByNum",2276)--2276：行为声望上限值加成
            self.ui.m_maxNumLabel:setString(getLang("5530227", (CC_CMDITOA(behaviorData[curCivType]) or "0"), tostring(CC_CMDITOA(data.action_limit * (1 + effect2276 / 100) + effect2275) or 0)))
            -- 声望等级数据
            if data.value then
                self.ui.m_eRankLabel:setString(getLang(data.dialog) .. getLang(data.value))
            else
                self.ui.m_eRankLabel:setString(getLang(data.dialog))
            end
            --color
            local color = CivilizationController:getTitleColorByLevel(tonumber(level))
            self.ui.m_eRankLabel:setColor(color)
            if data.icon then
                local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(data.icon..".png")
                if (ret) then
                    self.ui.m_eRankSprite:setSpriteFrame(CCLoadSprite:call("loadResource", data.icon..".png"))
                    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_eRankSprite, 64, true)
                end
            end
        end
    end
    

    local function laFunc(dictTable, dict)
        self:getDataCallBack(dictTable, dict)
    end
    require("game.civilization.prestige.CivilizationView")
    cmd = CivilizationCmd.create()
    cmd:send()

    return true;
end

function CivilizationDetailView:getDataBack( ref )
    local dict = dictToLuaTable(ref)
    if not dict or not dict.prestiges then
        return
    end
    self.actionLimits = ""
    local curType = CivilizationController:getCivilizationType()
    for k,v in pairs(dict.prestiges) do
        if tonumber(v.civilization_type) == curType and v.actionLimits and v.actionLimits ~= "" then
            self.actionLimits = v.actionLimits
        end
    end
    
    self.earningData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("reputation_classifylimit")
    for k ,v in pairs(xmlData) do
        self.earningData[#self.earningData + 1] = {
            id = v.id,
            type = v.type,
            limitValue = v.limitValue,
            condition = v.condition,
            dialog = v.dialog,
            actionLimits = self.actionLimits,
        }
    end
    self.ui:setTableViewDataSource("m_earListTableView", self.earningData)
end

function CivilizationDetailView:onEnter()
    registerScriptObserver(self, self.getDataBack, "Civilization_Info_Refresh")
    UIComponent:call("showPopupView", 1)
end

function CivilizationDetailView:onExit()
    unregisterScriptObserver(self, "Civilization_Info_Refresh")
end

function CivilizationDetailView:refreshTab( tabType )
    if tabType == tabState.Detail then
        self.ui.m_detailListNode:setVisible(true)
        self.ui.m_ruleNode:setVisible(false)
        self.ui.m_earningsNode:setVisible(false)
    elseif tabType == tabState.Rule then
        self.ui.m_detailListNode:setVisible(false)
        self.ui.m_ruleNode:setVisible(true)        
        self.ui.m_earningsNode:setVisible(false)
    elseif tabType == tabState.Earning then
        self.ui.m_detailListNode:setVisible(false)
        self.ui.m_ruleNode:setVisible(false)        
        self.ui.m_earningsNode:setVisible(true)
    end
end

function CivilizationDetailView:onDetailButtonClick(  )
    self.ui.m_ruleButton:setEnabled(true)
    self.ui.m_detailButton:setEnabled(false)
    self.ui.m_earningsButton:setEnabled(true)
    self:refreshTab(tabState.Detail)
end

function CivilizationDetailView:onRuleButtonClick(  )
    self.ui.m_ruleButton:setEnabled(false)
    self.ui.m_detailButton:setEnabled(true)
    self.ui.m_earningsButton:setEnabled(true)
    self:refreshTab(tabState.Rule)
end

function CivilizationDetailView:onEarningsButtonClick(  )
    if CCCommonUtilsForLua:isFunOpenByKey("civilization_detai_limit") then
        self.ui.m_ruleButton:setEnabled(true)
        self.ui.m_detailButton:setEnabled(true)
        self.ui.m_earningsButton:setEnabled(false)
        self:refreshTab(tabState.Earning)
    else
        LuaController:flyHint("", "", getLang("137782"))
    end
end

function CivilizationDetailView:onHelpButtonClick()
    LuaController:call("showFAQ","45269")
end

return CivilizationDetailView