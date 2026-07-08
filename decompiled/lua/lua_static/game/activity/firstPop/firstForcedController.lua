local _instance = nil

------------------------------------ 强制弹出的Cell处理 start ------------------------------------

local function showTestView()
	if true then
		local view = Drequire("game.association.AssociationView"):create(2, nil)
		PopupViewController:addPopupView(view, false, false)
		return true
	end
end

-- -------------- 隐私协议
local function showPermitApproveView()
	-- dump("------lijinpeng showPermitApproveView")
	if CCCommonUtilsForLua:isFunOpenByKey("permitApprove") then
		local permit = PlayerInfoController:getPermitApprove();
		if permit == 0 then
			-- dump("------lijinpeng showPermitApproveView true")
			local view = Drequire("game.setting.PermitDisapprovalViewForEU"):create(1)
			PopupViewController:addPopupView(view,fasle,fasle)
		end
	end
end

-- 台湾隐私协议
local function showPolicyViewTW()
    if CCCommonUtilsForLua:isFunOpenByKey("tw_policy") then
        local region = PlayerInfoController:getRegCountry()
        local userBanner = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("userBanner")
        local curLanguage = LocalController:call("getLanguageFileName")
        local isTwUser = (region == "TW" or userBanner == "TW") and curLanguage == "zh_TW"
        if isTwUser and not PlayerInfoController:getAgreePolicyTW() then
            local view = Drequire("game.CommonPopup.PrivacyPolicyViewForTW"):create()
            PopupViewController:addPopupView(view)
        end
    end
end

-- 新增类型，则新增对应的key及 check、open函数
local forcedViewListTbl = {
	-- ["showTestView"] = {checkFunc = showTestView},
	["permit_approve"] = {checkFunc = showPermitApproveView},
    ["policy_tw"] = {checkFunc = showPolicyViewTW},
}
------------------------------------ 强制弹出的Cell处理 Ended ------------------------------------
local firstForcedController = class("firstForcedController")
firstForcedController.__index = firstForcedController

function firstForcedController.getInstance()
	if not _instance then
		_instance = firstForcedController.new()
	end

	return _instance
end

function firstForcedController.purge()
	if _instance then
		_instance:purgeData()
	end
	_instance = nil
end

function firstForcedController:ctor()
	-- self:activityShowEnterView()
	-- self.regCountryTbl = nil
end

function firstForcedController:purgeData()
	-- 释放相关数据
	-- unregisterScriptObserver(self, MSG_OLD_EXCHANGE_INIT)
	-- self.popTime = nil
	-- self.regCountryTbl = nil
end

function firstForcedController:checkForcedView()
	for _, data in pairs(forcedViewListTbl) do
		if data.checkFunc() then
			local firstPopController = require("game.activity.firstPop.firstPopController").getInstance()
			firstPopController:setPopViewShow(false)
			return
		end
	end
end

return firstForcedController
