
CCCommonUtilsForLua = CCCommonUtilsForLua or {}

function CCCommonUtilsForLua.onStoreBagItemClick( itemId, itemType)
    if nil == itemId then
        return 
    end

    if itemId == 211429 or itemId == 211430 then
        require("game.activity.Sacrifice.ActivitySacrificeView")
        if nil ~= ActivitySacrificeView then
            PopupViewController:call("addPopupInView", ActivitySacrificeView.create())
        end
        return
    end

    if itemId == 212054 or itemId == 212055 then --坐标侦查道具 
        local view = Drequire("game.Spy.PlayerSearchView"):create(itemId)
        PopupViewController:addPopupView(view)
    end

    if itemId == 212162 or itemId == 212163 then --57189
        if  ActivityController.getInstance():isActivityOpen("57189") then 
            ActivityController.getInstance():openActUI("57189")
        else
            
            CCCommonUtilsForLua:call("flyText",_lang("E100172"))
        end
    end

	if itemType == 52 or itemType == 53 then
		local quickUpgradeConfirmView = Drequire("game.QuickUpgrade.QuickUpgradeConfirmView"):create(itemId, itemType)
		PopupViewController:addPopupView(quickUpgradeConfirmView)
	end
end












