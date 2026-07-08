-- @Author: yanwei
-- @Date:   2020-07-15 10:31:54
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-15 10:59:37
--中奖概率
local FTLuckDrawProbability = class('FTLuckDrawProbability', PopupBaseView)

function FTLuckDrawProbability:create(  )
	local view = FTLuckDrawProbability.new();
	Drequire('game.formationTrain.luck.FTLuckDrawProbability_ui'):create(view, 0, contenSize)
	if view:initView() then
		return view
	end
end

function FTLuckDrawProbability:initView(  )
	self:registerTouchFuncs()
	self.ui.m_nameLabel:setString(getLang('350406'))--350406=获得概率
	--  <ItemSpec id="formation_probability" k1="2;60|3;30|4;8|5;2"/>
	local rateStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "formation_probability", "k1") or ''
	if rateStr == '' then
		return false
	end
	local dialogs = {
		[2] = getLang('139284'),--=绿色品质
		[3] = getLang('139285'),--=蓝色品质
		[4] = getLang('139286'),--=紫色品质
		[5] = getLang('139287'),--=橙色品质
	}
	local rates = string.split(rateStr, '|')
	for i, v in ipairs(rates) do
		local infos = string.split(v, ';')
		if #infos>=2 then
			local quality = infos[1]
			local value = infos[2]
			local node = self.ui['m_Node'..quality]
			if node then
				self.ui['m_name'..quality]:setString(dialogs[tonumber(quality)])
				self.ui['m_rate'..quality]:setString(value..'%')
			end
		end
	end

	local luckyRateStr = luaXmlController:getPropByIdGroup("data_config", "formation_probability", "k2")
	local luckyRateTbl = string.splitNSep(luckyRateStr, '|;')
	if not table.isNilOrEmpty(luckyRateTbl) and self:isInLuckyDay() then
		for k,v in ipairs(luckyRateTbl) do
			local lucky_quality = v[1]
			local lucky_value = v[2]
			-- 9711234=+{0}%
			if atoi(lucky_value) > 0 then
				self.ui['m_luckyRate'..lucky_quality]:setString(getLang('9711234', lucky_value))
			elseif atoi(lucky_value) < 0 then
				self.ui['m_luckyRate'..lucky_quality]:setString(lucky_value..'%')
			end
		end
	end

	return true
end

function FTLuckDrawProbability:onTouchBegan(  )
	PopupViewController:call("getInstance"):call("goBackPopupView")
	return true
end

function FTLuckDrawProbability:onTouchMoved( ... )
	
end

function FTLuckDrawProbability:onTouchEnded( ... )
	-- body
end

function FTLuckDrawProbability:isInLuckyDay(  )
	local luckyDay = CLuckdayController:call("getInstance")
	local left = luckyDay:call("getRemainTimes")
	if luckyDay:call("checkLuckyDayType", 11) and left > 0 then
		return true
	end
	return false
end

return FTLuckDrawProbability