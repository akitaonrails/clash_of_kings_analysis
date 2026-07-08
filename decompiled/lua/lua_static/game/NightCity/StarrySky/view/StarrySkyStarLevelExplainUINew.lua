local StarrySkyStarLevelExplainUINew = class("StarrySkyStarLevelExplainUINew", PopupBaseView)

local themes = {
    {bg="Common666_butten_cehngyeqian_zhong.png", color=cc.c4b(0xfb, 0xeb, 0xbb, 0xff)},
    {bg="Common666_butten_lanyeqian_xiao.png", color=cc.c4b(0xa6, 0xab, 0xb0, 0xff)}
}

function StarrySkyStarLevelExplainUINew:create(starFieldData)
    local node = StarrySkyStarLevelExplainUINew.new()
    Drequire("game.NightCity.StarrySky.view.StarrySkyStarLevelExplainUINew_ui"):create(node, 0)
    node:initNode(starFieldData)
    return node
end

function StarrySkyStarLevelExplainUINew:initNode(starFieldData)
    self.ui.m_pTitleLabel:setString(getLang("672840"))                  -- 星座属性
    self.ui.m_pTotalPower:setString(CC_CMDITOA(starFieldData.power))      -- 战力
    local sz = self.ui.m_pPowerIcon:getContentSize()
    local w1 = sz.width * 0.6
    sz = self.ui.m_pTotalPower:getContentSize()
    local w2 = sz.width
    local w = w1 + w2 + 15
    self.ui.m_pPowerIcon:setPositionX(-w/2)
    self.ui.m_pTotalPower:setPositionX(-w/2 + w1 + 15)

    self.ui.m_pCurrLevelTip:setString(getLang("672840"))                -- 星座属性
    self.ui.m_pLevelInfoTip:setString(getLang("672847"))                -- 星星属性
    self.ui.m_pCurrLevelTips:setString(getLang("672848")..":")          -- 星座等级

    self.ui.m_pLevelTip1:setString(getLang("105455"))                   -- 当前等级
    self.ui.m_pLevelTip2:setString(getLang("672571"))                   -- 下一等级

    self:onSelectCurrLevel()

    self:prepareData(starFieldData)

    self.ui.m_pCurrLevelLabel:setString("LV."..tostring(self.currLevel))

    local sz = self.ui.m_pCurrLevelTips:getContentSize()
    local x = self.ui.m_pCurrLevelTips:getPositionX()
    x = x + sz.width + 10
    self.ui.m_pCurrLevelLabel:setPositionX(x)

    self:initTableView1()
    self:initTableView2()
    self:initTableView3()
end

function StarrySkyStarLevelExplainUINew:prepareData(starFieldData)
    self.currLevel = 0
    for k,v in pairs(starFieldData.starArr) do
        self.currLevel = self.currLevel + tonumber(v.level)
    end

    local starFieldModel = StarrySkyController.getInstance():getStarFieldModel()
    local starFieldConfig = starFieldModel:getStarFieldById(starFieldData.fieldId)
    local starFieldEffectModel = StarrySkyController.getInstance():getStarFieldEffectModel()

    -- for tableview 1
    local formatedOwnedAttributes = {}
    for i=1,self.currLevel do
        local effectConfig = starFieldEffectModel:getStarEffectForLevel(starFieldConfig.effect_group, i)
        if effectConfig and effectConfig.effect_value then
            table.insert(formatedOwnedAttributes, effectConfig)
        end
    end
    self.formatedOwnedAttributes = formatedOwnedAttributes

    -- for tableview 2
    local formatedWillOwnAttributes = {}
    local count = 0
    local tmpLevel = self.currLevel + 1
    while count < 5 do
        local effectConfig = starFieldEffectModel:getStarEffectForLevel(starFieldConfig.effect_group, tmpLevel)
        if not effectConfig then
            count = 5
        elseif effectConfig.effect_value then
            count = count + 1
            table.insert(formatedWillOwnAttributes, effectConfig)
        end
        tmpLevel = tmpLevel + 1
    end
    self.formatedWillOwnAttributes = formatedWillOwnAttributes

    -- for tableview 3
    self.attributes = {}
    for k,v in pairs(starFieldData.effect) do
        table.insert(self.attributes, {effect=k, effect_value=v})
    end
end

function StarrySkyStarLevelExplainUINew:onCloseButtonClicked()
    self:call("closeSelf")
end

