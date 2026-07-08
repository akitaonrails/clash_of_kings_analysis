----------------------------
-- Author: Elex
-- Date: 2021-06-07 Monday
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
local BargainKingShareView_ui = class("BargainKingShareView_ui")

--#ui propertys


--#function
function BargainKingShareView_ui:create(owner, viewType, paramTable)
	local ret = BargainKingShareView_ui.new()
	CustomUtility:LoadUi("BargainKingShareView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BargainKingShareView_ui:initLang()
	LabelSmoker:setText(self.m_lbDesc, "110226")
	ButtonSmoker:setText(self.m_allianceBtn, "650381")
	ButtonSmoker:setText(self.m_countryBtn, "670472")
end

function BargainKingShareView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BargainKingShareView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BargainKingShareView_ui:onClickShareAlliance(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShareAlliance", pSender, event)
end

function BargainKingShareView_ui:onClickShareCountry(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShareCountry", pSender, event)
end

return BargainKingShareView_ui

