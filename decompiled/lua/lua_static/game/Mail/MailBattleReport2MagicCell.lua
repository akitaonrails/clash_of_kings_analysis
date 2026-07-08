--[[ 
	新战报-魔法单元格
	2019.10.29	Awen
 ]]

local MailBattleReport2MagicCell = class("MailBattleReport2MagicCell",function ()
	return cc.Layer:create()
end)
MailBattleReport2MagicCell.__index = MailBattleReport2MagicCell

function MailBattleReport2MagicCell:create()
	local ret = MailBattleReport2MagicCell.new()
    Drequire("game.Mail.MailBattleReport2MagicCell_ui"):create(ret)
    return ret
end

function MailBattleReport2MagicCell:refreshCell(info, idx)
	-- dump(self.ui, 'aaaaa', 10)
	self.ui.m_nodePic:removeAllChildren()

	if info.skillId then
		self.ui.m_sprLock:setVisible(false)
		self.ui.m_nodeDesc:setVisible(true)
		
		-- 图标
		local _iconName = CCCommonUtilsForLua:call("getPropByIdGroup","magic_activation", info.skillId, "icon") .. ".png"
		local _itemIcon = CCLoadSprite:createSprite(_iconName)
		CCCommonUtilsForLua:call('setSpriteMaxSize', _itemIcon, 100)
		self.ui.m_nodePic:addChild(_itemIcon)
		
		-- 名称
		local _nameId = CCCommonUtilsForLua:call("getPropByIdGroup","magic_activation", info.skillId,"name")
		self.ui.m_labelName:setString(getLang(_nameId))

		-- 等级
		if info.level then
			self.ui.m_labelLevel:setString("Lv." .. info.level)
		end

		-- 星级
		self.ui.m_nodeStar:removeAllChildren()
		local _star = atoi(info.star)
		for i = 1, _star do
			local spr = CCLoadSprite:createSprite('icon_xingxing01.png')
			spr:setPosition(cc.p((i - 1) * 20 + 8, 0))
			spr:setScale(0.4)
			self.ui.m_nodeStar:addChild(spr)
		end

	else
		self.ui.m_sprLock:setVisible(true)
		self.ui.m_nodeDesc:setVisible(false)
	end
end

return MailBattleReport2MagicCell