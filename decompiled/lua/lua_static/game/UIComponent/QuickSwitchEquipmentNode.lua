--[[ 
	切换装备快捷键
	2019.8.28	Awen
 ]]
local QuickSwitchEquipmentNode = class("QuickSwitchEquipmentNode", function() return cc.Node:create() end)
local LuaAdController = require("game.controller.LuaAdController").getInstance()

function QuickSwitchEquipmentNode.create(iconSize, contentSize)
	local view = QuickSwitchEquipmentNode.new()
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function QuickSwitchEquipmentNode:initView(iconSize, contentSize)
	self:setContentSize(iconSize)
	self:setVisible(false)
	
	-- 切换装备功能是否开启
	local _isOpen = CCCommonUtilsForLua:isFunOpenByKey("user_onekey_reload_switch")
	if (not _isOpen) then
		if CCCommonUtilsForLua:isFunOpenByKey("user_onekey_reload") then
			local statusMap = GlobalData:call("shared"):getProperty("statusMap")
			_isOpen = statusMap[509061] and statusMap[509061] ~= 0
		end
	end
	-- 切换装备快捷键是否开启
	if _isOpen and CCCommonUtilsForLua:isFunOpenByKey("world_onekey_change") then
		self:setVisible(UserSettingController.getUserSettingByKey("world_onekey_change"))
        self:setPosition(cc.p(contentSize.width / 2 + 70, contentSize.height))
        if CCCommonUtilsForLua:isFunOpenByKey("one_key_load") then
            require("game.QuickEquipment_v2020.QuickSwitchEquipmentController_v2020").getInstance():addLayer(self)
        else
            require("game.QuickEquipment.QuickSwitch.QuickSwitchEquipmentController").getInstance():addLayer(self)
        end
	end
	return true
end

function QuickSwitchEquipmentNode:onCheckSwitch()
	-- Dprint('QuickSwitchEquipmentNode:onQuickSwitchEquipment', UserSettingController.getUserSettingByKey("world_onekey_change"))
    self:setVisible(UserSettingController.getUserSettingByKey("world_onekey_change"))
end

function QuickSwitchEquipmentNode:onEnter()
	registerScriptObserver(self, self.onCheckSwitch, "UserSettingController.refreshData")
end

function QuickSwitchEquipmentNode:onExit()
	unregisterScriptObserver(self, "UserSettingController.refreshData")
end

return QuickSwitchEquipmentNode