--[[ 
	新战报-英雄技能单元格
	2019.10.29	Awen
 ]]

local MailBattleReport2HeroCell = class("MailBattleReport2HeroCell",function ()
	return cc.Layer:create()
end)
MailBattleReport2HeroCell.__index = MailBattleReport2HeroCell

function MailBattleReport2HeroCell:create()
	local ret = MailBattleReport2HeroCell.new()
    Drequire("game.Mail.MailBattleReport2HeroCell_ui"):create(ret)
    return ret
end

function MailBattleReport2HeroCell:refreshCell(info, idx)
	self.ui.m_nodePic:removeAllChildren()

	if info.skillId then
		
		-- 图标
		local _iconName = CCCommonUtilsForLua:call("getPropByIdGroup","general_skill", info.skillId, "icon") .. ".png"
		local _itemIcon = CCLoadSprite:createSprite(_iconName)
		CCCommonUtilsForLua:call('setSpriteMaxSize', _itemIcon, 100)
		CCCommonUtilsForLua:setSpriteGray(_itemIcon, info.obtain < 1)
		self.ui.m_nodePic:addChild(_itemIcon)
		
		-- 名称
		local _nameId = CCCommonUtilsForLua:call("getPropByIdGroup","general_skill", info.skillId,"name")
		self.ui.m_labelName:setString(getLang(_nameId))
	end
end

return MailBattleReport2HeroCell