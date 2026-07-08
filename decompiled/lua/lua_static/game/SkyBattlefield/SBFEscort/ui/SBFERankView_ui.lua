----------------------------
-- Author: Elex
-- Date: 2023-12-12 Tuesday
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
local SBFERankView_ui = class("SBFERankView_ui")

--#ui propertys


--#function
function SBFERankView_ui:create(owner, viewType, paramTable)
	local ret = SBFERankView_ui.new()
	CustomUtility:LoadUi("SBFERankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFERankView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "41576275")
	ButtonSmoker:setText(self.m_pageBtn1, "41576276")
	ButtonSmoker:setText(self.m_pageBtn2, "41576277")
	ButtonSmoker:setText(self.m_pageBtn3, "41576278")
end

function SBFERankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFERankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFERankView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function SBFERankView_ui:onClickPage1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage1", pSender, event)
end

function SBFERankView_ui:onClickPage2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage2", pSender, event)
end

function SBFERankView_ui:onClickPage3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage3", pSender, event)
end

return SBFERankView_ui

