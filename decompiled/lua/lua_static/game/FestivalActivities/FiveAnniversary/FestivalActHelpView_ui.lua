----------------------------
-- Author: Elex
-- Date: 2019-10-15 Tuesday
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
local FestivalActHelpView_ui = class("FestivalActHelpView_ui")

--#ui propertys


--#function
function FestivalActHelpView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActHelpView_ui.new()
	CustomUtility:LoadUi("FestivalActHelpView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActHelpView_ui:initLang()
	LabelSmoker:setText(self.m_lbDesc, "110226")
	ButtonSmoker:setText(self.m_btn2, "650381")
	ButtonSmoker:setText(self.m_btn1, "670472")
end

function FestivalActHelpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActHelpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActHelpView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function FestivalActHelpView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

return FestivalActHelpView_ui

