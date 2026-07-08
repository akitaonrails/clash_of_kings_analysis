----------------------------
-- Author: Elex
-- Date: 2020-06-12 Friday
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
local FTMainView_ui = class("FTMainView_ui")

--#ui propertys


--#function
function FTMainView_ui:create(owner, viewType, paramTable)
	local ret = FTMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTMainView_ui:initLang()
	LabelSmoker:setText(self.m_guardLabel, "9700205")
	LabelSmoker:setText(self.m_pLabelTTF29, "9711904")
	LabelSmoker:setText(self.m_titleTxt, "9700201")
end

function FTMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTMainView_ui:onClickSetGuard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetGuard", pSender, event)
end

function FTMainView_ui:onClickLuck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLuck", pSender, event)
end

function FTMainView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function FTMainView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return FTMainView_ui

