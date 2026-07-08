local DragonClassTipEventObj = {}

function DragonClassTipEventObj:canTipsEventShow( )
	local refTimes = EquipmentController:call("getInstance"):getProperty("m_refineTimes")
    local freeTimes = EquipmentController:call("getInstance"):getProperty("m_refineFreeTimes")
    local maxColor = EquipmentController:call("getMaxPropertyLongjingColor")
    return freeTimes > refTimes and maxColor > 1 --绿色不能洗炼
end

function DragonClassTipEventObj:tipsEventGoto( )
	local EquipLongjingView = Drequire("game.longjing.EquipLongjingView")

	local maxColor = EquipmentController:call("getMaxPropertyLongjingColor")
	local view = EquipLongjingView:create(maxColor)
	PopupViewController:addPopupInView(view, true, true)
end

return DragonClassTipEventObj