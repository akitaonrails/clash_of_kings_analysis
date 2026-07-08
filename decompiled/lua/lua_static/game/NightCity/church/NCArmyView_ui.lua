----------------------------
-- Author: Elex
-- Date: 2025-06-20 Friday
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
local NCArmyView_ui = class("NCArmyView_ui")

--#ui propertys


--#function
function NCArmyView_ui:create(owner, viewType, paramTable)
	local ret = NCArmyView_ui.new()
	CustomUtility:DoRes(200, true)
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(518, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NCArmyView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCArmyView_ui:initLang()
	LabelSmoker:setText(self.m_unlockTxt, "52227007")
end

function NCArmyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCArmyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NCArmyView_ui

