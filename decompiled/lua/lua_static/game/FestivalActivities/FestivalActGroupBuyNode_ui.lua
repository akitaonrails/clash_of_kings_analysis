----------------------------
-- Author: Elex
-- Date: 2020-12-08 Tuesday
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
local FestivalActGroupBuyNode_ui = class("FestivalActGroupBuyNode_ui")

--#ui propertys


--#function
function FestivalActGroupBuyNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActGroupBuyNode_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("FestivalActGroupBuyNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActGroupBuyNode_ui:initLang()
	LabelSmoker:setText(self.m_lb2, "52044943")
	LabelSmoker:setText(self.m_lb3, "52044944")
	MarqueeSmoker:setText(self.m_pMarquee45, "52044942")
end

function FestivalActGroupBuyNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActGroupBuyNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActGroupBuyNode_ui:onClickPay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPay", pSender, event)
end

function FestivalActGroupBuyNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

return FestivalActGroupBuyNode_ui

