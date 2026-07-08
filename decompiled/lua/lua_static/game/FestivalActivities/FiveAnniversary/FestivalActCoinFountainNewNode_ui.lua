----------------------------
-- Author: Elex
-- Date: 2022-06-18 Saturday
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
local FestivalActCoinFountainNewNode_ui = class("FestivalActCoinFountainNewNode_ui")

--#ui propertys


--#function
function FestivalActCoinFountainNewNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActCoinFountainNewNode_ui.new()
	CustomUtility:LoadUi("FestivalActCoinFountainNewNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActCoinFountainNewNode_ui:initLang()
	LabelSmoker:setText(self.m_tips, "650320")
	LabelSmoker:setText(self.m_tips2, "650322")
	LabelSmoker:setText(self.m_btnLabel, "102328")
end

function FestivalActCoinFountainNewNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActCoinFountainNewNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActCoinFountainNewNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActCoinFountainNewNode_ui:onBtnWishClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnWishClick", pSender, event)
end

return FestivalActCoinFountainNewNode_ui

