----------------------------
-- Author: Elex
-- Date: 2022-09-05 Monday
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
local DHBossCampSelectionNode_ui = class("DHBossCampSelectionNode_ui")

--#ui propertys


--#function
function DHBossCampSelectionNode_ui:create(owner, viewType, paramTable)
	local ret = DHBossCampSelectionNode_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("DHBossCampSelectionNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DHBossCampSelectionNode_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTFATKName, "52527230")
	LabelSmoker:setText(self.m_pLabelTTF9, "52527230")
	LabelSmoker:setText(self.m_pLabelTTFATKDes, "52527230")
	LabelSmoker:setText(self.m_pLabelTTFDEFName, "52527230")
	LabelSmoker:setText(self.m_pLabelTTF10, "52527230")
	LabelSmoker:setText(self.m_pLabelTTFDEFDes, "52527230")
	LabelSmoker:setText(self.m_pLabelTTF15, "52571008")
	ButtonSmoker:setText(self.m_btn1, "52571007")
	ButtonSmoker:setText(self.m_btn2, "52571007")
end

function DHBossCampSelectionNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DHBossCampSelectionNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DHBossCampSelectionNode_ui:onClickChoiceAtk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoiceAtk", pSender, event)
end

function DHBossCampSelectionNode_ui:onClickAtkRaward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAtkRaward", pSender, event)
end

function DHBossCampSelectionNode_ui:onClickChoiceDEF(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoiceDEF", pSender, event)
end

function DHBossCampSelectionNode_ui:onClickDefRaward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDefRaward", pSender, event)
end

function DHBossCampSelectionNode_ui:onClickChoiceDes(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoiceDes", pSender, event)
end

return DHBossCampSelectionNode_ui

