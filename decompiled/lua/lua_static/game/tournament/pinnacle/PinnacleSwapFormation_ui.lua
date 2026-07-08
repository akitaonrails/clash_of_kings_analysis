----------------------------
-- Author: Elex
-- Date: 2021-03-23 Tuesday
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
local PinnacleSwapFormation_ui = class("PinnacleSwapFormation_ui")

--#ui propertys


--#function
function PinnacleSwapFormation_ui:create(owner, viewType, paramTable)
	local ret = PinnacleSwapFormation_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PinnacleSwapFormation.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PinnacleSwapFormation_ui:initLang()
end

function PinnacleSwapFormation_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PinnacleSwapFormation_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PinnacleSwapFormation_ui:onFormationChangeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormationChangeClick", pSender, event)
end

function PinnacleSwapFormation_ui:onFormationChangeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormationChangeClick", pSender, event)
end

function PinnacleSwapFormation_ui:onFormationChangeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormationChangeClick", pSender, event)
end

function PinnacleSwapFormation_ui:onFormationChangeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormationChangeClick", pSender, event)
end

function PinnacleSwapFormation_ui:onFormationChangeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormationChangeClick", pSender, event)
end

return PinnacleSwapFormation_ui

