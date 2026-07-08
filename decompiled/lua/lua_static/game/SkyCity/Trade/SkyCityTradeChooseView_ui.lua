----------------------------
-- Author: Elex
-- Date: 2024-06-24 Monday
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
local SkyCityTradeChooseView_ui = class("SkyCityTradeChooseView_ui")

--#ui propertys


--#function
function SkyCityTradeChooseView_ui:create(owner, viewType, paramTable)
	local ret = SkyCityTradeChooseView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityTradeChooseView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityTradeChooseView_ui:initLang()
	LabelSmoker:setText(self.m_title, "52691708")
end

function SkyCityTradeChooseView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityTradeChooseView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityTradeChooseView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function SkyCityTradeChooseView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function SkyCityTradeChooseView_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

return SkyCityTradeChooseView_ui

