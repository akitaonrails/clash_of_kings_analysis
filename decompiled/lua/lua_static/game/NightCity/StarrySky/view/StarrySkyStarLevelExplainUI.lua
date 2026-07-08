local StarrySkyStarLevelExplainUI = class("StarrySkyStarLevelExplainUI", PopupBaseView)

function StarrySkyStarLevelExplainUI:create(starFieldId, currLevel)
    local node = StarrySkyStarLevelExplainUI.new()
    Drequire("game.NightCity.StarrySky.view.StarrySkyStarLevelExplainUI_ui"):create(node, 0)
    node:initNode(starFieldId, currLevel)
    return node
end

function StarrySkyStarLevelExplainUI:initNode(starFieldId, currLevel)
    self.ui.m_pTitleLabel:setString(getLang("672840"))      -- 星座属性
    self.ui.m_pCurrLevelTips:setString(getLang("105455"))   -- 当前等级
    self.ui.m_pCurrLevelLabel:setString("LV."..tostring(currLevel))
    self.ui.m_pLevelTips:setString(getLang("108634"))       -- 等级
    self.ui.m_pAdditionLabel:setString(getLang("221206"))   -- 属性加成
    self.ui.m_pExplainLabel:setString(getLang("672845"))    -- 星座等级为当前星座中所有星星等级之和

    self:calcDisplayedItems(starFieldId, currLevel)

    self:createTableView()
end

function StarrySkyStarLevelExplainUI:calcDisplayedItems(starFieldId, currLevel)
    local fieldModel = StarrySkyController.getInstance():getStarFieldModel()
    local fieldConfig = fieldModel:getStarFieldById(starFieldId)

    local starFieldEffectModel = StarrySkyController.getInstance():getStarFieldEffectModel()
    local effects = starFieldEffectModel:getStarEffectGroup(fieldConfig.effect_group)

    local maxLevel = currLevel + 5
    self.displayedItems = {}
    for i=1,maxLevel do
        if effects[i].effect_value then
            table.insert(self.displayedItems, effects[i])
        end
    end
end

function StarrySkyStarLevelExplainUI:createTableView()
	self.m_tableView = cc.TableView:create(self.ui.m_pTableViewNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_pTableViewNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end

function StarrySkyStarLevelExplainUI:cellSizeForTable(tab, idx)
    return 533, 40
end

function StarrySkyStarLevelExplainUI:tableCellAtIndex(tab, idx)
    idx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then
        cell = cc.Layer:create()
        local levelLabel = cc.Label:createWithSystemFont("", "Helvetica", 19, cc.size(0.0,0))
        levelLabel:setTag(1)
        levelLabel:setTextColor(cc.c4b(0xfb, 0xeb, 0xbb, 0xff))
        levelLabel:setPosition(50,20)
        levelLabel:setAnchorPoint(0, 0.5)
        cell:addChild(levelLabel)

        local attributeLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
        attributeLabel:setTag(2)
        attributeLabel:setTextColor(cc.c4b(0x93, 0x93, 0x93, 0xff))
        attributeLabel:setPosition(280, 20)
        attributeLabel:setAnchorPoint(0, 0.5)
        cell:addChild(attributeLabel)

        local valueLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
        valueLabel:setTag(3)
        valueLabel:setTextColor(cc.c4b(0x12, 0xc3, 0x26, 0xff))
        valueLabel:setPosition(400, 20)
        valueLabel:setAnchorPoint(0, 0.5)
        cell:addChild(valueLabel)
    end
    local levelLabel = cell:getChildByTag(1)
    levelLabel:setString("LV."..tostring(self.displayedItems[idx].level))

    local attributeLabel = cell:getChildByTag(2)
    local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(self.displayedItems[idx].effect))
    attributeLabel:setString(desc)

    local valueLabel = cell:getChildByTag(3)
    local effectFormatStr = DataController.LuaEffectController:getEffectFormatStr(self.displayedItems[idx].effect, self.displayedItems[idx].effect_value)
    valueLabel:setString(effectFormatStr)
    return cell
end

function StarrySkyStarLevelExplainUI:numberOfCellsInTableView(tab)
    return #self.displayedItems
end

function StarrySkyStarLevelExplainUI:onCloseButtonClicked()
    self:call("closeSelf")
end

return StarrySkyStarLevelExplainUI