

local SkyCityBagGoodsCell = class("SkyCityBagGoodsCell", cc.Layer)

function SkyCityBagGoodsCell:create()
    local view = SkyCityBagGoodsCell.new()
    Drequire("game.SkyCity.Bag.SkyCityBagGoodsCell_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function SkyCityBagGoodsCell:initView()
    self.ctl = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
    -- self.isExpand = false
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("672464"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_infoBtn, getLang("52571009"))
    -- self:updateIconPos()
    -- self:updateDesNode(nil)
    return true
end

function SkyCityBagGoodsCell:updateIconPos()
    if self:isExpand() then 
        self.ui.m_itemsNode:setPositionY(240)
    else
        self.ui.m_itemsNode:setPositionY(0)
    end
end

function SkyCityBagGoodsCell:updateDesNode(data)
    -- dump(data)
    self.ui.m_desNode:setVisible(self:isExpand())
    if data==nil then return end

    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(data.id))
    if toolInfo then
        local name = toolInfo:getProperty("name")
        self.ui.m_nameLabel:setString(getLang(name))
        local des = toolInfo:getProperty("des")
        self.ui.m_desLabel:setString(getLang(des))

        local type = toolInfo:getProperty("type")
        self.ui.m_priceNode:setVisible(type==116)
    end

    -- if data==nil or data.config == nil then return end
    -- self.ui.m_nameLabel:setString(getLang(data.config.name))
    -- self.ui.m_desLabel:setString(getLang(data.config.description))
    -- self.ui.m_useBtn:setVisible(data.config.use=="1")
end

function SkyCityBagGoodsCell:retract()
    for _, v in pairs(self.icons) do
        v:setSelected(false)
    end
    -- self.isExpand = false
    self.curSelectedItemData = nil
    self:updateIconPos()
    self:updateDesNode(nil)
end

function SkyCityBagGoodsCell:expand(itemData)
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
    gNotifierCenter:trigger("SkyCityBagCellExpand", self.cellIndex, isSelected)
end

function SkyCityBagGoodsCell:isExpand()
    -- dump(self.data)
    for _, v in pairs(self.data) do
        if v.uidata.selected then 
            return true
        end
    end
    return false
end

function SkyCityBagGoodsCell:refreshCell(data, idx)
    if self.icons == nil then
        self.icons = {}
    end
    -- dump(data)
    self.data = data
    self.cellIndex = idx
    local iconClick = function(itemData)
        self:expand(itemData)
    end

    for i = 1, 4 do
        if i<= #data then 
            data[i].tableCellIndex = i-1
            if i> #self.icons then
                self.icons[i] = Drequire("game.SkyCity.Bag.SkyCityGoodItem"):create(iconClick)
            end
            self.icons[i]:setPositionX(50+(i-1)*140)
            self.ui.m_itemsNode:addChild(self.icons[i])
            self.icons[i]:updateData(data[i])
            self.icons[i]:setVisible(true)
            if self.data[i].uidata.selected then
                self.curSelectedItemData = self.data[i]
                self:updateDesNode(self.data[i])
                self.ui.m_arrowSpr:setPositionX(115+self.data[i].tableCellIndex*140)
            else
                self:updateDesNode(nil)
            end

            if idx == 0 and i == 1 then 
                LuaScriptGuideController:getInstance():addUI("SkyHome_Bag_Item_1", self.icons[i])
                LuaScriptGuideController:getInstance():addUI("SkyHome_Bag_PUW_Use", self.ui.m_useBtn)
            end
        else
            if i<= #self.icons then
                self.icons[i]:setVisible(false)
            end
        end
    end

    self:updateIconPos()
end

--开箱子
function SkyCityBagGoodsCell:onClickUseBtnClick()
    if self.curSelectedItemData == nil then return end 
    self.ctl:useBox(self.curSelectedItemData.id)
end

--查看箱子的信息
function SkyCityBagGoodsCell:onClickInfoBtnClick()
    if self.curSelectedItemData == nil then return end 
    self.ctl:showBoxInfo(self.curSelectedItemData.id)
end

return SkyCityBagGoodsCell