function StarrySkyStarLevelExplainUINew:onSelectCurrLevel()
    self.ui.m_pPage1:setVisible(true)
    self.ui.m_pPage2:setVisible(false)

    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pCurrLevelBtn, themes[1].bg)
    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pLevelInfoBtn, themes[2].bg)
end

function StarrySkyStarLevelExplainUINew:onSelectLevelInfo()
    self.ui.m_pPage1:setVisible(false)
    self.ui.m_pPage2:setVisible(true)

    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pCurrLevelBtn, themes[2].bg)
    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pLevelInfoBtn, themes[1].bg)
end

------------------------------------------------------------------------------------------------

function StarrySkyStarLevelExplainUINew:initTableView1()
    self.m_tableView1 = cc.TableView:create(self.ui.m_pTableViewNode1:getContentSize())
    self.m_tableView1:setAnchorPoint(0.5, 0.5)
	self.m_tableView1:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView1:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView1:setDelegate()
	self.m_tableView1:registerScriptHandler(function(tab, idx) return self:cellSizeForTable1(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView1:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex1(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView1:registerScriptHandler(function(tab) return self:numberOfCellsInTableView1(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_pTableViewNode1:addChild(self.m_tableView1)
    self.m_tableView1:reloadData()
end

function StarrySkyStarLevelExplainUINew:cellSizeForTable1(tab, idx)
    return 500, 40
end

function StarrySkyStarLevelExplainUINew:tableCellAtIndex1(tab, idx)
    idx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then
        cell = cc.Layer:create()
        local levelLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
        levelLabel:setTag(1)
        levelLabel:setTextColor(cc.c4b(0xec, 0xdc, 0xaa, 0xff))
        levelLabel:setPosition(50, 20)
        levelLabel:setAnchorPoint(0, 0.5)
        cell:addChild(levelLabel)

        local attributeLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
        attributeLabel:setTag(2)
        attributeLabel:setTextColor(cc.c4b(0xa6, 0xab, 0xb0, 0xff))
        attributeLabel:setPosition(180, 20)
        attributeLabel:setAnchorPoint(0, 0.5)
        cell:addChild(attributeLabel)

        local valueLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
        valueLabel:setTag(3)
        valueLabel:setTextColor(cc.c4b(0x12, 0xc3, 0x26, 0xff))
        valueLabel:setPosition(430, 20)
        valueLabel:setAnchorPoint(0, 0.5)
        cell:addChild(valueLabel)

        local line = CCLoadSprite:call("createScale9Sprite", "Common666_heibaifengexian.png")
        line:setContentSize(cc.size(2, 500))
        line:setPosition(250, 2)
        line:setRotation(90)
        line:setOpacity(100)
        cell:addChild(line)
    end
    local levelLabel = cell:getChildByTag(1)
    levelLabel:setString("LV."..tostring(self.formatedOwnedAttributes[idx].level))

    local attributeLabel = cell:getChildByTag(2)
    local desc = getLang(DataController.LuaEffectController:getEffectDescStr(self.formatedOwnedAttributes[idx].effect))
    attributeLabel:setString(desc)

    local valueLabel = cell:getChildByTag(3)
    local effectFormatStr = DataController.LuaEffectController:getEffectFormatStr(self.formatedOwnedAttributes[idx].effect, self.formatedOwnedAttributes[idx].effect_value)
    valueLabel:setString(effectFormatStr)
    return cell
end

function StarrySkyStarLevelExplainUINew:numberOfCellsInTableView1(tab)
    return #self.formatedOwnedAttributes
end

------------------------------------------------------------------------------------------------

function StarrySkyStarLevelExplainUINew:initTableView2()
    self.m_tableView2 = cc.TableView:create(self.ui.m_pTableViewNode2:getContentSize())
    self.m_tableView2:setAnchorPoint(0.5, 0.5)
	self.m_tableView2:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView2:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView2:setDelegate()
	self.m_tableView2:registerScriptHandler(function(tab, idx) return self:cellSizeForTable2(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView2:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex2(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView2:registerScriptHandler(function(tab) return self:numberOfCellsInTableView2(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_pTableViewNode2:addChild(self.m_tableView2)
    self.m_tableView2:reloadData()
end

function StarrySkyStarLevelExplainUINew:cellSizeForTable2(tab, idx)
    return 500, 40
end

function StarrySkyStarLevelExplainUINew:tableCellAtIndex2(tab, idx)
    idx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then
        cell = cc.Layer:create()
        local levelLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
        levelLabel:setTag(1)
        levelLabel:setTextColor(cc.c4b(0xec, 0xdc, 0xaa, 0xff))
        levelLabel:setPosition(50, 20)
        levelLabel:setAnchorPoint(0, 0.5)
        cell:addChild(levelLabel)

        local attributeLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
        attributeLabel:setTag(2)
        attributeLabel:setTextColor(cc.c4b(0xa6, 0xab, 0xb0, 0xff))
        attributeLabel:setPosition(180, 20)
        attributeLabel:setAnchorPoint(0, 0.5)
        cell:addChild(attributeLabel)

        local valueLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
        valueLabel:setTag(3)
        valueLabel:setTextColor(cc.c4b(0x12, 0xc3, 0x26, 0xff))
        valueLabel:setPosition(430, 20)
        valueLabel:setAnchorPoint(0, 0.5)
        cell:addChild(valueLabel)

        local line = CCLoadSprite:call("createScale9Sprite", "Common666_heibaifengexian.png")
        line:setContentSize(cc.size(2, 500))
        line:setPosition(250, 2)
        line:setRotation(90)
        line:setOpacity(100)
        cell:addChild(line)
    end
    local levelLabel = cell:getChildByTag(1)
    levelLabel:setString("LV."..tostring(self.formatedWillOwnAttributes[idx].level))

    local attributeLabel = cell:getChildByTag(2)
    local desc = getLang(DataController.LuaEffectController:getEffectDescStr(self.formatedWillOwnAttributes[idx].effect))
    attributeLabel:setString(desc)

    local valueLabel = cell:getChildByTag(3)
    local effectFormatStr = DataController.LuaEffectController:getEffectFormatStr(self.formatedWillOwnAttributes[idx].effect, self.formatedWillOwnAttributes[idx].effect_value)
    valueLabel:setString(effectFormatStr)
    return cell
end

function StarrySkyStarLevelExplainUINew:numberOfCellsInTableView2(tab)
    return #self.formatedWillOwnAttributes
end

------------------------------------------------------------------------------------------------

function StarrySkyStarLevelExplainUINew:initTableView3()
    self.m_tableView3 = cc.TableView:create(self.ui.m_pTableViewNode3:getContentSize())
    self.m_tableView3:setAnchorPoint(0.5, 0.5)
	self.m_tableView3:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView3:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView3:setDelegate()
	self.m_tableView3:registerScriptHandler(function(tab, idx) return self:cellSizeForTable3(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView3:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex3(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView3:registerScriptHandler(function(tab) return self:numberOfCellsInTableView3(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_pTableViewNode3:addChild(self.m_tableView3)
    self.m_tableView3:reloadData()
end

function StarrySkyStarLevelExplainUINew:cellSizeForTable3(tab, idx)
    return 533, 40
end

function StarrySkyStarLevelExplainUINew:tableCellAtIndex3(tab, idx)
    idx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then
        cell = cc.Layer:create()
        local attributeLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
        attributeLabel:setTag(1)
        attributeLabel:setTextColor(cc.c4b(0x93, 0x93, 0x93, 0xff))
        attributeLabel:setPosition(50, 20)
        attributeLabel:setAnchorPoint(0, 0.5)
        cell:addChild(attributeLabel)

        local valueLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
        valueLabel:setTag(2)
        valueLabel:setTextColor(cc.c4b(0x12, 0xc3, 0x26, 0xff))
        valueLabel:setPosition(400, 20)
        valueLabel:setAnchorPoint(0, 0.5)
        cell:addChild(valueLabel)

        local line = CCLoadSprite:call("createScale9Sprite", "Common666_heibaifengexian.png")
        line:setContentSize(cc.size(2, 500))
        line:setPosition(250, 2)
        line:setRotation(90)
        line:setOpacity(100)
        cell:addChild(line)
    end

    local attributeLabel = cell:getChildByTag(1)
    local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(self.attributes[idx].effect))
    attributeLabel:setString(desc)

    local valueLabel = cell:getChildByTag(2)
    if idx == 13 then
        print(idx)
    end
    local effectFormatStr = DataController.LuaEffectController:getEffectFormatStr(self.attributes[idx].effect, self.attributes[idx].effect_value)
    valueLabel:setString(effectFormatStr)
    return cell
end

function StarrySkyStarLevelExplainUINew:numberOfCellsInTableView3(tab)
    return #self.attributes
end

------------------------------------------------------------------------------------------------

return StarrySkyStarLevelExplainUINew