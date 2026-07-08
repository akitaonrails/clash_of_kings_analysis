--[[ 
    QuickSwitchEquipmentLayer_v2020
    快速切换装备图层
 ]]
local QuickSwitchEquipmentLayer_v2020 = class("QuickSwitchEquipmentLayer_v2020", function() return cc.Layer:create() end)

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local BTN_COUNT = 3

function QuickSwitchEquipmentLayer_v2020.create()
	local view = QuickSwitchEquipmentLayer_v2020.new()
	Drequire("game.QuickEquipment.QuickSwitch.QuickSwitchEquipmentLayer_ui"):create(view)
	if view:initView() then
		return view
	end
end

function QuickSwitchEquipmentLayer_v2020:initView()
    QuickEquipmentController_v2020.getInstance():initSettingListData()
    for i = 1, BTN_COUNT do
        self.ui["m_lableGroup"..i]:setString(i)
    end
    self.v_controller = require("game.QuickEquipment_v2020.QuickSwitchEquipmentController_v2020").getInstance()
    self:setSelect()
    return true
end

function QuickSwitchEquipmentLayer_v2020:setSelect()
    self.v_curIndex = self.v_controller:getCurIndex()
    if self.v_curIndex > 0 and self.v_curIndex < 4 then
        self.ui.m_sprSelect:setVisible(true)
        self.ui.m_sprSelect:setPosition(self.ui['m_sprGroup'..self.v_curIndex]:getPosition())
    else
        self.ui.m_sprSelect:setVisible(false)
    end
end

function QuickSwitchEquipmentLayer_v2020:onEnter()
    registerScriptObserver(self, self.setSelect, "QuickSwitchEquipmentLayer_v2020:setSelect")
end

function QuickSwitchEquipmentLayer_v2020:onExit()
    unregisterScriptObserver(self, "QuickSwitchEquipmentLayer_v2020:setSelect")
end

function QuickSwitchEquipmentLayer_v2020:onClickBtnGroup1()
    self:onClickBtn(1)
end

function QuickSwitchEquipmentLayer_v2020:onClickBtnGroup2()
    self:onClickBtn(2)
end

function QuickSwitchEquipmentLayer_v2020:onClickBtnGroup3()
    self:onClickBtn(3)
end

function QuickSwitchEquipmentLayer_v2020:onClickBtn(index)
    if self.v_curIndex == index then
        return
    end
    LogController:sendUserBehaviorEvent("top", 1, "switchEquipment")
    
    local vipLimitMin = atoi(QuickEquipmentController_v2020.getInstance().v_vipLimitMin)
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

    --今日不再提示
    local _stamp = CCUserDefault:sharedUserDefault():getIntegerForKey("QuickSwitchEquipmentDialog_v2020", 0)
    local _isToday = ActivityController:call("checkIsToday", _stamp)
    if _isToday then
        self.v_controller:setIndex(index)
    else
        local view = Drequire("game.QuickEquipment_v2020.QuickSwitchEquipmentDialog_v2020").create(index)
        PopupViewController:addPopupView(view)
    end
end

return QuickSwitchEquipmentLayer_v2020