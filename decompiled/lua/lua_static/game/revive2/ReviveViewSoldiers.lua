
--[[ 
    流亡者之塔-待召回士兵列表
 ]]
local ReviveViewSoldiers = class("ReviveViewSoldiers",
    function()
        return PopupBaseView:create()
    end
)
ReviveViewSoldiers.__index = ReviveViewSoldiers
local ReviveController = require("game.revive2.ReviveController").getInstance()

function ReviveViewSoldiers:create()
    local view = ReviveViewSoldiers.new()
    Drequire("game.revive2.ReviveViewSoldiers_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function ReviveViewSoldiers:initView()
    Dprint("ReviveViewSoldiers:initView")
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
	function onTouch(eventType, x, y)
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
    
    local _reviveNum = ReviveController:getPersonalData("deadsum", 0)
    local _reviveKingdomNum = ReviveController:getPersonalData("userPubDeadNum", 0)
    local _data = {}

    if ReviveController:isOpen() then
        for k,v in pairs(ReviveController:getPersonalData("userCemeteryRemain", {})) do
            table.insert(_data, {id=k, value=v})
        end
    else
        if ReviveController.v_data and ReviveController.v_data.beforeDead then
            _data = ReviveController.v_data.beforeDead
        end
    end
    self.ui.m_label11:setString(CC_CMDITOA(_reviveNum))
    self.ui.m_label21:setString(CC_CMDITOA(_reviveNum - _reviveKingdomNum))
    self.ui.m_label31:setString(CC_CMDITOA(_reviveKingdomNum))

    self.ui.m_labelEmpty:setVisible(#_data < 1)
	self.ui:setTableViewDataSource('m_tableView', _data)

    return true
end

function ReviveViewSoldiers:onEnter()
end

function ReviveViewSoldiers:onExit()
end

function ReviveViewSoldiers:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function ReviveViewSoldiers:onTouchMoved(x, y)

end

function ReviveViewSoldiers:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        PopupViewController:call("removePopupView", self)
    end
end

function ReviveViewSoldiers:onCloseBtnClick()
    PopupViewController:call("removePopupView", self)
end

return ReviveViewSoldiers



