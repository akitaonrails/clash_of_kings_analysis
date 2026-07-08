

local SkyCityOrnamentCell = class("SkyCityOrnamentCell", cc.Layer)


function SkyCityOrnamentCell:create(onSelectCallback)
    local view = SkyCityOrnamentCell.new()
    Drequire("game.SkyCity.Ornament.SkyCityOrnamentCell_ui"):create(view, 0)
	if view:initView(onSelectCallback) == false then
		return nil
	end
  	return view
end

function SkyCityOrnamentCell:initView(onSelectCallback)
    self.ctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_infoBtn, getLang("9711730"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("10200271"))
    -- self:updateIconPos()
    -- self:updateDesNode(nil)
    self.onSelectCallback = onSelectCallback
    -- dump(onSelectCallback)
    if onSelectCallback == nil then 
        self.ui.m_useBtn:setVisible(false)
    end

    return true
end

function SkyCityOrnamentCell:updateIconPos()
    if self:isExpand() then 
        self.ui.m_itemsNode:setPositionY(240)
    else
        self.ui.m_itemsNode:setPositionY(0)
    end
end

function SkyCityOrnamentCell:updateDesNode(data)
    self.ui.m_desNode:setVisible(self:isExpand())
    if data==nil or data.config == nil then return end
    self.ui.m_nameLabel:setString(getLang(data.config.name))
    self.ui.m_desLabel:setString(getLang(data.config.description))
    self.ui.m_infoBtn:setVisible(true)
    self.ui.m_isUse:setVisible( self.ctl:isUseDecorations(data) )
    self.ui.m_useBtn:setVisible(not self.ctl:isUseDecorations(data) and self.onSelectCallback ~= nil)
end

-- function SkyCityOrnamentCell:retract()
--     for _, v in pairs(self.icons) do
--         v:setSelected(false)
--     end
--     -- self.isExpand = false
--     self.curSelectedItemData = nil
--     self:updateIconPos()
--     self:updateDesNode(nil)
-- end

function SkyCityOrnamentCell:expand(itemData)
    local isVisible = self.icons[itemData.tableCellIndex+1]:isVisible()
    if not isVisible then 
        return 
    end
   
    local isSelected = not self.icons[itemData.tableCellIndex+1].data.uidata.selected
    for _, v in pairs(self.icons) do
        v:setSelected(false)
    end
    self.icons[itemData.tableCellIndex+1]:setSelected(isSelected)
    
    -- self.isExpand = isSelected
    if isSelected then 
        self.curSelectedItemData = itemData
        self:updateDesNode(itemData)
        self.ui.m_arrowSpr:setPositionX(115+itemData.tableCellIndex*140)
    else
        self.curSelectedItemData = nil
        self:updateDesNode(nil)
    end
    
    self:updateIconPos()
    gNotifierCenter:trigger("SkyCityOrnamentExpand", self.cellIndex, isSelected, itemData)
end

function SkyCityOrnamentCell:refreshCell(data, idx)
    -- dump(idx)
    if self.icons == nil then 
        self.icons = {}
    end
    self.data = data
    self.cellIndex = idx
    local iconClick = function(itemData)
        self:expand(itemData)
    end

    for i = 1, 4 do
        if i<= #data then 
            data[i].tableCellIndex = i-1
            if i> #self.icons then
                self.icons[i] = Drequire("game.SkyCity.Ornament.SkyCityOrnamentItem"):create(iconClick)
            end
            self.icons[i]:setPositionX(50+(i-1)*140)
            self.ui.m_itemsNode:addChild(self.icons[i])

            self.icons[i]:updateData(data[i])
            self.icons[i]:setVisible(true)

            if data[i].uidata.selected then 
                self.curSelectedItemData = self.data[i]
                self:updateDesNode(self.data[i])
                self.ui.m_arrowSpr:setPositionX(115+self.data[i].tableCellIndex*140)
            else
                self:updateDesNode(nil)
            end
            if idx == 0 and i == 1 then 
                LuaScriptGuideController:getInstance():addUI("SkyHome_Bag_Bauble_1", self.icons[i])
                LuaScriptGuideController:getInstance():addUI("SkyHome_Bag_Bauble_PUW_Put", self.ui.m_useBtn)
            end
        else
            if i<= #self.icons then
                self.icons[i]:setVisible(false)
            end
        end
    end

    self:updateIconPos()
end

function SkyCityOrnamentCell:onClickUseBtnClick()
    if self.onSelectCallback ~= nil and self.curSelectedItemData ~= nil then 
        self.onSelectCallback(self.curSelectedItemData)
    end
end

function SkyCityOrnamentCell:onClickInfoBtnClick()
    if self.curSelectedItemData == nil then return end 
    self.ctl:openOrnamentInfoView(self.curSelectedItemData, true)
end

function SkyCityOrnamentCell:isExpand()
    -- dump(self.data)
    for _, v in pairs(self.data) do
        if v.uidata.selected then 
            return true
        end
    end
    return false
end

return SkyCityOrnamentCell