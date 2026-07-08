----------------------------
-- Author: Elex
-- Date: 2022-05-25 Wednesday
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
local BossAttackMainView_ui = class("BossAttackMainView_ui")

--#ui propertys


--#function
function BossAttackMainView_ui:create(owner, viewType, paramTable)
	local ret = BossAttackMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BossAttackMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BossAttackMainView_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "52527230")
	LabelSmoker:setText(self.m_lb2, "52527238")
	LabelSmoker:setText(self.m_lb3, "4200146")
	ButtonSmoker:setText(self.m_btnRank, "52527237")
end

function BossAttackMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BossAttackMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BossAttackMainView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function BossAttackMainView_ui:onClickMarchBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarchBtn", pSender, event)
end

function BossAttackMainView_ui:onClickRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankBtn", pSender, event)
end

function BossAttackMainView_ui:onClickBoxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxBtn", pSender, event)
end

return BossAttackMainView_ui

