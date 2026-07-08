--[[ 
    QuickSwitchEquipmentLayer_v2021
    快速切换装备图层
 ]]
local QuickSwitchEquipmentLayer_v2021 = class("QuickSwitchEquipmentLayer_v2021", function() return cc.Layer:create() end)

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

function QuickSwitchEquipmentLayer_v2021.create()
	local view = QuickSwitchEquipmentLayer_v2021.new()
	Drequire("game.QuickEquipment_v2020.QuickSwitchEquipmentLayer_v2021_ui"):create(view)
	if view:initView() then
		return view
	end
end

function QuickSwitchEquipmentLayer_v2021:initView()
    QuickEquipmentController_v2020.getInstance():initSettingListData()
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
    
    self.ui.m_layerBG:setTouchEnabled(true)
    self.ui.m_layerBG:setSwallowsTouches(true)
    self.ui.m_layerBG:registerScriptTouchHandler(onTouch)

    self:updateView()
    return true
end


function QuickSwitchEquipmentLayer_v2021:onTouchBegan(x, y)
    if PopupViewController:call("getCurrViewCount") <= 0 and isTouchInsideVis(self.ui.m_layerBG, x, y) then
        return true
    end
end

function QuickSwitchEquipmentLayer_v2021:onTouchMoved(x, y)

end

function QuickSwitchEquipmentLayer_v2021:onTouchEnded(x, y)

end

function QuickSwitchEquipmentLayer_v2021:updateView()
    local settingList = QuickEquipmentController_v2020.getInstance():getSettingList()
    local data = {}
    for _, value in ipairs(settingList) do
        table.insert(data, {
            index = tonumber(value.index),
            tableView = self.ui.m_tableView,
        })
    end
    self.ui:setTableViewDataSource("m_tableView", data)
end

function QuickSwitchEquipmentLayer_v2021:onEnter()
    registerScriptObserver(self, self.updateView, "QuickSwitchEquipmentLayer_v2021:updateView")
end

function QuickSwitchEquipmentLayer_v2021:onExit()
    unregisterScriptObserver(self, "QuickSwitchEquipmentLayer_v2021:updateView")
end

function QuickSwitchEquipmentLayer_v2021:onClickLeft()
    local oldOffsetX = self.ui.m_tableView:getContentOffset().x
    local offsetX = oldOffsetX + 55
    offsetX = math.min(self.ui.m_tableView:maxContainerOffset().x, offsetX)
    offsetX = math.max(self.ui.m_tableView:minContainerOffset().x, offsetX)
    self.ui.m_tableView:setContentOffset(CCPoint(offsetX, 0))
end

function QuickSwitchEquipmentLayer_v2021:onClickRight()
    local oldOffsetX = self.ui.m_tableView:getContentOffset().x
    local offsetX = oldOffsetX - 55
    offsetX = math.min(self.ui.m_tableView:maxContainerOffset().x, offsetX)
    offsetX = math.max(self.ui.m_tableView:minContainerOffset().x, offsetX)
    self.ui.m_tableView:setContentOffset(CCPoint(offsetX, 0))
end

return QuickSwitchEquipmentLayer_v2021