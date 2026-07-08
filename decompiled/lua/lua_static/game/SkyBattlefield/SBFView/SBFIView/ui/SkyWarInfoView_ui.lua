----------------------------
-- Author: Elex
-- Date: 2026-01-29 Thursday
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
local SkyWarInfoView_ui = class("SkyWarInfoView_ui")

--#ui propertys


--#function
function SkyWarInfoView_ui:create(owner, viewType, paramTable)
	local ret = SkyWarInfoView_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("SkyWarInfoVIew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyWarInfoView_ui:initLang()
end

function SkyWarInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyWarInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyWarInfoView_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

return SkyWarInfoView_ui

