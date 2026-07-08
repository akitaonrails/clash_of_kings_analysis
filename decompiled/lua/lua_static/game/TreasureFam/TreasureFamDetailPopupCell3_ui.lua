----------------------------
-- Author: Elex
-- Date: 2019-08-19 Monday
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
local TreasureFamDetailPopupCell3_ui = class("TreasureFamDetailPopupCell3_ui")

--#ui propertys


--#function
function TreasureFamDetailPopupCell3_ui:create(owner, viewType, paramTable)
	local ret = TreasureFamDetailPopupCell3_ui.new()
	CustomUtility:LoadUi("TreasureFamDetailPopupCell3.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamDetailPopupCell3_ui:initLang()
end

function TreasureFamDetailPopupCell3_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamDetailPopupCell3_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TreasureFamDetailPopupCell3_ui

