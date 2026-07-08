----------------------------
-- Author: Elex
-- Date: 2025-08-12 Tuesday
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
local SkyOptionBuildListView_ui = class("SkyOptionBuildListView_ui")

--#ui propertys


--#function
function SkyOptionBuildListView_ui:create(owner, viewType, paramTable)
	local ret = SkyOptionBuildListView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyOptionBuildListView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyOptionBuildListView_ui:initLang()
end

function SkyOptionBuildListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyOptionBuildListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyOptionBuildListView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SkyOptionBuildListView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SkyOptionBuildListView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

return SkyOptionBuildListView_ui

