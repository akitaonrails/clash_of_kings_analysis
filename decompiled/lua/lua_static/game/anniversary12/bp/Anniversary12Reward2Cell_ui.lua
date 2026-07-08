----------------------------
-- Author: Elex
-- Date: 2026-05-29 Friday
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
local Anniversary12Reward2Cell_ui = class("Anniversary12Reward2Cell_ui")

--#ui propertys


--#function
function Anniversary12Reward2Cell_ui:create(owner, viewType, paramTable)
	local ret = Anniversary12Reward2Cell_ui.new()
	CustomUtility:LoadUi("Anniversary12Reward2Cell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Anniversary12Reward2Cell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF50, "164236")
end

function Anniversary12Reward2Cell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary12Reward2Cell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return Anniversary12Reward2Cell_ui

