----------------------------
-- Author: Elex
-- Date: 2022-06-08 Wednesday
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
local DawnTavernView_ui = class("DawnTavernView_ui")

--#ui propertys


--#function
function DawnTavernView_ui:create(owner, viewType, paramTable)
	local ret = DawnTavernView_ui.new()
	CustomUtility:LoadUi("DawnTavernView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DawnTavernView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "671451")
	LabelSmoker:setText(self.m_lbName2, "671453")
	LabelSmoker:setText(self.m_lbName1, "671452")
	LabelSmoker:setText(self.m_lb1, "671454")
	LabelSmoker:setText(self.m_lb2, "671464")
	ButtonSmoker:setText(self.m_btnTalk, "671455")
end

function DawnTavernView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DawnTavernView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DawnTavernView_ui:onClickTalk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTalk", pSender, event)
end

function DawnTavernView_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function DawnTavernView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return DawnTavernView_ui

