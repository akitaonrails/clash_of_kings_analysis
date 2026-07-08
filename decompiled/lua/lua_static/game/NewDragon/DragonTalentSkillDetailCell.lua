--[[
	龙天赋技能详情视图单元格
	2018.5.25	Awen
 ]]--

local DragonTalentSkillDetailCell = class("DragonTalentSkillDetailCell", function()
    return cc.Layer:create()
end)

function DragonTalentSkillDetailCell.create()
    local ret = DragonTalentSkillDetailCell.new()
    require("game.NewDragon.DragonTalentSkillDetailCell_ui"):create(ret)
    return ret
end

function DragonTalentSkillDetailCell:refreshCell(info , idx)
	-- dump(info,"DragonTalentSkillDetailCell:refreshCell+++"..idx)
    local level = info.level
    local param = info.param
    local isCurLevel = info.isCurLevel

    self.ui.m_levelLabel:setString(level)
    self.ui.m_paramLabel:setString(param)
    self.ui.m_selectSprite:setVisible(isCurLevel)
    self.ui.m_paramLabelExt:setString("")

    if not table.isNilOrEmpty(info.curParamExt)
    and not table.isNilOrEmpty(info.curIsperExt) then
        local strExt = ""
        for k, v in ipairs(info.curParamExt) do
            local curParam = v
            if info.curIsperExt[k]=='1' then
                curParam = curParam ..'%'
            end
            if k == 1 then
                strExt = curParam
            else
                strExt = string.format("%s/%s",strExt, curParam)
            end
        end
        self.ui.m_paramLabelExt:setString(strExt)
    end
end


return DragonTalentSkillDetailCell