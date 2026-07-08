----------------------------
-- Author: Elex
-- Date: 2020-12-01 Tuesday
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
local FTNewView_ui = class("FTNewView_ui")

--#ui propertys


--#function
function FTNewView_ui:create(owner, viewType, paramTable)
	local ret = FTNewView_ui.new()
	CustomUtility:LoadUi("FTNewView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewView_ui:initLang()
	LabelSmoker:setText(self.m_lblLuck, "9711904")
	LabelSmoker:setText(self.m_lblMain, "9700201")
	LabelSmoker:setText(self.m_lblBag, "9711880")
	LabelSmoker:setText(self.m_titleTxt, "9700201")
end

function FTNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewView_ui:onClickLuck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLuck", pSender, event)
end

function FTNewView_ui:onClickMain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMain", pSender, event)
end

function FTNewView_ui:onClickBag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBag", pSender, event)
end

function FTNewView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return FTNewView_ui

