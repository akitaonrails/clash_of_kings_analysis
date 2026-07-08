----------------------------
-- Author: Elex
-- Date: 2025-12-23 Tuesday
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
local SkyOptionBuildInfoView_ui = class("SkyOptionBuildInfoView_ui")

--#ui propertys


--#function
function SkyOptionBuildInfoView_ui:create(owner, viewType, paramTable)
	local ret = SkyOptionBuildInfoView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyOptionBuildInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyOptionBuildInfoView_ui:initLang()
end

function SkyOptionBuildInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyOptionBuildInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyOptionBuildInfoView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SkyOptionBuildInfoView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SkyOptionBuildInfoView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

return SkyOptionBuildInfoView_ui

