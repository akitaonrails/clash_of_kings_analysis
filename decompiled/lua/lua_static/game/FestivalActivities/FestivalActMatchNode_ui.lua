----------------------------
-- Author: Elex
-- Date: 2020-10-13 Tuesday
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
local FestivalActMatchNode_ui = class("FestivalActMatchNode_ui")

--#ui propertys


--#function
function FestivalActMatchNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActMatchNode_ui.new()
	CustomUtility:LoadUi("FestivalActMatchNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActMatchNode_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle1, "671405")
	LabelSmoker:setText(self.m_lbTitle2, "671406")
end

function FestivalActMatchNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActMatchNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActMatchNode_ui:onClickBtnBuff(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuff", pSender, event)
end

function FestivalActMatchNode_ui:onClickBtnLibao(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLibao", pSender, event)
end

return FestivalActMatchNode_ui

