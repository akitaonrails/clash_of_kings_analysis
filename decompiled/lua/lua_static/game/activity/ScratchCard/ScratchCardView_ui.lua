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
local ScratchCardView_ui = class("ScratchCardView_ui")

--#ui propertys


--#function
function ScratchCardView_ui:create(owner, viewType, paramTable)
	local ret = ScratchCardView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ScratchCardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ScratchCardView_ui:initLang()
	LabelSmoker:setText(self.m_scratchOneLabel, "52655203")
	LabelSmoker:setText(self.m_scratchMulLabel, "52655204")
	LabelSmoker:setText(self.m_freeScratchLabel, "103672")
	LabelSmoker:setText(self.txt_check, "176871")
	LabelSmoker:setText(self.m_tRewardlb, "6000038")
	LabelSmoker:setText(self.m_labelTitle, "52655201")
end

function ScratchCardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ScratchCardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ScratchCardView_ui:onClickWallBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWallBtn", pSender, event)
end

function ScratchCardView_ui:onAddResBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddResBtnClick", pSender, event)
end

function ScratchCardView_ui:onRecordClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRecordClick", pSender, event)
end

function ScratchCardView_ui:onClickScratchOneBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickScratchOneBtn", pSender, event)
end

function ScratchCardView_ui:onClickScratchMulBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickScratchMulBtn", pSender, event)
end

function ScratchCardView_ui:onClickScratchFreeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickScratchFreeBtn", pSender, event)
end

function ScratchCardView_ui:onSwitchHasAniBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitchHasAniBtnClick", pSender, event)
end

function ScratchCardView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

return ScratchCardView_ui

