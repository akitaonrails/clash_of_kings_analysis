----------------------------
-- Author: Elex
-- Date: 2023-08-03 Thursday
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
local PveAllianceView_ui = class("PveAllianceView_ui")

--#ui propertys


--#function
function PveAllianceView_ui:create(owner, viewType, paramTable)
	local ret = PveAllianceView_ui.new()
	CustomUtility:LoadUi("PveAllianceView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveAllianceView_ui:initLang()
end

function PveAllianceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveAllianceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveAllianceView_ui:onControlButton21(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton21", pSender, event)
end

function PveAllianceView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return PveAllianceView_ui

