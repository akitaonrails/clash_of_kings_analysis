----------------------------
-- Author: Elex
-- Date: 2024-05-28 Tuesday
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
local SBFToolNumSelectView_ui = class("SBFToolNumSelectView_ui")

--#ui propertys


--#function
function SBFToolNumSelectView_ui:create(owner, viewType, paramTable)
	local ret = SBFToolNumSelectView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFToolNumSelectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFToolNumSelectView_ui:initLang()
end

function SBFToolNumSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFToolNumSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFToolNumSelectView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function SBFToolNumSelectView_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function SBFToolNumSelectView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function SBFToolNumSelectView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

return SBFToolNumSelectView_ui

