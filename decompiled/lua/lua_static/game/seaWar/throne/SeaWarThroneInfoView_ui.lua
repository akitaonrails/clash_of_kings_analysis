----------------------------
-- Author: Elex
-- Date: 2022-06-28 Tuesday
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
local SeaWarThroneInfoView_ui = class("SeaWarThroneInfoView_ui")

--#ui propertys


--#function
function SeaWarThroneInfoView_ui:create(owner, viewType, paramTable)
	local ret = SeaWarThroneInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SeaWarThroneInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarThroneInfoView_ui:initLang()
end

function SeaWarThroneInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarThroneInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaWarThroneInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return SeaWarThroneInfoView_ui

