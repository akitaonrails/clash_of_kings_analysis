----------------------------
-- Author: Elex
-- Date: 2019-03-08 Friday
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
local CivilizationUseItemStatusView_ui = class("CivilizationUseItemStatusView_ui")

--#ui propertys


--#function
function CivilizationUseItemStatusView_ui:create(owner, viewType, paramTable)
	local ret = CivilizationUseItemStatusView_ui.new()
	CustomUtility:DoRes(504, true)
	CustomUtility:LoadUi("CivilizationUseItemStatusView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationUseItemStatusView_ui:initLang()
end

function CivilizationUseItemStatusView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationUseItemStatusView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CivilizationUseItemStatusView_ui

