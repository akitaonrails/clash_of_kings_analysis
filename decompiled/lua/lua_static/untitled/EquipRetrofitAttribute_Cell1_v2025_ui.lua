----------------------------
-- Author: Elex
-- Date: 2025-03-26 Wednesday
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
local EquipRetrofitAttribute_Cell1_v2025_ui = class("EquipRetrofitAttribute_Cell1_v2025_ui")

--#ui propertys


--#function
function EquipRetrofitAttribute_Cell1_v2025_ui:create(owner, viewType, paramTable)
	local ret = EquipRetrofitAttribute_Cell1_v2025_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipRetrofitAttribute_Cell1_v2025.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipRetrofitAttribute_Cell1_v2025_ui:initLang()
end

function EquipRetrofitAttribute_Cell1_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipRetrofitAttribute_Cell1_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipRetrofitAttribute_Cell1_v2025_ui

