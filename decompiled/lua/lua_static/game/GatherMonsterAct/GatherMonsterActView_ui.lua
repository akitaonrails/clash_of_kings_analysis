----------------------------
-- Author: Elex
-- Date: 2026-05-22 Friday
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
local GatherMonsterActView_ui = class("GatherMonsterActView_ui")

--#ui propertys


--#function
function GatherMonsterActView_ui:create(owner, viewType, paramTable)
	local ret = GatherMonsterActView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("GatherMonsterActView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GatherMonsterActView_ui:initLang()
	LabelSmoker:setText(self.m_price, "53142902")
	LabelSmoker:setText(self.m_timeDes, "53142903")
	LabelSmoker:setText(self.m_btnLabel, "53142904")
	LabelSmoker:setText(self.m_rewardDes, "53142907")
	MarqueeSmoker:setText(self.m_ruleDes, "53142922")
	MarqueeSmoker:setText(self.m_exchangeDes, "53142923")
end

function GatherMonsterActView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GatherMonsterActView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GatherMonsterActView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function GatherMonsterActView_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

function GatherMonsterActView_ui:onClickRule(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRule", pSender, event)
end

function GatherMonsterActView_ui:onClickFind(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFind", pSender, event)
end

return GatherMonsterActView_ui

