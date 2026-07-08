----------------------------
-- Author: Elex
-- Date: 2025-03-31 Monday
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
local ChristmasSale2021View_ui = class("ChristmasSale2021View_ui")

--#ui propertys


--#function
function ChristmasSale2021View_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSale2021View_ui.new()
	CustomUtility:LoadUi("ChristmasSale2021View.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasSale2021View_ui:initLang()
	ButtonSmoker:setText(self.m_pageBtn1, "9461718")
	ButtonSmoker:setText(self.m_pageBtn2, "9461719")
	ButtonSmoker:setText(self.m_pageBtn3, "9461720")
	MarqueeSmoker:setText(self.m_titleTxt, "9461716")
end

function ChristmasSale2021View_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSale2021View_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasSale2021View_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function ChristmasSale2021View_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function ChristmasSale2021View_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function ChristmasSale2021View_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

return ChristmasSale2021View_ui

