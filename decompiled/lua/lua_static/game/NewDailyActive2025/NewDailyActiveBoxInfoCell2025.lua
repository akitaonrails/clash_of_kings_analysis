NewDailyActiveBoxInfoCell2025 = class("NewDailyActiveBoxInfoCell2025",
	function()
		return cc.Layer:create()
	end
)
NewDailyActiveBoxInfoCell2025.__index = NewDailyActiveBoxInfoCell2025

local EFFECT_VALUE_DAILY_ACTIVE = 6002 -- 付费用：日常活跃（含周常）奖励提高

local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

local activityRewardConfig = {
	["57753"]={
		icon="lingzhushilian_jifen.png",
		name="52666133",
		field="trial_point",
		bg="Common666_wupin_BG_jin.png",	-- Common666_wupin_BG_zi.png, Common666_wupin_BG_lan.png
		scale=0.8
	},
	["57771"]={
		icon="item_36014056.png",
		name="53120006",
		field="trial_point",
		bg="Common666_wupin_BG_jin.png",	-- Common666_wupin_BG_zi.png, Common666_wupin_BG_lan.png
		scale=0.65
	}
}

function NewDailyActiveBoxInfoCell2025:create(data)
	local view = NewDailyActiveBoxInfoCell2025.new(data)
	if view:initView(data) then
		return view
	end
	return nil
end

function NewDailyActiveBoxInfoCell2025:initView(data)
	local ccbiUrl = "NewDailyActiveBoxInfoCellV2"
	local proxy = cc.CCBProxy:create()
	local bg = CCBReaderLoad(ccbiUrl, proxy, self)
	CCLoadSprite:call("loadDynamicResourceByName", "goods_01_ext5")
	self:addChild(bg)
	self:setContentSize(bg:getContentSize())
	self:setData(data)
	return true
end

function NewDailyActiveBoxInfoCell2025:setData(data)
	self.m_iconSpNode:removeAllChildren()
	self.m_infoTTF:setString("")
	self.m_numTTF:setString("")

	if data then
		if data.type == "48" then
			local config = activityRewardConfig[data.value.activityId]
			if config then
				local bg = CCLoadSprite:createSprite(config.bg)
				bg:setScale(0.6)
				self.m_iconSpNode:addChild(bg)
				local icon = CCLoadSprite:createSprite(config.icon)
				icon:setScale(config.scale)
				self.m_iconSpNode:addChild(icon)
				self.m_infoTTF:setString(getLang(config.name))
				self.m_numTTF:setString("x"..tostring(data.value[config.field]))
			end
		else
			LibaoCommonFunc.createRewardItemInfo(data, self.m_iconSpNode, 57, self.m_infoTTF, self.m_numTTF)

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
end

return NewDailyActiveBoxInfoCell2025