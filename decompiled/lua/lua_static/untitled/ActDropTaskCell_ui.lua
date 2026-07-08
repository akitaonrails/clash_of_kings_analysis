----------------------------
-- Author: Elex
-- Date: 2025-09-30 Tuesday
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
local ActDropTaskCell_ui = class("ActDropTaskCell_ui")

--#ui propertys


--#function
function ActDropTaskCell_ui:create(owner, viewType, paramTable)
	local ret = ActDropTaskCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ActDropTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActDropTaskCell_ui:initLang()
	LabelSmoker:setText(self.m_lbDesc, "101174")
	ButtonSmoker:setText(self.m_goBtn, "106228")
end

function ActDropTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActDropTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActDropTaskCell_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

return ActDropTaskCell_ui

