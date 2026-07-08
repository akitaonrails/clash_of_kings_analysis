local TipsEventManager = {}

--神器进阶
local TipsEvent_Crown_Advance = "TipsEvent_Crown_Advance"
--兵种进阶
local TipsEvent_Army_Advance = "TipsEvent_Army_Advance"
--龙晶洗练
local TipsEvent_DragonClass_Baptize = "TipsEvent_DragonClass_Baptize"
--svip商店
local TipsEvent_Svip_Store = "TipsEvent_Svip_Store"

function TipsEventManager:canTipsEventShow(dict)
	local eventShow = false
	if dict then
		local tipType = dict:valueForKey("tipType"):getCString()
		if tipType == TipsEvent_Crown_Advance then
			eventShow = require("game.crown.CrownAdvanceTipEventObj"):canTipsEventShow()
		elseif tipType == TipsEvent_Army_Advance then
			eventShow = require("game.army.ArmyAdvanceTipEventObj"):canTipsEventShow()
		elseif tipType == TipsEvent_DragonClass_Baptize then
			eventShow = require("game.longjing.DragonClassTipEventObj"):canTipsEventShow()
		elseif tipType == TipsEvent_Svip_Store then
			eventShow = require("game.Vip.VipStoreTipEventObj"):canTipsEventShow()
		end
	end
	dict:setObject(CCString:create(tostring(eventShow)), "eventShow")
end

function TipsEventManager:tipsEventGoto(dict)
	if dict then
		local tipType = dict:valueForKey("tipType"):getCString()
		if tipType == TipsEvent_Crown_Advance then
			require("game.crown.CrownAdvanceTipEventObj"):tipsEventGoto()
		elseif tipType == TipsEvent_Army_Advance then
			require("game.army.ArmyAdvanceTipEventObj"):tipsEventGoto()
		elseif tipType == TipsEvent_DragonClass_Baptize then
			require("game.longjing.DragonClassTipEventObj"):tipsEventGoto()
		elseif tipType == TipsEvent_Svip_Store then
			require("game.Vip.VipStoreTipEventObj"):tipsEventGoto()
		end
	end
end

--标记今天已经做过了 eventId可查看前台表tip_event
function TipsEventManager:signHaveDoneToday(tipType)
	local key = "TipsEventDoneTime"
	if tipType == TipsEvent_Crown_Advance then
		key = key .. "510039"
	elseif tipType == TipsEvent_Army_Advance then
		key = key .. "510040"
	elseif tipType == TipsEvent_Svip_Store then
		key = key .. "510042"
	end

	if key then
		local now = GlobalData:call("getTimeStamp")
		cc.UserDefault:getInstance():setIntegerForKey(key, now)
		cc.UserDefault:getInstance():flush()
	end
end

return TipsEventManager