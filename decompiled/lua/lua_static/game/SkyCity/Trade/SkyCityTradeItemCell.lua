
local SkyCityTradeItemCell = class("SkyCityTradeItemCell", cc.Layer)

function SkyCityTradeItemCell:create(onSelectCallback)
    local view = SkyCityTradeItemCell.new()
    Drequire("game.SkyCity.Trade.SkyCityTradeItemCell_ui"):create(view, 0)
	if view:initView(onSelectCallback) == false then
		return nil
	end
  	return view
end

function SkyCityTradeItemCell:initView(onSelectCallback)
    self.ctl = require("game.SkyCity.Trade.SkyCityTradeController").getInstance()
    self.ctlOrnament = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_infoBtn, getLang("9711730"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("10200271"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("101274"))

    self.onSelectCallback = onSelectCallback
    if onSelectCallback == nil then 
        self.ui.m_useBtn:setVisible(false)
    end

    return true
end

function SkyCityTradeItemCell:updateIconPos()
    if self:isExpand() and self.canExpand then 
        self.ui.m_itemsNode:setPositionY(240)
    else
        self.ui.m_itemsNode:setPositionY(0)
    end
end

function SkyCityTradeItemCell:updateDesNode(data)
    self.ui.m_desNode:setVisible(self:isExpand())
    if not self.canExpand then return end
    if data==nil then return end

    self.ui.m_isUse:setVisible(false)
    if data.scItemType == self.ctl.SCTradeItemType.Good then
        local toolInfo = ToolController:call("getToolInfoForLua", tonumber(data.id))
        if toolInfo then
            local name = toolInfo:getProperty("name")
            self.ui.m_nameLabel:setString(getLang(name))
            local des = toolInfo:getProperty("des")
            self.ui.m_desLabel:setString(getLang(des))
        end
        self.ui.m_honorLabel:setVisible(false)
    elseif data.scItemType == self.ctl.SCTradeItemType.Ornament then
        if data.config == nil then return end
        self.ui.m_nameLabel:setString(getLang(data.config.name))
        self.ui.m_desLabel:setString(getLang(data.config.description))
        self.ui.m_honorLabel:setString(getLang("52679972", CC_CMDITOA(data.honor)))
        self.ui.m_honorLabel:setVisible(true)
    end
end

function SkyCityTradeItemCell:expand(itemData)
    local isSelected = not self.icons[itemData.tableCellIndex+1].data.uidata.selected
    for _, v in pairs(self.icons) do
        v:setSelected(false)
    end

    self.icons[itemData.tableCellIndex+1]:setSelected(isSelected)
    if isSelected then 
        self.curSelectedItemData = itemData
        self:updateDesNode(itemData)
        self.ui.m_arrowSpr:setPositionX(90+itemData.tableCellIndex*140)
    else
        self.curSelectedItemData = nil
        self:updateDesNode(nil)
    end
    
    self:updateIconPos()
    gNotifierCenter:trigger("SkyCityItemExpand", self.cellIndex, isSelected, itemData)
end

function SkyCityTradeItemCell:refreshCell(data, idx, canExpand, choosePosIdx)
    self.canExpand = canExpand
    if self.icons == nil then 
        self.icons = {}
    end
    self.data = data
    self.cellIndex = idx
    self.choosePosIdx = choosePosIdx
    local iconClick = function(itemData)
        self:expand(itemData)
    end

    for i = 1, 4 do
        if i<= #data then 
            local oneItemData = data[i]
            data[i].tableCellIndex = i-1
            if self.canExpand then
                data[i].clickCallback = iconClick
            end
            if i> #self.icons then
                self.icons[i] = Drequire("game.SkyCity.Trade.SkyCityTradeItem"):create(oneItemData)
            end
            self.icons[i]:setPositionX((i-1)*140)
            self.ui.m_itemsNode:addChild(self.icons[i])

            self.icons[i]:updateData(oneItemData)
            self.icons[i]:setVisible(true)
            oneItemData.showSelectBg = true
            if oneItemData.uidata.selected then 
                self.curSelectedItemData = oneItemData
                self:updateDesNode(oneItemData)
                self.ui.m_arrowSpr:setPositionX(90+oneItemData.tableCellIndex*140)
            else
                self:updateDesNode(nil)
            end
        else
            if i<= #self.icons then
                self.icons[i]:setVisible(false)
            end
        end
    end

    self:updateIconPos()
end

function SkyCityTradeItemCell:onClickOk()
    if self.curSelectedItemData == nil then return end 
    local view = Drequire("game.SkyCity.Trade.SkyCityTradeNumConfirm"):create(self.curSelectedItemData, self.choosePosIdx)
    PopupViewController:addPopupView(view)
end

function SkyCityTradeItemCell:isExpand()
    for _, v in pairs(self.data) do
        if v.uidata.selected then 
            return true
        end
    end
    return false
end

return SkyCityTradeItemCell