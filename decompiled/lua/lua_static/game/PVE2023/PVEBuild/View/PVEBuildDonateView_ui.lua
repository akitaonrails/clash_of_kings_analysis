----------------------------
-- Author: Elex
-- Date: 2023-12-07 Thursday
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
local PVEBuildDonateView_ui = class("PVEBuildDonateView_ui")

--#ui propertys


--#function
function PVEBuildDonateView_ui:create(owner, viewType, paramTable)
	local ret = PVEBuildDonateView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVEBuildDonateView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEBuildDonateView_ui:initLang()
end

function PVEBuildDonateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEBuildDonateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEBuildDonateView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function PVEBuildDonateView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function PVEBuildDonateView_ui:onClickDonation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonation", pSender, event)
end

return PVEBuildDonateView_ui

