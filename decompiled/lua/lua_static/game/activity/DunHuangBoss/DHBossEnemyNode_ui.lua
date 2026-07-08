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
local DHBossEnemyNode_ui = class("DHBossEnemyNode_ui")

--#ui propertys


--#function
function DHBossEnemyNode_ui:create(owner, viewType, paramTable)
	local ret = DHBossEnemyNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DHBossEnemyNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DHBossEnemyNode_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52571010")
	LabelSmoker:setText(self.m_lbState, "52571017")
	LabelSmoker:setText(self.m_lb3, "52571021")
	LabelSmoker:setText(self.m_pLabelRnaKTittle, "52571012")
	LabelSmoker:setText(self.m_pLabelTTF4, "108100")
	ButtonSmoker:setText(self.m_btnRank, "52571023")
	ButtonSmoker:setText(self.m_btnCamp, "52571011")
end

function DHBossEnemyNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DHBossEnemyNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DHBossEnemyNode_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function DHBossEnemyNode_ui:onClickMarchBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarchBtn", pSender, event)
end

function DHBossEnemyNode_ui:onClickToFriendly(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickToFriendly", pSender, event)
end

function DHBossEnemyNode_ui:onClickBoxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxBtn", pSender, event)
end

function DHBossEnemyNode_ui:onControlRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlRank", pSender, event)
end

function DHBossEnemyNode_ui:onClickCamp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCamp", pSender, event)
end

function DHBossEnemyNode_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

return DHBossEnemyNode_ui

