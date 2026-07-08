----------------------------
-- Author: Elex
-- Date: 2025-09-05 Friday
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
local ScienceUpdateView_ui = class("ScienceUpdateView_ui")

--#ui propertys


--#function
function ScienceUpdateView_ui:create(owner, viewType, paramTable)
	local ret = ScienceUpdateView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ScienceUpdateView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ScienceUpdateView_ui:initLang()
end

function ScienceUpdateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ScienceUpdateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ScienceUpdateView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function ScienceUpdateView_ui:onUpdateClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpdateClick", pSender, event)
end

function ScienceUpdateView_ui:onClickAddBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddBtn", pSender, event)
end

function ScienceUpdateView_ui:onTishiClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTishiClick", pSender, event)
end

return ScienceUpdateView_ui

