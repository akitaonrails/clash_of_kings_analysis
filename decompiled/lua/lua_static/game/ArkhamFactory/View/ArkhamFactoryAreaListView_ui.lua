----------------------------
-- Author: Elex
-- Date: 2024-02-01 Thursday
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
local ArkhamFactoryAreaListView_ui = class("ArkhamFactoryAreaListView_ui")

--#ui propertys


--#function
function ArkhamFactoryAreaListView_ui:create(owner, viewType, paramTable)
	local ret = ArkhamFactoryAreaListView_ui.new()
	CustomUtility:LoadUi("ArkhamFactoryAreaListView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArkhamFactoryAreaListView_ui:initLang()
end

function ArkhamFactoryAreaListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArkhamFactoryAreaListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArkhamFactoryAreaListView_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

return ArkhamFactoryAreaListView_ui

