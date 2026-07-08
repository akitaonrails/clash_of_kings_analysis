----------------------------
-- Author: Elex
-- Date: 2018-12-07 Friday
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
local PreviewSelectCell_ui = class("PreviewSelectCell_ui")

--#ui propertys


--#function
function PreviewSelectCell_ui:create(owner, viewType, paramTable)
	local ret = PreviewSelectCell_ui.new()
	CustomUtility:LoadUi("InformationPreviewSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PreviewSelectCell_ui:initLang()
end

function PreviewSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PreviewSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PreviewSelectCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

return PreviewSelectCell_ui

