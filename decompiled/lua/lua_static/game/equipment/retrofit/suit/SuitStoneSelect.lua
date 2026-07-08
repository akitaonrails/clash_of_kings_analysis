-- @Author: yanwei
-- @Date: 2022-01-13 17:00:39
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-01-13 17:00:39
-- 套装宝石选择
local Utils = Drequire('game.formationTrain.utils.Utils')
local SuitStoneSelect = class('SuitStoneSelect', PopupBaseView)
local SuitStoneSelectCell = class('SuitStoneSelect', CCTableViewCell)
local SuitStoneSelectItem = class('SuitStoneSelectItem', cc.Layer)

local SumItem = 5

function SuitStoneSelect:create(equipInfo, idx)
    local view = SuitStoneSelect.new()
    CCBLoadFile('SuitStoneSelect', view)
    if view:initView(equipInfo, idx) then
        return view
    end
end

function SuitStoneSelect:initView(equipInfo, idx)
    if self:init(true, 0) == false then
    	return false
	end
    self:call('setModelLayerOpacity', 0)
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self.control = EquipRetrofitController:getInstance()
    self.retrofitModel = self.control:getRetrofitModel()
    self.m_equipInfo = equipInfo
    self.m_idx = idx --位置
    self.m_dataList = {}
    self.m_tableView = Utils.createTableView({parent = self.m_listNode, owner = self})

    self.m_lblDesc:setString(getLang('52376369'))--52376369=提示:不同品质属性相同，但成功率不同。
    return true
end

function SuitStoneSelect:updateView()
    -- body
    self.m_dataList = self.retrofitModel:getRetrofitSuitItmes(self.m_equipInfo)

    Utils.reloadData(self.m_tableView)
end

function SuitStoneSelect:cellSizeForTable(tab, idx)
    idx = idx + 1
	if idx > #self.m_dataList then
		return 0, 0
	end
	local data = self.m_dataList[idx]
	if data.open == true then
		return 640, 240+110
	end
	return 640, 110
end

function SuitStoneSelect:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = SuitStoneSelectCell:create(self.m_idx)
        cell:setParentView(self)
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)
    return cell
end

function SuitStoneSelect:numberOfCellsInTableView(tab)
    return #self.m_dataList
end

function SuitStoneSelect:onTouchBegan( x, y )
	self.touchBegan = false
	if not isTouchInside(self.m_listNode, x, y) and self:isVisible() then
		self.touchBegan = true
		return true
	end
end

function SuitStoneSelect:onTouchMoved(x, y)
end

function SuitStoneSelect:onTouchEnded(x, y)
	if self.touchBegan and not isTouchInside(self.m_listNode, x, y) then
		self:call('closeSelf')
	end
end

function SuitStoneSelect:onClickItem(row, col)
    -- 点击cell
    for i,v in ipairs(self.m_dataList) do
        v.open = false
        v.openIdx = -1
    end
    local cellData = self.m_dataList[row]
    if cellData then
        cellData.open = true
        cellData.openIdx = col
    end
    Utils.reloadData(self.m_tableView)
end

function SuitStoneSelect:onSelectItem()
    -- 选择
    self:call('closeSelf')
end

function SuitStoneSelect:onEnter()
    gNotifierCenter:listen(Events.EquipRetrofitSuitsChangeClickStoneItem, self.onClickItem, self)
    gNotifierCenter:listen(Events.EquipRetrofitSuitsChangeSelectStoneItem, self.onSelectItem, self)

    self:updateView()
end

function SuitStoneSelect:onExit()
    gNotifierCenter:ignoreScope(self)
end


-----------------SuitStoneSelectCell-----------------
function SuitStoneSelectCell:create(pos)
    local cell = SuitStoneSelectCell.new()
    CCBLoadFile('SuitStoneSelectCell', cell)
    cell:initCell(pos)
    return cell
end

function SuitStoneSelectCell:initCell(pos)
    self.control = EquipRetrofitController:getInstance()
    self.configModel = self.control:getConfigModel()
    self.m_pos = pos
    self.m_items = {}
    for i = 1, SumItem do
        local item = SuitStoneSelectItem:create()
        self.m_mainNode:addChild(item)
        item:setPositionX((i - 1) * 125)
        table.insert(self.m_items, item)
    end

    self.m_lblDesc:setString(getLang('52376252')) --52376252=套装属性
    CCCommonUtilsForLua:setButtonTitle(self.m_btn, getLang('4515010')) --4515010=放置
    CCCommonUtilsForLua:setButtonTitle(self.m_mergeBtn, getLang('52237122')) --52237122=合成
