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
local DHBossRankNode_ui = class("DHBossRankNode_ui")

--#ui propertys


--#function
function DHBossRankNode_ui:create(owner, viewType, paramTable)
	local ret = DHBossRankNode_ui.new()
	CustomUtility:LoadUi("DHBossRankNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DHBossRankNode_ui:initLang()
	ButtonSmoker:setText(self.m_btn2, "52571036")
	ButtonSmoker:setText(self.m_btn1, "52571035")
end

function DHBossRankNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DHBossRankNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DHBossRankNode_ui:onClickDEFBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDEFBtn", pSender, event)
end

function DHBossRankNode_ui:onClickATKBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickATKBtn", pSender, event)
end

return DHBossRankNode_ui

