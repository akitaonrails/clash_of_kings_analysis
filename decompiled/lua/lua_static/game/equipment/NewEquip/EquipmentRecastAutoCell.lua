local EquipmentRecastAutoCell = class("EquipmentRecastAutoCell", function()
    return cc.Layer:create()
end)

function EquipmentRecastAutoCell:create(view, index, enble)
    local cell = EquipmentRecastAutoCell.new()
    Drequire("game.equipment.NewEquip.EquipmentRecastAutoCell_ui"):create(cell)
    if cell:initView(view, index, enble) == false then
      return nil
    end
    return cell
end

function EquipmentRecastAutoCell:initView(view, index, enble)
    self.m_enble = enble
    self.m_view = view
    self.m_index = index
    self:refreshCellUI()
    return true
end

function EquipmentRecastAutoCell:refreshCellUI()
    local allPropList = self.m_view.m_allPropList
    local id = self.m_view.m_autoIds[self.m_index]
    local info = allPropList[1]
    for i=1, #allPropList do
        local temp = allPropList[i]
        if temp.dialog1 == id then
            info = temp
            break
        end
    end
    EquipmentRecastAutoCell.refreshCell(self, info)
end

function EquipmentRecastAutoCell:setSelect(id)
    self.m_view.m_autoIds[self.m_index] = id
    self:refreshCellUI()
end

EquipmentRecastAutoCell.refreshCell = function(node, info)
    node.m_data = info
    local isRandom = info.dialog1 == "random"
    node.ui.m_random:setVisible(isRandom)
    node.ui.m_labelNode:setVisible(not isRandom)
    if node.ui.m_bg1 then
        node.ui.m_bg1:setVisible(not isRandom)
        node.ui.m_bg2:setVisible(isRandom)
        node.ui.m_lineBg1:setVisible(not isRandom)
        node.ui.m_lineBg2:setVisible(isRandom)
    end
    if info.isRandom then
        return
    end
    local dialog2Str = node.m_data.dialog2 and tostring(node.m_data.dialog2) or ""
    node.ui.m_Label1:setString(getLang(node.m_data.dialog1))
    node.ui.m_Label2:setString(dialog2Str)
    EquipmentRecastAutoCell.refreshCellColor(node, info, false)
end

EquipmentRecastAutoCell.refreshCellColor = function(node, info, isOn)
    if isOn then
        if node.m_data.libtype == 4 then
            node.ui.m_Label1:setColor(cc.c3b(255, 174, 59))
            node.ui.m_Label2:setColor(cc.c3b(255, 174, 59))
            -- node.ui.m_starSprite:setSpriteFrame(CCLoadSprite:call("loadResource",  "star1.png"))
        elseif node.m_data.libtype == 3 then 
            node.ui.m_Label1:setColor(cc.c3b(192, 54, 207))
            node.ui.m_Label2:setColor(cc.c3b(192, 54, 207))
            -- node.ui.m_starSprite:setSpriteFrame(CCLoadSprite:call("loadResource",  "star2.png"))
        elseif node.m_data.libtype == 2 then
            node.ui.m_Label1:setColor(cc.c3b(30, 149, 199))
            node.ui.m_Label2:setColor(cc.c3b(30, 149, 199))
            -- node.ui.m_starSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "star3.png"))
        elseif node.m_data.libtype == 1 then
            node.ui.m_Label1:setColor(cc.c3b(54, 225, 36))
            node.ui.m_Label2:setColor(cc.c3b(54, 225, 36))
            -- node.ui.m_starSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "star4.png"))
        end
        return
    end

    if node.m_data.libtype == 1 then
        node.ui.m_Label1:setColor(cc.c3b(86, 229, 120))
        node.ui.m_Label2:setColor(cc.c3b(86, 229, 120))
        -- node.ui.m_starSprite:setSpriteFrame(CCLoadSprite:call("loadResource",  "star1.png"))
    elseif node.m_data.libtype == 2 then 
        node.ui.m_Label1:setColor(cc.c3b(69, 153, 248))
        node.ui.m_Label2:setColor(cc.c3b(69, 153, 248))
        -- node.ui.m_starSprite:setSpriteFrame(CCLoadSprite:call("loadResource",  "star2.png"))
    elseif node.m_data.libtype == 3 then
        node.ui.m_Label1:setColor(cc.c3b(175, 73, 234))
        node.ui.m_Label2:setColor(cc.c3b(175, 73, 234))
        -- node.ui.m_starSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "star3.png"))
    elseif node.m_data.libtype == 4 then
        node.ui.m_Label1:setColor(cc.c3b(232, 119, 31))
        node.ui.m_Label2:setColor(cc.c3b(232, 119, 31))
        -- node.ui.m_starSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "star4.png"))
    end
end

function EquipmentRecastAutoCell:onLButtonClick()
    if not self.m_enble then
        return
    end
    if not self.m_view:isOpenAuto() or self.m_view:isOnAuto()  then
        return
    end
	local view = Drequire("game.equipment.NewEquip.EquipmentRecastStateView"):create(self.m_view.m_allPropList, self)
    PopupViewController:addPopupView(view)
end

return EquipmentRecastAutoCell