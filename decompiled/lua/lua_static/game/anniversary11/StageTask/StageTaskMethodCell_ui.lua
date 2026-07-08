----------------------------
-- Author: Elex
-- Date: 2026-01-14 Wednesday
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
local StageTaskMethodCell_ui = class("StageTaskMethodCell_ui")

--#ui propertys


--#function
function StageTaskMethodCell_ui:create(owner, viewType, paramTable)
	local ret = StageTaskMethodCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("StageTaskMethodCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StageTaskMethodCell_ui:initLang()
	ButtonSmoker:setText(self.m_goBtn, "106228")
end

function StageTaskMethodCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StageTaskMethodCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StageTaskMethodCell_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

return StageTaskMethodCell_ui

