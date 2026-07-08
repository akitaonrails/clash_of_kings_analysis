----------------------------
-- Author: Elex
-- Date: 2020-02-24 Monday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local DeviceAccount_v2_Cell_ui = class("DeviceAccount_v2_Cell_ui")

--#ui propertys


--#function
function DeviceAccount_v2_Cell_ui:create(owner, viewType, paramTable)
	local ret = DeviceAccount_v2_Cell_ui.new()
	CustomUtility:LoadUi("DeviceAccount_v2_Cell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DeviceAccount_v2_Cell_ui:initLang()
end

function DeviceAccount_v2_Cell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DeviceAccount_v2_Cell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DeviceAccount_v2_Cell_ui:onChangeBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChangeBtnClick", pSender, event)
end

return DeviceAccount_v2_Cell_ui

