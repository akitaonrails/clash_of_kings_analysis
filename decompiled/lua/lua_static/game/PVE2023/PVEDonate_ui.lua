----------------------------
-- Author: Elex
-- Date: 2023-06-16 Friday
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
local PVEDonate_ui = class("PVEDonate_ui")

--#ui propertys


--#function
function PVEDonate_ui:create(owner, viewType, paramTable)
	local ret = PVEDonate_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVEDonate.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEDonate_ui:initLang()
end

function PVEDonate_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEDonate_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEDonate_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function PVEDonate_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function PVEDonate_ui:onClickDonation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonation", pSender, event)
end

return PVEDonate_ui

