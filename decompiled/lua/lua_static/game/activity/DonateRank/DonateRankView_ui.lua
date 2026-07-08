----------------------------
-- Author: Elex
-- Date: 2019-07-11 Thursday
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
local DonateRankView_ui = class("DonateRankView_ui")

--#ui propertys


--#function
function DonateRankView_ui:create(owner, viewType, paramTable)
	local ret = DonateRankView_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("DonateRankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DonateRankView_ui:initLang()
	LabelSmoker:setText(self.m_descLabel, "650271")
end

function DonateRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DonateRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DonateRankView_ui:onClickSwitchSp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSwitchSp", pSender, event)
end

function DonateRankView_ui:onBtnSwitchLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSwitchLeft", pSender, event)
end

function DonateRankView_ui:onBtnSwitchRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSwitchRight", pSender, event)
end

return DonateRankView_ui

