-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能鉴赏-以进阶分类 Cell
local DragonSkillAppreciateCell = class("DragonSkillAppreciateCell", cc.TableViewCell)
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
local CELL_NUM = 4
function DragonSkillAppreciateCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillAppreciateCell.ccbi",0,nil,true)
end

function DragonSkillAppreciateCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedMgr").getInstance()
    end
    return self.m_mgrIns
end

function DragonSkillAppreciateCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    self.ui.m_groupHeadNode:setVisible(info.isTitle)
    self.ui.m_baseNode:setVisible(not info.isTitle)
    if info.isTitle then
        self.ui.m_typeText:setString(info.typeKey)
    else
        for i = 1, CELL_NUM do
            local tmpData = info[i]
            local nodeName = self.ui['m_skillNode' .. i]
            nodeName:setVisible(not table.isNilOrEmpty(tmpData))
            if not table.isNilOrEmpty(tmpData) then
                local picNode = self.ui['m_picNode' .. i]
                local nameLabel = self.ui['m_nameLabel' .. i]
                local advancedBg = self.ui['m_advancedBg' .. i]
                advancedBg:setVisible(atoi(tmpData.advanced_level) > 0)
                --品阶背景icon
                ---DragonSkillUtils.setAdvancedLevelBg(advancedBg,tmpData.advanced_level,CCSize(165,210))
                DragonSkillUtils.setAdvancedLevelBg(advancedBg,tmpData.advanced_level)
                self:setData(tmpData, picNode, nameLabel)
            end
        end
    end
end

function DragonSkillAppreciateCell:setData(data, baseNode, nameLabel)
    baseNode:removeAllChildren()
    local itemId = data.id
    local params = {
        is_obtain = data.is_obtain,
        check_obtain = true,
        is_bling = data.quality == '5' and data.is_obtain == 1,
        beTouch = true,
    }
    -- DragonSkillUtils.createDragonSkillCircleIcon(baseNode, itemId, 70, params)
    DragonSkillUtils.createDragonSkillCircleIcon(baseNode, itemId, 90, params)
    local skillLevel = 1
    local name = luaXmlController:getPropByIdGroup("dragon_skill", itemId, "name")
    nameLabel:setString(getLang(name))
end

return DragonSkillAppreciateCell