--[[
    EpochRightsCell
    纪元权益Cell
]]

local EpochRightsCell = class("EpochRightsCell", cc.Layer)

function EpochRightsCell:create()
	local view = EpochRightsCell.new()
	Drequire("game.Epoch.EpochRightsCell_ui"):create(view)
	if view:initView() then
		return view
	end
end

function EpochRightsCell:initView()

    return true
end

function EpochRightsCell:refreshCell(cellInfo, idx)
    self.m_idx = idx
    self.m_cellInfo = cellInfo
    
    local title = getLang(self.m_cellInfo.title)
    self.ui.m_rightLabel:setString(title)
    
    local rightsArr = string.split(self.m_cellInfo.desc, ";")
    for index, value in ipairs(rightsArr) do
        rightsArr[index] = getLang(value)
    end
    local rightStr = table.concat(rightsArr, "\n")

    -- 显示图标（带tip）
    local itemData = {
        pic  = "jiyuan_load_power.png",
        name = title,
        desc = rightStr
    }

    -- self.ui.m_iconNode:removeAllChildren()

    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconNode, 160, nil, nil, nil, true)
end

function EpochRightsCell:onEnter()

end

function EpochRightsCell:onExit()

end

return EpochRightsCell