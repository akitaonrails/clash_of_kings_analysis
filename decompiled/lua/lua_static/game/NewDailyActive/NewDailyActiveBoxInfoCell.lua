NewDailyActiveBoxInfoCell = class("NewDailyActiveBoxInfoCell",
	function()
		return cc.Layer:create()
	end
)
NewDailyActiveBoxInfoCell.__index = NewDailyActiveBoxInfoCell

local EFFECT_VALUE_DAILY_ACTIVE = 6002 -- 付费用：日常活跃（含周常）奖励提高

local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function NewDailyActiveBoxInfoCell:create(dict)
	local view = NewDailyActiveBoxInfoCell.new(dict)
	if view:initView(dict) then
		return view
	end
	return nil
end

function NewDailyActiveBoxInfoCell:initView(dict)
	local ccbiUrl = "NewDailyActiveBoxInfoCell"
	local proxy = cc.CCBProxy:create()
	local bg = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(bg)
	self:setContentSize(bg:getContentSize())
	self:setData(dict)
	return true
end

function NewDailyActiveBoxInfoCell:setData(dict)
	self.m_iconSpNode:removeAllChildren()
	self.m_infoTTF:setString("")
	self.m_numTTF:setString("")

	if dict and dictToLuaTable(dict) then
		LibaoCommonFunc.createRewardItemInfo(dictToLuaTable(dict), self.m_iconSpNode, 57, self.m_infoTTF, self.m_numTTF)

		-- 特权周卡
		if CCCommonUtilsForLua:isFunOpenByKey("status_card") then
			local effctValue = CCCommonUtilsForLua:call("getEffectValueByNum", EFFECT_VALUE_DAILY_ACTIVE)
			if effctValue > 0 then
				local addLabel = cc.LabelBMFont:create("x" .. (1 + effctValue / 100), "pve_fnt_boss.fnt")
				if addLabel then
					addLabel:setScale(0.4)
					addLabel:setAnchorPoint(cc.p(1, 1))
					addLabel:setPosition(29, 29 + 4)
					self.m_iconSpNode:addChild(addLabel)
				end
			end
		end
	end
end

return NewDailyActiveBoxInfoCell