local StarrySkyDomainUI = class("StarrySkyDomainUI", PopupBaseView)
local StarrySkyDomainCell = class("StarrySkyDomainCell", cc.Layer)

local marginTop = 40
local marginBottom = 20
local iconHeight = 150
local span = 10
local textHeight = 30

local titleHeight = 60
local expandBGExtraHeight = 30
local cellSpan = 15

local function calcIconLayerHeight(itemCount)
    if itemCount == 0 then return 0 end
    
    local rowHeight = iconHeight + span * 2 + textHeight
    local rows = math.floor((itemCount-1) / 3) + 1
    return marginTop + marginBottom + rows * rowHeight
end

local function calcIconPosByIndex(index, totalHeight)
    local row = math.floor(index / 3)
    local col = index % 3
    local x = col * 190 + 95
    local rowHeight = iconHeight + span * 2 + textHeight
    local y = totalHeight - (marginTop + iconHeight/2 + rowHeight * row)
    return x,y
end

function StarrySkyDomainCell:create(expandCallback, itemSelectedCallback)
    local node = StarrySkyDomainCell.new()
	Drequire("game.NightCity.StarrySky.view.StarrySkyDomainCell_ui"):create(node, 1)
    node:initNode(expandCallback, itemSelectedCallback)
	return node
end

function StarrySkyDomainCell:initNode(expandCallback, itemSelectedCallback)
    self.ui.m_pTitleLabel:setString(getLang("672828"))
    self.expanded = false
    self.expandCallback = expandCallback
    self.itemSelectedCallback = itemSelectedCallback
    self:initTouchEvent()
end

function StarrySkyDomainCell:initTouchEvent()
    local worldPos = nil
    local function touchHandle( eventType, x, y )
		if eventType == "began" then
            worldPos = ccp(x, y)
			return true
		elseif eventType == "ended" then
			if ccpDistance(worldPos, ccp(x, y)) < 5 then
				for k,v in pairs(self.icons) do
                    if isTouchInside(v, x, y) then
                        if v.locked then
                            CCCommonUtilsForLua:call("flyHint", "", "", getLang("672849", v.unlockLevel), 1, 0, true)
                        else
                            self:onStarFieldClicked(v.starFieldId)
                        end
                        return
                    end
                end
			end
		end

        return false
    end
    self.ui.m_pIconLayerBG:registerScriptTouchHandler(touchHandle)
    self.ui.m_pIconLayerBG:setSwallowsTouches(false)
end

function StarrySkyDomainCell:onStarFieldClicked(starFieldId)
    if self.itemSelectedCallback then
        self.itemSelectedCallback(starFieldId)
    end
    print("onStarFieldClicked", starFieldId)
end

function StarrySkyDomainCell:refreshCell(index, expanded)
    self.index = index
    self.expanded = expanded
    self.icons = {}

    local groupModel = StarrySkyController.getInstance():getStarFieldGroupModel()
    local groupConfig = groupModel:getItemByIndex(index)
    local fieldModel = StarrySkyController.getInstance():getStarFieldModel()
    local playerLevelModel = StarrySkyController.getInstance():getPlayerLevelModel()
    local playerLevel = StarrySkyController.getInstance():getPlayerData():getLevel()

    self.ui.m_pTitleLabel:setString(getLang(groupConfig.name))
    if expanded then
        self.ui.m_pExpandBtnSprite:setRotation(90)
        local itemCount = fieldModel:itemCountForGroup(groupConfig.group)
        local totalHeight = calcIconLayerHeight(itemCount)

        local groupData, sortedKeys = fieldModel:getGroupById(groupConfig.group)
        if not groupData then
            return
        end

        self.ui.m_pIconLayer:removeAllChildren()
        self.ui.m_pNameBGLayer:removeAllChildren()
        self.ui.m_pNameLayer:removeAllChildren()

        local index = 0
        for k,v in pairs(sortedKeys) do
            local icon = CCLoadSprite:createSprite(groupData[v].icon..".png")
            icon.starFieldId = groupData[v].id
            table.insert(self.icons, icon)
            self.ui.m_pIconLayer:addChild(icon)
            local x,y = calcIconPosByIndex(index, totalHeight)
            icon:setPosition(x, y)

            local unlockLevel = playerLevelModel:getStarFieldUnlockLevel(groupData[v].id)
            if playerLevel < unlockLevel then
                icon.locked = true
                icon.unlockLevel = unlockLevel
                local mask = CCLoadSprite:createSprite("icon_12xingzuo_zhezhao.png")
                self.ui.m_pIconLayer:addChild(mask)
                mask:setPosition(x, y)

                local lock = CCLoadSprite:createSprite("Common666_icon_lock.png")
                self.ui.m_pIconLayer:addChild(lock)
                lock:setScale(0.6)
                lock:setPosition(x, y)
            end

            local nameBG = CCLoadSprite:createSprite("Common666_technology_11.png")

            local textPos = ccp(x, y - iconHeight/2 - span - textHeight/2)
            nameBG:setPosition(textPos)
            self.ui.m_pNameBGLayer:addChild(nameBG)

            local name = CCLabel:createWithSystemFont(getLang(groupData[v].name), "Helvetica", 24)
            name:setPosition(textPos)
            self.ui.m_pNameLayer:addChild(name)
            index = index + 1
        end

        self.ui.m_pExpandNode:setVisible(true)
        self.ui.m_pIconLayerBG:setTouchEnabled(true)

        self.ui.m_pExpandBG:setContentSize(cc.size(608, totalHeight + 100))
        self.ui.m_pIconLayerBG:setContentSize(cc.size(570, totalHeight))

        self.ui.m_pWholeNode:setPositionY(totalHeight + expandBGExtraHeight + cellSpan)
    else
        self.ui.m_pExpandBtnSprite:setRotation(-90)
        self.ui.m_pExpandNode:setVisible(false)
        self.ui.m_pWholeNode:setPositionY(0)
        self.ui.m_pIconLayerBG:setTouchEnabled(false)
    end
