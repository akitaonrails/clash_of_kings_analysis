-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能进阶列表 Cell
local DragonSkillAdvancedCell = class("DragonSkillAdvancedCell", cc.TableViewCell)
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
function DragonSkillAdvancedCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillAdvancedCell.ccbi",0,viewSize,true,
    {'onClickAdvanced'})
    self.ui.m_advancedBtn:setSwallowsTouches(false)
end

function DragonSkillAdvancedCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedMgr").getInstance()
    end
    return self.m_mgrIns
end

function DragonSkillAdvancedCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    self:setData()
end

function DragonSkillAdvancedCell:setData()
    self.ui.m_picNode:removeAllChildren()
    local itemId = self.m_info.id
    self.m_baseSkillData = nil
    local canAdvanced = self.m_info.canAdvanced
    local baseSkillId = self.m_info.baseSkillId
    if baseSkillId then
        local baseSkillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(baseSkillId))
        if baseSkillInfo then
            self.m_baseSkillData = DragonSkillUtils.parseDragonSkillData( baseSkillInfo )
        end
    end
    local params = {
        is_obtain = self.m_info.is_obtain,
        check_obtain = true,
        is_bling = canAdvanced,
        bling_scale = 1.2,
    }
    DragonSkillUtils.createDragonSkillCircleIcon(self.ui.m_picNode, itemId, 80, params)
    local skillLevel = 1
    local name = luaXmlController:getPropByIdGroup("dragon_skill", itemId, "name")
	local levelStr = "Lv."..tostring(skillLevel)
    local nameAndLevel = table.concat({getLang(name)," ",levelStr})
	self.ui.m_nameLabel:setString(nameAndLevel)
    local descDialog = luaXmlController:getPropByIdGroup("dragon_skill", itemId, "desc")
    local descNum = DragonController:getDragonSkillDescValue(itemId, skillLevel, true, true)
    self.ui.m_skillDesc:setString(getLang(descDialog, tostring(descNum)))
end

function DragonSkillAdvancedCell:onClickAdvanced()
    local params = self.m_baseSkillData or { targetId = self.m_info.id }
    local view = Drequire("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedSubView"):create(params)
    PopupViewController:addPopupView(view)
end

return DragonSkillAdvancedCell