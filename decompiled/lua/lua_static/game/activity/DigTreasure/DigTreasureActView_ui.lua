----------------------------
-- Author: Elex
-- Date: 2025-04-16 Wednesday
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
local DigTreasureActView_ui = class("DigTreasureActView_ui")

--#ui propertys


--#function
function DigTreasureActView_ui:create(owner, viewType, paramTable)
	local ret = DigTreasureActView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DigTreasureActView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DigTreasureActView_ui:initLang()
	LabelSmoker:setText(self.txt_check, "176871")
	LabelSmoker:setText(self.m_skipLale, "176871")
end

function DigTreasureActView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DigTreasureActView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DigTreasureActView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function DigTreasureActView_ui:onAddResBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddResBtnClick", pSender, event)
end

function DigTreasureActView_ui:onSwitchBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitchBtnClick", pSender, event)
end

function DigTreasureActView_ui:onRewardPreviewClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardPreviewClick", pSender, event)
end

function DigTreasureActView_ui:onSkipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkipBtnClick", pSender, event)
end

function DigTreasureActView_ui:onRecodClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRecodClick", pSender, event)
end

return DigTreasureActView_ui

