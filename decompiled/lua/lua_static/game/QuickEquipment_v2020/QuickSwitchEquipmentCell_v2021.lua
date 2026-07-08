--[[
    QuickSwitchEquipmentCell_v2021
    快捷切换Cell
]]

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickSwitchEquipmentCell_v2021 = class("QuickSwitchEquipmentCell_v2021", cc.Layer)

function QuickSwitchEquipmentCell_v2021:create()
	local view = QuickSwitchEquipmentCell_v2021.new()
	Drequire("game.QuickEquipment_v2020.QuickSwitchEquipmentCell_v2021_ui"):create(view)
	if view:initView() then
		return view
	end
end

function QuickSwitchEquipmentCell_v2021:initView()
    self.v_controller = require("game.QuickEquipment_v2020.QuickSwitchEquipmentController_v2020").getInstance()

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)

    return true
end

function QuickSwitchEquipmentCell_v2021:refreshCell(cellInfo , idx)
    self.m_data = cellInfo
    self.ui.m_lableGroup:setString(self.m_data.index)
    self:setSelect()
end

function QuickSwitchEquipmentCell_v2021:setSelect()
    local curIndex = self.v_controller:getCurIndex()
    self.ui.m_sprSelect:setVisible(curIndex == self.m_data.index)
end

function QuickSwitchEquipmentCell_v2021:onEnter()
    registerScriptObserver(self, self.setSelect, "QuickSwitchEquipmentLayer_v2020:setSelect")
end

function QuickSwitchEquipmentCell_v2021:onExit()
    unregisterScriptObserver(self, "QuickSwitchEquipmentLayer_v2020:setSelect")
end

function QuickSwitchEquipmentCell_v2021:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    if PopupViewController:call("getCurrViewCount") <= 0 and isTouchInsideVis(self.ui.m_sprGroup, x, y) and isTouchInsideVis(self.m_data.tableView, x, y) then
        return true
    end
end

function QuickSwitchEquipmentCell_v2021:onTouchMoved(x, y)

end

function QuickSwitchEquipmentCell_v2021:onTouchEnded(x, y)
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end

    if isTouchInsideVis(self.ui.m_sprGroup, x, y) then
        -- 点击区域
        self:onClickBtnGroup()
    end
end

function QuickSwitchEquipmentCell_v2021:onClickBtnGroup()
    local curIndex = self.v_controller:getCurIndex()
    if curIndex == self.m_data.index then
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
        self.v_controller:setIndex(self.m_data.index)
    else
        local view = Drequire("game.QuickEquipment_v2020.QuickSwitchEquipmentDialog_v2020").create(self.m_data.index)
        PopupViewController:addPopupView(view)
    end
end

return QuickSwitchEquipmentCell_v2021