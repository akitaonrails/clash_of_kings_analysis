NewDailyActiveWeeklyBoxInfoCell = class("NewDailyActiveWeeklyBoxInfoCell",
	function()
		return cc.Layer:create()
	end
)
NewDailyActiveWeeklyBoxInfoCell.__index = NewDailyActiveWeeklyBoxInfoCell

local EFFECT_VALUE_DAILY_ACTIVE = 6002 -- 付费用：日常活跃（含周常）奖励提高

local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function NewDailyActiveWeeklyBoxInfoCell:create(dict)
	local view = NewDailyActiveWeeklyBoxInfoCell.new(dict)
	if view:initView(dict) then
		return view
	end
	return nil
end

function NewDailyActiveWeeklyBoxInfoCell:initView(dict)
	local ccbiUrl = "NewDailyActiveWeeklyBoxInfoCell"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(node)
	self:setContentSize(node:getContentSize())
	self:setData(dict)
	self.m_selectSprite:setVisible(false)
	return true
end

function NewDailyActiveWeeklyBoxInfoCell:setData(dict)
	self.m_iconSpNode:removeAllChildren()
	self.m_iconNumLabel:setString("")

	if dict and dictToLuaTable(dict) then
		LibaoCommonFunc.createRewardItemInfo(dictToLuaTable(dict), self.m_iconSpNode, 76, nil, self.m_iconNumLabel, nil, true)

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

function NewDailyActiveWeeklyBoxInfoCell:setSelectedState(isSelected)
	self.m_selectSprite:setVisible(isSelected)
end

return NewDailyActiveWeeklyBoxInfoCell