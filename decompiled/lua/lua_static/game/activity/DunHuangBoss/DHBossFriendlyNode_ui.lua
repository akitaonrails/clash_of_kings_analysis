----------------------------
-- Author: Elex
-- Date: 2022-09-13 Tuesday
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
local DHBossFriendlyNode_ui = class("DHBossFriendlyNode_ui")

--#ui propertys


--#function
function DHBossFriendlyNode_ui:create(owner, viewType, paramTable)
	local ret = DHBossFriendlyNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DHBossFriendlyNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DHBossFriendlyNode_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52571010")
	LabelSmoker:setText(self.m_lbState, "52571029")
	LabelSmoker:setText(self.m_lb1, "52527230")
	LabelSmoker:setText(self.m_lbDesc, "52571028")
	LabelSmoker:setText(self.m_pLabelTTF9, "52527230")
	LabelSmoker:setText(self.itemDes, "52527224")
	LabelSmoker:setText(self.m_pLabelTTF4, "52571012")
	ButtonSmoker:setText(self.m_marchBtn, "52571025")
	ButtonSmoker:setText(self.m_btnRank, "52571027")
	ButtonSmoker:setText(self.m_btnCamp, "52571011")
end

function DHBossFriendlyNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DHBossFriendlyNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DHBossFriendlyNode_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function DHBossFriendlyNode_ui:onClickAssistance(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAssistance", pSender, event)
end

function DHBossFriendlyNode_ui:onClickToEnemy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickToEnemy", pSender, event)
end

function DHBossFriendlyNode_ui:onClickBoxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxBtn", pSender, event)
end

function DHBossFriendlyNode_ui:onClickCamp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCamp", pSender, event)
end

function DHBossFriendlyNode_ui:onControlRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlRank", pSender, event)
end

function DHBossFriendlyNode_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

return DHBossFriendlyNode_ui

