----------------------------
-- Author: Elex
-- Date: 2021-08-25 Wednesday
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
local ExtensionBuildModel_ui = class("ExtensionBuildModel_ui")

--#ui propertys


--#function
function ExtensionBuildModel_ui:create(owner, viewType, paramTable)
	local ret = ExtensionBuildModel_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("ExtensionBuildModel.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ExtensionBuildModel_ui:initLang()
end

function ExtensionBuildModel_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ExtensionBuildModel_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ExtensionBuildModel_ui

