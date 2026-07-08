--[[
    AlliancePropertyBuildSubitemCell
    联盟-军事能力-按建筑显示Cell
]]

local AlliancePropertyBuildSubitemCell = class("AlliancePropertyBuildSubitemCell", function()
    return cc.Layer:create()
end)
function AlliancePropertyBuildSubitemCell:create(cellInfo)
    local view = AlliancePropertyBuildSubitemCell.new()
    Drequire("game.RoleInfo.RoleMilitaryInfoSubitemCell_ui"):create(view)
    if view:initView(cellInfo) then
        return view
    end
    return false
end

function AlliancePropertyBuildSubitemCell:ctor()

end

function AlliancePropertyBuildSubitemCell:initView(cellInfo)
    self.m_cellInfo = cellInfo
    tolua.cast(self.ui.m_progress, "cc.ProgressTimer")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("9700322"))   -- 9700322=前往
    self.ui.m_gotoBtn:setVisible(false)
    self:setData(self.m_cellInfo)
    return true
end

function AlliancePropertyBuildSubitemCell:setData(cellInfo, index)
    self.m_cellInfo = cellInfo
    self.ui.m_nameTxt:setString(getLang(self.m_cellInfo.effort_name))
    local max_num = tonumber(self.m_cellInfo.Max_num)
    local cur_num = self.m_cellInfo.value
    self.ui.m_dataTxt:setString(string.format("%.1f%%/%.1f%%", cur_num, self.m_cellInfo.Max_num))
    self.ui.m_progress:setPercentage(cur_num/max_num*100)
end

function AlliancePropertyBuildSubitemCell:onEnter()

end

function AlliancePropertyBuildSubitemCell:onExit()

end

return AlliancePropertyBuildSubitemCell
