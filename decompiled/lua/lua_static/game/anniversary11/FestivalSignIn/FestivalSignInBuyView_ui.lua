----------------------------
-- Author: Elex
-- Date: 2025-07-18 Friday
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
local FestivalSignInBuyView_ui = class("FestivalSignInBuyView_ui")

--#ui propertys


--#function
function FestivalSignInBuyView_ui:create(owner, viewType, paramTable)
	local ret = FestivalSignInBuyView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("FestivalSignInBuyView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalSignInBuyView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF54, "102148")
end

function FestivalSignInBuyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalSignInBuyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalSignInBuyView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function FestivalSignInBuyView_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

return FestivalSignInBuyView_ui

