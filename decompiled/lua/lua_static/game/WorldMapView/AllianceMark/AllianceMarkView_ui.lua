----------------------------
-- Author: Elex
-- Date: 2018-12-24 Monday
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
local AllianceMarkView_ui = class("AllianceMarkView_ui")

--#ui propertys


--#function
function AllianceMarkView_ui:create(owner, viewType, paramTable)
	local ret = AllianceMarkView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AllianceMarkView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceMarkView_ui:initLang()
	LabelSmoker:setText(self.m_cellLabel1, "134104")
	LabelSmoker:setText(self.m_cellLabel2, "134105")
	LabelSmoker:setText(self.m_cellLabel3, "134106")
	LabelSmoker:setText(self.m_cellLabel4, "134107")
	LabelSmoker:setText(self.m_cellLabel5, "134108")
	ButtonSmoker:setText(self.m_btnOK, "confirm")
end

function AllianceMarkView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceMarkView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceMarkView_ui:onClickMark(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMark", pSender, event)
end

function AllianceMarkView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function AllianceMarkView_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

return AllianceMarkView_ui

