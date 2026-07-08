--[[ 
    决战暗影岛:Buff单元格
    @author: Awen
 ]]
local NA_BuffCell = class("NA_BuffCell", cc.TableViewCell)

function NA_BuffCell:create()
    local cell = NA_BuffCell.new()
    Drequire("game.NightArena.NA_BuffCell_ui"):create(cell, 0)
    return cell
end

function NA_BuffCell:refreshCell(info, idx)
    local iconFrame = CCLoadSprite:call("getSF", info.icon .. ".png")
    if iconFrame then
        self.ui.m_sprIcon:setSpriteFrame(iconFrame)
        CCCommonUtilsForLua:call('setSpriteMaxSize', self.ui.m_sprIcon, 100)
    end

    -- 
    local buff = ""
    if info.buff == 1 then
        buff = "-"
    elseif info.buff == 2 then
        buff = "+"
    end

    local show = ""
    if info.show == 0 then
        show = "%"
    end
    self.ui.m_labelName:setString(string.format("%s%s%s%s", getLang(info.name), buff, info.value, show))
end

return NA_BuffCell