end

function StarrySkyDomainCell:onExpandOrCollapse()
    self.expanded = not self.expanded
    if self.expandCallback then
        self.expandCallback(self.index, self.expanded)
    end
end

---------------------------------------------------------------------------------------------

function StarrySkyDomainUI:create()
    local node = StarrySkyDomainUI.new()
    Drequire("game.NightCity.StarrySky.view.StarrySkyDomainUI_ui"):create(node, 0)
    node:initNode()
    return node
end

function StarrySkyDomainUI:initNode()
    local model = StarrySkyController.getInstance():getStarFieldGroupModel()
    self.cellSize = model:itemCount()
    self.expandStatus = {true}

    self.ui.m_pTitleLabel:setString(getLang("672828"))
    self.ui.m_pAttributeTitleLabel:setString(getLang("672839"))
    self.ui.m_pAttributeTitleLabel2:setString(getLang("672839"))
    self.attributes = {}

    self:switchTableViewStyle(true)
end

function StarrySkyDomainUI:registerEvents()
    gNotifierCenter:listen("starry_sky_all_field_data_fetched", self.refreshAllAttributes, self)
end

function StarrySkyDomainUI:unregisterEvents()
    gNotifierCenter:ignore("starry_sky_all_field_data_fetched", self.refreshAllAttributes, self)
end

function StarrySkyDomainUI:onEnter()
    self:registerEvents()
    StarrySkyController.getInstance():reqAllStarFieldData()
end

function StarrySkyDomainUI:onExit()
    self:unregisterEvents()
end

function StarrySkyDomainUI:refreshAllAttributes(data)
    self.attributes = {}
    for k,v in pairs(data.effect) do
        table.insert(self.attributes, {effect=k, value=v})
    end

    self.ui.m_pTotalPower:setString(CC_CMDITOA(data.power))
    self.ui.m_pTotalPower2:setString(CC_CMDITOA(data.power))

    local sz = self.ui.m_pPowerIcon:getContentSize()
    local w1 = sz.width * 0.6
    local sz = self.ui.m_pTotalPower:getContentSize()
    local w2 = sz.width
    local w = w1 + w2 + 15
    self.ui.m_pPowerIcon:setPositionX(-w/2)
    self.ui.m_pPowerIcon2:setPositionX(-w/2)
    self.ui.m_pTotalPower:setPositionX(-w/2 + w1 + 15)
    self.ui.m_pTotalPower2:setPositionX(-w/2 + w1 + 15)
    self.m_attribTableView:reloadData()
end

function StarrySkyDomainUI:attributeCellSizeForTable(tab, idx)
    return 500, 30
end

function StarrySkyDomainUI:attributeTableCellAtIndex(tab, idx)
    idx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then
        cell = cc.Layer:create()
        local attributeLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
        attributeLabel:setTag(1)
        attributeLabel:setTextColor(cc.c4b(0xec, 0xdc, 0xaa, 0xff))
        attributeLabel:setPosition(0, 10)
        attributeLabel:setAnchorPoint(0, 0.5)
        cell:addChild(attributeLabel)

        local valueLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
        valueLabel:setTag(2)
        valueLabel:setTextColor(cc.c4b(0xff, 0xff, 0xff, 0xff))
        valueLabel:setPosition(410, 10)
        valueLabel:setAnchorPoint(0, 0.5)
        cell:addChild(valueLabel)
    end

    local attributeLabel = cell:getChildByTag(1)
    local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(self.attributes[idx].effect))
    attributeLabel:setString(desc)

    local valueLabel = cell:getChildByTag(2)
    local effectFormatStr = DataController.LuaEffectController:getEffectFormatStr(self.attributes[idx].effect, self.attributes[idx].value)
    valueLabel:setString(effectFormatStr)
    return cell
