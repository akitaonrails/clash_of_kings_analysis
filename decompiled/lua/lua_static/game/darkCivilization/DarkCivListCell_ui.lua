----------------------------
-- Author: Elex
-- Date: 2020-01-13 Monday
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
local DarkCivListCell_ui = class("DarkCivListCell_ui")

--#ui propertys


--#function
function DarkCivListCell_ui:create(owner, viewType, paramTable)
	local ret = DarkCivListCell_ui.new()
	CustomUtility:LoadUi("DarkCivListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DarkCivListCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnDis, "176037")
end

function DarkCivListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DarkCivListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DarkCivListCell_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

return DarkCivListCell_ui

