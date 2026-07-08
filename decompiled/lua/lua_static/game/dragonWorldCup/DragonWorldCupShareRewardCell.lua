----------------------DragonWorldCupShareRewardCell----------------------
local DragonWorldCupShareRewardCell = class("DragonWorldCupShareRewardCell",
	function()
		return cc.Layer:create()
	end
)
DragonWorldCupShareRewardCell.__index = DragonWorldCupShareRewardCell

function DragonWorldCupShareRewardCell:create(rewardInfo)
	local view = DragonWorldCupShareRewardCell.new()
	Drequire("game.dragonWorldCup.DragonWorldCupShareCell_ui"):create(view, 1)
	if view:initView(rewardInfo) then
		return view
	end 
end

function DragonWorldCupShareRewardCell:initView(rewardInfo)
	local name = ""
	local icon  = ""

	local rewardType = tonumber(rewardInfo.type) or 0
    MyPrint("rewardType", rewardType)
	local value = tonumber(rewardInfo.value) or 0
    local id = 0
	if rewardType == RewardTypeConfig.R_GOODS then
        local valueObj = rewardInfo.value
        id = tonumber(valueObj.id) or 0
		name = RewardController:call("getNameByType", rewardType, id)
		icon = RewardController:call("getPicByType", rewardType, id)
        value = tonumber(valueObj.num) or 0
	elseif rewardType == RewardTypeConfig.R_EFFECT then
		name = CCCommonUtilsForLua:call("getNameById", tostring(value))
		if name == "" then
			if value == 502600 then
				name = getLang("138074")
			elseif value == 502601 then
				name = getLang("138075")
			elseif value == 502602 then
				name = getLang("138076")
			end
		end

		icon = CCCommonUtilsForLua:call("getICon", tostring(value))
		value = 1
	else
		if rewardType == RewardTypeConfig.R_DRAGON_MODEL then
			name = getLang("140357")
		elseif rewardType == RewardTypeConfig.R_DRAGON_RING then
			name = getLang("140358")
		else 
			name = RewardController:call("getNameByType", rewardType, id)
		end

		icon = RewardController:call("getPicByType", rewardType, value)
	end

	--self.ui.m_nameTxt:setString(name)

	local t = "X" .. CC_CMDITOA(value)
    if rewardType == RewardTypeConfig.R_EFFECT then t = "" end
	self.ui.m_numLabel:setString(t)

	local color = 2
	if rewardType == RewardTypeConfig.R_GOODS then
		local toolInfo = ToolController:call("getToolInfoByIdForLua", id)
        if toolInfo then
        	color = toolInfo:getProperty("color")
        end
    elseif (rewardType == RewardTypeConfig.R_EFFECT or rewardType == RewardTypeConfig.R_CRYSTAL or rewardType == RewardTypeConfig.R_WIN_POINT 
    			or rewardType == RewardTypeConfig.R_GOLD or rewardType == RewardTypeConfig.R_DRAGON_MODEL or rewardType == RewardTypeConfig.R_DRAGON_RING) then
    	color = 5
    end
    local colorBg = CCCommonUtilsForLua:call("getToolBgByColor", color)

    self.ui.m_colorBg:setSpriteFrame(CCLoadSprite:call("loadResource", colorBg))

    local icon = CCLoadSprite:call("createSprite", icon)
    self.ui.m_picNode:addChild(icon)

	return true
end

return DragonWorldCupShareRewardCell