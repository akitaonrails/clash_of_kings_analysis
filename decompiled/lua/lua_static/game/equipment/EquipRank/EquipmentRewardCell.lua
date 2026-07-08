local EquipmentRewardCell = class("EquipmentRewardCell", function()
	return cc.Layer:create()
end)

function EquipmentRewardCell:create()
	local view = EquipmentRewardCell.new()
	Drequire("game.equipment.EquipRank.EquipmentRewardCell_ui"):create(view, 0)
	return view
end

function EquipmentRewardCell:refreshCell(info, idx)
	self.ui.m_nodeTitle:setVisible(false)
	self.ui.m_nodeReward:setVisible(false)
	self.ui.m_iconNode:removeAllChildren()
	if info.cntColor then
		self.ui.m_cntLabel:setColor(info.cntColor)
	end
	
	-- 类型是1000时只显示label 
	local t = tonumber(info.type)
	if t == 1000 then
		self.ui.m_nodeTitle:setVisible(true)
		if info.label then
			self.ui.m_labelTitle:setString(info.label)
		else
			self.ui.m_labelTitle:setString("")
		end
	elseif t == -1000 then --竞技币（特殊道具）
		self.ui.m_nodeReward:setVisible(true)
		local value = info.value
		if value then
			local icon = "militaryRank_honor.png"
			local spr = CCLoadSprite:call("createSprite", icon)
			spr:setAnchorPoint(cc.p(0.5, 0.5))
			CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 48, true)
			self.ui.m_iconNode:addChild(spr)
			local dialog = "620071"
			self.ui.m_nameLabel:setString(getLang(dialog))
			if value.num then
				self.ui.m_cntLabel:setString(tostring(value.num))
			else
				self.ui.m_cntLabel:setString("")
			end
		end
	elseif t == 1 then -- 资源
		self.ui.m_nodeReward:setVisible(true)
		local value = info.value
		if value then
			local pic = CCCommonUtilsForLua:call("getResourceIconByType", tonumber(value.id))
			local nameStr = CCCommonUtilsForLua:call("getResourceNameByType", tonumber(value.id))
			local spr = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
    		local colorSpr = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 2))
			CCCommonUtilsForLua:call("setSpriteMaxSize", colorSpr, 48, true)
			CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 48, true)
    		self.ui.m_iconNode:addChild(colorSpr)
			self.ui.m_iconNode:addChild(spr)
			self.ui.m_nameLabel:setString(nameStr)
			if value.num then
				self.ui.m_cntLabel:setString(tostring(value.num))
			else
				self.ui.m_cntLabel:setString("")
			end
		end
	else--if t == 7 or t == 14 then
		-- 道具 装备
		self.ui.m_nodeReward:setVisible(true)
		local value = info.value
		if value then
			-- local colorStr = CCCommonUtilsForLua:call("getToolBgByColor", tonumber(CCCommonUtilsForLua:call("getPropById", tostring(value.id), "color")) or 0)
			-- local colorSpr = CCLoadSprite:call("createSprite", colorStr)
			-- local icon = CCCommonUtilsForLua:call("getIcon", tostring(value.id))
			-- local spr = CCLoadSprite:call("createSprite", icon)
			-- spr:setAnchorPoint(cc.p(0.5, 0.5))
			-- CCCommonUtilsForLua:call("setSpriteMaxSize", colorSpr, 48, true)
			-- CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 48, true)
			-- self.ui.m_iconNode:addChild(colorSpr)
			-- self.ui.m_iconNode:addChild(spr)
			
			LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconNode, 48, self.ui.m_nameLabel, self.ui.m_cntLabel, nil, true)
			-- local dialog = CCCommonUtilsForLua:call("getPropById", tostring(value.id), "name")
		    -- self.ui.m_nameLabel:setString(getLang(dialog))
			-- if value.num then
			-- 	self.ui.m_cntLabel:setString(tostring(value.num))
			-- else
			-- 	self.ui.m_cntLabel:setString("")
			-- end

		end
	end
end

return EquipmentRewardCell