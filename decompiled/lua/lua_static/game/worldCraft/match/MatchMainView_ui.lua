----------------------------
-- Author: Elex
-- Date: 2020-06-22 Monday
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
local MatchMainView_ui = class("MatchMainView_ui")

--#ui propertys


--#function
function MatchMainView_ui:create(owner, viewType, paramTable)
	local ret = MatchMainView_ui.new()
	CustomUtility:LoadUi("WorldCraftMatchMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MatchMainView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "45000239")
	ButtonSmoker:setText(self.m_pageBtn1, "45000250")
	ButtonSmoker:setText(self.m_pageBtn2, "45000251")
	ButtonSmoker:setText(self.m_pageBtn3, "45000252")
end

function MatchMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MatchMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MatchMainView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function MatchMainView_ui:onClickPage1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage1", pSender, event)
end

function MatchMainView_ui:onClickPage2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage2", pSender, event)
end

function MatchMainView_ui:onClickPage3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage3", pSender, event)
end

return MatchMainView_ui