end

function SuitStoneSelectCell:setParentView(view)
    self.m_parentView = view
end

function SuitStoneSelectCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    local list = info.list or {}
    local openIdx = -1
    if info.open then
        openIdx = info.openIdx or openIdx
    end
    for i = 1, SumItem do
        local itemData = list[i]
        local item = self.m_items[i]
        item:setVisible(not not itemData)
        if itemData then
            item:refreshItem(itemData, i, i==openIdx)
        end
    end
    -- 刷新属性
    local open = info.open
    if not open then
        self.m_detailNode:setVisible(false)
        self.m_mainNode:setPositionY(55)
    else
        openIdx = info.openIdx or 1
        self.m_detailNode:setVisible(true)
        self.m_mainNode:setPositionY(290.0)
        self.m_arrowSpr:setPositionX(self.m_items[openIdx]:getPositionX()+70)
        local itemData = list[openIdx]
        local itemId = itemData.config.item_id
        local itemNum = Utils.getItemNum(itemId)
        self.m_btn:setEnabled(itemNum>0)

        --pros
        local suitCfg = self.configModel:getSuitDataById(itemData.config.suit_id)
        local buffs = itemData.buffs
        local max = math.max(6, #buffs)
        for i = 1, max do
            local suitBuff = buffs[i]
            self['m_nodePro'..i]:setVisible(not not suitBuff)
            if suitBuff then
                local m_sprSuit = self['m_sprSuit'..i]
                local m_lblPro = self['m_lblPro'..i]
                local icon = CCLoadSprite:loadResource(string.format("%s.png", suitCfg.icon))
                m_sprSuit:setSpriteFrame(icon)
                local dialog = {getLang('190002'),'(', suitBuff:call('getNeedEquipCnt'),'):',getLang(suitBuff:call('getShowDia')),suitBuff:call('getBuffStr')}
                dialog = table.concat(dialog, '')
                m_lblPro:setString(dialog)
            end
        end
    end
end

function SuitStoneSelectCell:onClickBtn()
    -- 安装
    local openIdx = self.m_info.openIdx or 1
    local config = self.m_info.list[openIdx].config
    gNotifierCenter:trigger(Events.EquipRetrofitSuitsChangeSelectStoneItem, config, self.m_pos)
end

function SuitStoneSelectCell:onClickMergeBtn()
    -- 合成
    self.m_parentView:call('closeSelf')
    -- jump
    local info = self.m_info
    local list = info.list or {}
    local openIdx = info.openIdx or 1
    local itemData = list[openIdx]
    local itemId = itemData.config.item_id

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("MateCreateView"), "name")
    dict:setObject(CCString:create(tostring(itemId)), "itemId")
    dict:setObject(CCString:create("0"), "type")
    dict:setObject(CCString:create("0"), "count")
    dict:setObject(CCString:create("0"), "nextCount")
    LuaController:call("openPopViewInLua", dict)
end

---------------SuitStoneSelectItem----------------
function SuitStoneSelectItem:create()
    local item = SuitStoneSelectItem.new()
    CCBLoadFile('SuitStoneSelectItem', item)
    item:initItem()
    return item
end

function SuitStoneSelectItem:initItem()
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
end

function SuitStoneSelectItem:refreshItem(info, idx, open)
    self.m_info = info
    self.m_idx = idx
    self.m_open = open
    self.m_markSpr:setVisible(open)
    local itemId = info.config.item_id
    self.m_iconNode:removeAllChildren()
    CCCommonUtilsForLua:createGoodsIcon(itemId, self.m_iconNode, cc.size(90, 90))
    local count = Utils.getItemNum(itemId)
    self.m_numLabel:setString(count)
end

function SuitStoneSelectItem:onTouchBegan( x, y )
	self.touchX = 0
	self.touchY = 0
	self.touchCell = false
	if isTouchInsideVis(self.m_touchNode, x, y) then
		self.touchX = x
		self.touchY = y
		self.touchCell = true
		return true
	end
end

function SuitStoneSelectItem:onTouchMoved(x, y)
	if self.touchCell and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 100 then
        self.touchCell = nil
    end
end

function SuitStoneSelectItem:onTouchEnded(x, y)
	if self.touchCell and self.m_touchNode:isVisible() then
		self:onTouchCell()
	end
end

function SuitStoneSelectItem:onTouchCell()
    -- body
    gNotifierCenter:trigger(Events.EquipRetrofitSuitsChangeClickStoneItem, self.m_info.row, self.m_info.col)
end

return SuitStoneSelect