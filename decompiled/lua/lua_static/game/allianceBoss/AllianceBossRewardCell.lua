local AllianceBossRewardCell = class("AllianceBossRewardCell", function()
    return cc.Layer:create()
end)

function AllianceBossRewardCell:create(idx)
    local ret = AllianceBossRewardCell.new()
    Drequire("game.allianceBoss.AllianceBossRewardCell_ui"):create(ret)
    return ret
end

function AllianceBossRewardCell:refreshCell(info , idx)
	if nil == info then
		return
	end
	self.ui.m_iconNode:removeAllChildren()
	-- self.m_sprChestBg:setVisible(true)
	self.ui.m_nameLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
	self.ui.m_nameLabel:setString("")
	self.ui.m_cntLabel:setString("")

	local t = tonumber(info.type)

	-- 只显示label  类型是1000时
	if t == 1000 then
		self.ui.m_nameLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
		-- self.m_sprChestBg:setVisible(false)
		if nil ~= info.label then
			self.ui.m_nameLabel:setString(info.label)
			self.ui.m_nameLabel:setColor(cc.c3b(236, 220, 170))
			self.ui.m_redBg:setVisible(true)
		end
	elseif t == 7 or t == 14 then
		-- 道具 装备
		local value = info.value
	    if nil ~= value then
	    	local colorstr = CCCommonUtilsForLua:call("getToolBgByColor", tonumber(CCCommonUtilsForLua:call("getPropById", tostring(value.id), "color")) or 0)
	    	local colorSpr = CCLoadSprite:call("createSprite", colorstr)

	    	local icon = CCCommonUtilsForLua:call("getIcon", tostring(value.id))
		    local spr = CCLoadSprite:call("createSprite", icon)
		    spr:setAnchorPoint(cc.p(0.5, 0.5))
		    CCCommonUtilsForLua:call("setSpriteMaxSize", colorSpr, 48, true)
		    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 48, true)
		    self.ui.m_iconNode:addChild(colorSpr)
		    self.ui.m_iconNode:addChild(spr)
		    local dialog = CCCommonUtilsForLua:call("getPropById", tostring(value.id), "name")
		    self.ui.m_nameLabel:setString(getLang(dialog))
		    self.ui.m_nameLabel:setColor(cc.c3b(147, 147, 147))
		    self.ui.m_redBg:setVisible(false)
		    if nil ~= value.num then
		    	self.ui.m_cntLabel:setString(tostring(value.num))
		    end
	    end
	end
end

function AllianceBossRewardCell:onEnter(  )
end

function AllianceBossRewardCell:onExit( )
end



return AllianceBossRewardCell