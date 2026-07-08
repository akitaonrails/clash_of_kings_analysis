-- 周卡任务Cell
local GreenServerCardTaskCell = class("GreenServerCardTaskCell", function() return CCTableViewCell:new() end)

function GreenServerCardTaskCell:create()
    local cell = GreenServerCardTaskCell.new()
    Drequire("game.GreenServerCard.GreenServerCardTaskCell_ui"):create(cell)
    if cell:initView() == false then
        return nil
    end
    return cell
end

function GreenServerCardTaskCell:initView()
    return true
end

function GreenServerCardTaskCell:refreshCell(info, idx)
    self.m_info = info

    local desc = info.xmlData.desc
    local paramStr = info.xmlData.param
    if not string.isNilOrEmpty(desc) then
        if not string.isNilOrEmpty(paramStr) then
            local params = string.split(paramStr, ";")
            self.ui.m_des:setString(getLang(desc, unpack(params)))
        else
            self.ui.m_des:setString(getLang(desc))
        end
    else
        self.ui.m_des:setString("")
    end
end

-- 点击前往
function GreenServerCardTaskCell:onClickGoto()
    if self.m_info and self.m_info.xmlData then
        PopupViewController:call("removeAllPopupView")
        CCCommonUtilsForLua.jumpToTarget(self.m_info.xmlData.type, self.m_info.xmlData.gotype)
    end
end

return GreenServerCardTaskCell