end

function StarrySkyDomainUI:attributeNumberOfCellsInTableView(tab)
    return #self.attributes
end

function StarrySkyDomainUI:initTableView(expanded)
    if self.m_tableView then
        self.m_tableView:removeFromParent()
    end
    local x, y =self.ui.m_pTitleNode:getPosition()
    local size = cc.Director:getInstance():getVisibleSize()
    local top = y - 90
    local bottom = expanded and 200 or 400
    self.ui.m_pTableViewNode:setContentSize(cc.size(size.width, top-bottom))
    self.ui.m_pTableViewNode:setPositionY((top+bottom)/2)

    self.m_tableView = cc.TableView:create(cc.size(size.width, top-bottom))
    self.m_tableView:setAnchorPoint(0.5, 0.5)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_pTableViewNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end

function StarrySkyDomainUI:initAttributesTableView(expanded)
    if self.m_attribTableView then
        self.m_attribTableView:removeFromParent()
    end

    local displayedNode = nil
    local hideNode = nil
    local parentNode = self.ui.m_pAttribTableNode
    if expanded then
        displayedNode = self.ui.m_pAttributeNode
        hideNode = self.ui.m_pAttributeNode2
        parentNode = self.ui.m_pAttribTableNode
    else
        displayedNode = self.ui.m_pAttributeNode2
        hideNode = self.ui.m_pAttributeNode
        parentNode = self.ui.m_pAttribTableNode2
    end
    displayedNode:setVisible(true)
    hideNode:setVisible(false)

    local size = parentNode:getContentSize()
    self.m_attribTableView = cc.TableView:create(size)
    self.m_attribTableView:setAnchorPoint(0.5, 0.5)
	self.m_attribTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_attribTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_attribTableView:setDelegate()
	self.m_attribTableView:registerScriptHandler(function(tab, idx) return self:attributeCellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_attribTableView:registerScriptHandler(function(tab, idx) return self:attributeTableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_attribTableView:registerScriptHandler(function(tab) return self:attributeNumberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    parentNode:addChild(self.m_attribTableView)
    self.m_attribTableView:reloadData()
end

function StarrySkyDomainUI:switchTableViewStyle(expanded)
    expanded = false -- 2025.7.9,策划需求变动,所以这里临时强制设置为false,以防之后策划需求再变,这样之后随时改回来
    self:initTableView(expanded)
    self:initAttributesTableView(expanded)
end

function StarrySkyDomainUI:onReturnButtonClicked()
    self:call("closeSelf")
end

function StarrySkyDomainUI:onHelpClicked()
    LuaController:call("showFAQ", StarrySkyController.faqID)
end

function StarrySkyDomainUI:cellSizeForTable(tab, idx)
    idx = idx + 1
    if self.expandStatus[idx] then
        local groupModel = StarrySkyController.getInstance():getStarFieldGroupModel()
        local groupConfig = groupModel:getItemByIndex(idx)
        local fieldModel = StarrySkyController.getInstance():getStarFieldModel()
        local itemCount = fieldModel:itemCountForGroup(groupConfig.group)
        local height = calcIconLayerHeight(itemCount)
        if itemCount > 0 then
            return 640, height + titleHeight + expandBGExtraHeight + cellSpan
        else
            return 640, titleHeight
        end
    end
    return 640, titleHeight
end

function StarrySkyDomainUI:tableCellAtIndex(tab, idx)
    idx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then
        cell = StarrySkyDomainCell:create(function(index, expanded)
            self:setExpandStateForIndex(index, expanded)
            self.m_tableView:reloadData()
        end, function(starFieldId)
            local view = Drequire("game.NightCity.StarrySky.view.StarrySkyStarFieldDetailUI"):create(starFieldId)
            PopupViewController:addPopupView(view) 
        end)
    end
    cell:refreshCell(idx, self.expandStatus[idx])
    return cell
end

function StarrySkyDomainUI:numberOfCellsInTableView(tab)
    return self.cellSize
end

function StarrySkyDomainUI:setExpandStateForIndex(index, expanded)
    for i =1,self.cellSize do
        self.expandStatus[i] = false
    end
    self.expandStatus[index] = expanded
    self:switchTableViewStyle(expanded)
end

return StarrySkyDomainUI