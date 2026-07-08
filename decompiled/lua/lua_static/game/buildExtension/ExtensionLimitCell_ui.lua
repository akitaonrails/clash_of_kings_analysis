----------------------------
-- Author: Elex
-- Date: 2019-07-19 Friday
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
local ExtensionLimitCell_ui = class("ExtensionLimitCell_ui")

--#ui propertys


--#function
function ExtensionLimitCell_ui:create(owner, viewType, paramTable)
	local ret = ExtensionLimitCell_ui.new()
	CustomUtility:LoadUi("ExtensionLimitCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ExtensionLimitCell_ui:initLang()
end

function ExtensionLimitCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ExtensionLimitCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ExtensionLimitCell_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

return ExtensionLimitCell_ui

