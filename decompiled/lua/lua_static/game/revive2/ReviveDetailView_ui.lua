----------------------------
-- Author: Elex
-- Date: 2019-04-16 Tuesday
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
local ReviveDetailView_ui = class("ReviveDetailView_ui")

--#ui propertys


--#function
function ReviveDetailView_ui:create(owner, viewType, paramTable)
	local ret = ReviveDetailView_ui.new()
	CustomUtility:LoadUi("ReviveDetailPopupView_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ReviveDetailView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "550018")
	LabelSmoker:setText(self.m_labelEmpty, "562001")
	ButtonSmoker:setText(self.m_tabBtn1, "165833")
	ButtonSmoker:setText(self.m_tabBtn2, "165834")
end

function ReviveDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReviveDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ReviveDetailView_ui:onClickTabBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabBtn1", pSender, event)
end

function ReviveDetailView_ui:onClickTabBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabBtn2", pSender, event)
end

return ReviveDetailView_ui

