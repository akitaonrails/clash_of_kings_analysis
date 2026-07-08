-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能进阶结果页面
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
local DragonSkillAdvancedSubShow = class("DragonSkillAdvancedSubShow", PopupBaseView)
function DragonSkillAdvancedSubShow:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillAdvancedSubShow.ccbi",0,nil,true,
    {'onCloseButtonClick'})
    self:registerTouchFuncs()
	self:initView(params)
end

function DragonSkillAdvancedSubShow:initView(params)
    self.ui.m_titleTxt:setString(getLang('671656',''))
    local skillUuid = params.petdragonSkillList[1].uuid
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", skillUuid)
    if skillInfo then
        local skillData = DragonSkillUtils.parseDragonSkillData( skillInfo )
        local itemId = skillData.itemId
        local skillLevel = skillData.level
        DragonSkillUtils.createDragonSkillCircleIcon(self.ui.m_picNode, itemId, 120)
        local name = luaXmlController:getPropByIdGroup("dragon_skill", itemId, "name")
        self.ui.m_nameLabel:setString(getLang(name))
        local descDialog = luaXmlController:getPropByIdGroup("dragon_skill", itemId, "desc")
        local descNum = DragonController:getDragonSkillDescValue(itemId, skillLevel, true, true)
        -- self.ui.m_skillDesc:setString(getLang(descDialog, tostring(descNum)))
        local text = '<s 16><c ECDCAAFF>' .. getLang(descDialog, '<s 16><c 84e9aaff>' .. tostring(descNum) .. '<s 16><c ECDCAAFF>')
        local contentLabel = IFHyperlinkText:call("create",text,cc.size(500,0), true, false)
        contentLabel:setPositionY(75)
        self.ui.m_baseNode:addChild(contentLabel)
    end
end

function DragonSkillAdvancedSubShow:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_sprBg,x,y) then
		return true
	end
	return false
end

function DragonSkillAdvancedSubShow:onTouchMoved(x, y)
end

function DragonSkillAdvancedSubShow:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_sprBg,x,y) then
		self:closeAllSubView()
	end
end

function DragonSkillAdvancedSubShow:closeAllSubView(  )
    PopupViewController:call("removeLevel4PopupView")
end

function DragonSkillAdvancedSubShow:onCloseButtonClick()
    self:closeAllSubView()
end

return DragonSkillAdvancedSubShow