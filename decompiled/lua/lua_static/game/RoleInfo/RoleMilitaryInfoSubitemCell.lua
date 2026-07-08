--[[
    RoleMilitaryInfoSubitemCell
    领主详情-军事能力-子项目-元素
]]

local RoleMilitaryInfoSubitemCell = class("RoleMilitaryInfoSubitemCell", function()
    return cc.Layer:create()
end)
function RoleMilitaryInfoSubitemCell:create(cellInfo)
    local view = RoleMilitaryInfoSubitemCell.new()
    Drequire("game.RoleInfo.RoleMilitaryInfoSubitemCell_ui"):create(view)
    if view:initView(cellInfo) then
        return view
    end
    return false
end

function RoleMilitaryInfoSubitemCell:ctor()

end

function RoleMilitaryInfoSubitemCell:initView(cellInfo)
    self.m_cellInfo = cellInfo
    tolua.cast(self.ui.m_progress, "cc.ProgressTimer")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("9700322"))   -- 9700322=前往
    self:setData(self.m_cellInfo)
    return true
end

function RoleMilitaryInfoSubitemCell:setData(cellInfo, index)
    -- dump(self.m_cellInfo, "RoleMilitaryInfoSubitemCell data")
    self.m_cellInfo = cellInfo
    self.ui.m_nameTxt:setString(getLang(self.m_cellInfo.Type_name))
    local max_num = tonumber(self.m_cellInfo.Max_num)
    local cur_num = self.m_cellInfo.value
    self.ui.m_dataTxt:setString(string.format("%.1f%%/%.1f%%", cur_num, self.m_cellInfo.Max_num))
    self.ui.m_progress:setPercentage(cur_num/max_num*100)
end

function RoleMilitaryInfoSubitemCell:onEnter()

end

function RoleMilitaryInfoSubitemCell:onExit()

end

function RoleMilitaryInfoSubitemCell:onClickGotoBtn()
    -- self.m_data.task_go_type 跳转类型
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.m_cellInfo.task_go_type, self.m_cellInfo.task_go)
end


return RoleMilitaryInfoSubitemCell
