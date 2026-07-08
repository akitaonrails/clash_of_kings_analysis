-------------------------------------------- FactionInfoViewCell Start --------------------------------------------
local PicDesTableView = Drequire("game.common.PicDesTableView")
local WeatureSkillInfoCell = class("WeatureSkillInfoCell", cc.TableViewCell)

function WeatureSkillInfoCell:create(idx)
    local ret = WeatureSkillInfoCell.new()
    Drequire("game.NewWorld.WeatureSkillInfoCell_ui"):create(ret)
    return ret
end

function WeatureSkillInfoCell:refreshCell(info , idx)
    local effectInfo = info.para1
    local effectValueInfo = info.para2
    local effectVec = string.split(effectInfo, '|')
    local effectValueVec = string.split(effectValueInfo,'|')
    local ret = DataController.LuaEffectController:getEffectFormatConfigByEffect(effectVec[idx + 1])
    local value = DataController.LuaEffectController:getEffectFormatStr(effectVec[idx + 1], effectValueVec[idx + 1],"%d")
    self.ui.m_descTxt:setString(getLang(ret.desc))
    self.ui.m_value:setString(value)
end

function WeatureSkillInfoCell:onEnter()
end

function WeatureSkillInfoCell:onExit()
end

return WeatureSkillInfoCell

