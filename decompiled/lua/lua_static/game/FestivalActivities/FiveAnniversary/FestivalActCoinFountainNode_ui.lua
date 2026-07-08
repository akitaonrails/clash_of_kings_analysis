----------------------------
-- Author: Elex
-- Date: 2019-12-02 Monday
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
local FestivalActCoinFountainNode_ui = class("FestivalActCoinFountainNode_ui")

--#ui propertys


--#function
function FestivalActCoinFountainNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActCoinFountainNode_ui.new()
	CustomUtility:LoadUi("FestivalActCoinFountainNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActCoinFountainNode_ui:initLang()
	LabelSmoker:setText(self.m_tips, "650320")
	LabelSmoker:setText(self.m_tips2, "650322")
	LabelSmoker:setText(self.m_btnLabel, "102328")
	MarqueeSmoker:setText(self.m_TitleGold, "110218")
end

function FestivalActCoinFountainNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActCoinFountainNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActCoinFountainNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActCoinFountainNode_ui:onBtnWishClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnWishClick", pSender, event)
end

return FestivalActCoinFountainNode_ui

