-------------------------------------------- RoleCrossbattleStatusCell Start --------------------------------------------
local RoleCrossbattleStatusCell = class("RoleCrossbattleStatusCell", function()
    return cc.Layer:create()
end)

function RoleCrossbattleStatusCell:create(idx)
    local ret = RoleCrossbattleStatusCell.new()
    Drequire("game.role.RoleCrossbattleStatusCell_ui"):create(ret)
    return ret
end

function RoleCrossbattleStatusCell:refreshCell(info , idx)
    self.m_info = info
    -- dump(info, "RoleCrossbattleStatusCell:refreshCell info is: ")
    if info.index % 2 == 0 then
        -- self.ui.m_bg1:setVisible(false)
        self.ui.m_bg1:setOpacity(100);
    else
        self.ui.m_bg1:setOpacity(200);
        -- self.ui.m_bg1:setVisible(true)
    end

    self.ui.m_nameTxt:setString(getLang(info.dailog))
    -- 纯数字显示，会转化为 ***,***
    if info.beNumber then
        self.ui.m_valueTxt:setString(CC_CMDITOA(info.value))
    else
        self.ui.m_valueTxt:setString(info.value)
    end
end

function RoleCrossbattleStatusCell:onEnter()
end

function RoleCrossbattleStatusCell:onExit()
end
-------------------------------------------- RoleCrossbattleStatusCell End --------------------------------------------

return RoleCrossbattleStatusCell