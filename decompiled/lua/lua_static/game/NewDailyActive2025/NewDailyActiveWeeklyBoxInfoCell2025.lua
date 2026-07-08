NewDailyActiveWeeklyBoxInfoCell2025 = class("NewDailyActiveWeeklyBoxInfoCell2025",
	function()
		return cc.Layer:create()
	end
)
NewDailyActiveWeeklyBoxInfoCell2025.__index = NewDailyActiveWeeklyBoxInfoCell2025

local EFFECT_VALUE_DAILY_ACTIVE = 6002 -- 付费用：日常活跃（含周常）奖励提高

local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function NewDailyActiveWeeklyBoxInfoCell2025:create(data)
	local view = NewDailyActiveWeeklyBoxInfoCell2025.new(data)
	if view:initView(data) then
		return view
	end
	return nil
end

function NewDailyActiveWeeklyBoxInfoCell2025:initView(data)
	local ccbiUrl = "NewDailyActiveWeeklyBoxInfoCellV2"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(node)
	self:setContentSize(node:getContentSize())
	self:setData(data)
	self.m_selectSprite:setVisible(false)
	return true
end

function NewDailyActiveWeeklyBoxInfoCell2025:setData(data)
	self.m_iconSpNode:removeAllChildren()
	self.m_iconNumLabel:setString("")

	if data then
		LibaoCommonFunc.createRewardItemInfo(data, self.m_iconSpNode, 76, nil, self.m_iconNumLabel, nil, true)

		-- 特权周卡
		if CCCommonUtilsForLua:isFunOpenByKey("status_card") then
			local effctValue = CCCommonUtilsForLua:call("getEffectValueByNum", EFFECT_VALUE_DAILY_ACTIVE)
			if effctValue > 0 then
				local addLabel = cc.LabelBMFont:create("x" .. (1 + effctValue / 100), "pve_fnt_boss.fnt")
				if addLabel then
					addLabel:setScale(0.5)
					addLabel:setAnchorPoint(cc.p(1, 1))
					addLabel:setPosition(38, 38 + 4)
					self.m_iconSpNode:addChild(addLabel)
				end
			end
		end
	end
end

function NewDailyActiveWeeklyBoxInfoCell2025:setSelectedState(isSelected)
	self.m_selectSprite:setVisible(isSelected)
end

return NewDailyActiveWeeklyBoxInfoCell2025