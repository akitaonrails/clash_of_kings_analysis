----------------------------
-- Author: Elex
-- Date: 2023-12-08 Friday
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
local PVEBuildEventView_ui = class("PVEBuildEventView_ui")

--#ui propertys


--#function
function PVEBuildEventView_ui:create(owner, viewType, paramTable)
	local ret = PVEBuildEventView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PVEBuildEventView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEBuildEventView_ui:initLang()
end

function PVEBuildEventView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEBuildEventView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEBuildEventView_ui:onClickBtnExplore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnExplore", pSender, event)
end

return PVEBuildEventView_ui

