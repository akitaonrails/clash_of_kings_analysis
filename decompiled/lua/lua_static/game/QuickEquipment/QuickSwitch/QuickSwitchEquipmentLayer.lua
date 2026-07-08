--[[ 
    快速切换装备图层
    2019.8.23   Awen
 ]]
local QuickSwitchEquipmentLayer = class("QuickSwitchEquipmentLayer", function() return cc.Layer:create() end)
local BTN_COUNT = 3

function QuickSwitchEquipmentLayer.create()
	local view = QuickSwitchEquipmentLayer.new()
	Drequire("game.QuickEquipment.QuickSwitch.QuickSwitchEquipmentLayer_ui"):create(view)
	if view:initView() then
		return view
	end
end

function QuickSwitchEquipmentLayer:initView()
    Dprint('QuickSwitchEquipmentLayer:initView')

    QuickEquipmentController:initSettingListData()
    for i = 1, BTN_COUNT do
        self.ui["m_lableGroup"..i]:setString(i)
    end
    self.v_controller = require("game.QuickEquipment.QuickSwitch.QuickSwitchEquipmentController").getInstance()
    self:setSelect()
    return true
end

function QuickSwitchEquipmentLayer:setSelect()
    self.v_curIndex = self.v_controller:getCurIndex()
    if self.v_curIndex > 0 and self.v_curIndex < 4 then
        self.ui.m_sprSelect:setVisible(true)
        self.ui.m_sprSelect:setPosition(self.ui['m_sprGroup'..self.v_curIndex]:getPosition())
    else
        self.ui.m_sprSelect:setVisible(false)
    end
end

function QuickSwitchEquipmentLayer:onEnter()
    registerScriptObserver(self, self.setSelect, "QuickSwitchEquipmentLayer:setSelect")
end

function QuickSwitchEquipmentLayer:onExit()
    unregisterScriptObserver(self, "QuickSwitchEquipmentLayer:setSelect")
end

function QuickSwitchEquipmentLayer:onClickBtnGroup1()
    self:onClickBtn(1)
end

function QuickSwitchEquipmentLayer:onClickBtnGroup2()
    self:onClickBtn(2)
end

function QuickSwitchEquipmentLayer:onClickBtnGroup3()
    self:onClickBtn(3)
end

function QuickSwitchEquipmentLayer:onClickBtn(index)
    Dprint('QuickSwitchEquipmentLayer:onClickBtn', index)
    if self.v_curIndex == index then
        return
    end
    LogController:sendUserBehaviorEvent("top", 1, "switchEquipment")

    if CCCommonUtilsForLua:isFunOpenByKey('user_onekey_reload_switch') then
        local vipLimitMin = atoi(QuickEquipmentController.getInstance().v_vipLimitMin)
        if GlobalDataCtr.getPlayerVipLevel() < vipLimitMin then
            -- 173100=该功能将在您的VIP等级达到{0}后开启\n点击按钮立即前往提高VIP等级！
            local function confirm()
                local vipView = Drequire("game.Vip.VipDetailView"):create()
                PopupViewController:addPopupInView(vipView)
            end

            local view = YesNoDialog:show(getLang("173100", vipLimitMin), confirm)
            YesNoDialog:showCancelButton(view)
            return
        end 
        if GlobalDataCtr.getPlayerVipEndTime()<getWorldTime() then
            local function confirm()
                local vipView = Drequire("game.Vip.VipDetailView"):create()
                PopupViewController:addPopupInView(vipView)
            end

            -- 173101=您的VIP状态已过期，无法使用该功能
            local view = YesNoDialog:show(getLang("173101"), confirm)
            YesNoDialog:showCancelButton(view)
            return
        end
    end

    --今日不再提示
    local _stamp = CCUserDefault:sharedUserDefault():getIntegerForKey("QuickSwitchEquipmentDialog", 0)
    local _isToday = ActivityController:call("checkIsToday", _stamp)
    if _isToday then
        self.v_controller:setIndex(index)
    else
        local view = Drequire("game.QuickEquipment.QuickSwitch.QuickSwitchEquipmentDialog").create(index)
        PopupViewController:addPopupView(view)
    end
end

return QuickSwitchEquipmentLayer