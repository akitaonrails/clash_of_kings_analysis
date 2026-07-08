----------------------------
-- Author: Elex
-- Date: 2022-07-15 Friday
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
local SeaWarKingInfoView_ui = class("SeaWarKingInfoView_ui")

--#ui propertys


--#function
function SeaWarKingInfoView_ui:create(owner, viewType, paramTable)
	local ret = SeaWarKingInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SeaWarKingInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarKingInfoView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9200813")
	LabelSmoker:setText(self.m_lblFieldTitle, "80000234")
	LabelSmoker:setText(self.m_lblShopTitle, "623701")
	LabelSmoker:setText(self.m_lblGuessTitle, "80000251")
end

function SeaWarKingInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarKingInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaWarKingInfoView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function SeaWarKingInfoView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function SeaWarKingInfoView_ui:onControlClickAward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlClickAward", pSender, event)
end

function SeaWarKingInfoView_ui:onControlClickWorship(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlClickWorship", pSender, event)
end

function SeaWarKingInfoView_ui:onControlClickKingHistory(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlClickKingHistory", pSender, event)
end

return SeaWarKingInfoView_ui

