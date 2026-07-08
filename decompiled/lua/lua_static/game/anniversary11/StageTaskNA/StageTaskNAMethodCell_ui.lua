----------------------------
-- Author: Elex
-- Date: 2026-06-23 Tuesday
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
local StageTaskNAMethodCell_ui = class("StageTaskNAMethodCell_ui")

--#ui propertys


--#function
function StageTaskNAMethodCell_ui:create(owner, viewType, paramTable)
	local ret = StageTaskNAMethodCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("StageTaskNAMethodCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StageTaskNAMethodCell_ui:initLang()
	ButtonSmoker:setText(self.m_goBtn, "106228")
end

function StageTaskNAMethodCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StageTaskNAMethodCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StageTaskNAMethodCell_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

return StageTaskNAMethodCell_ui

