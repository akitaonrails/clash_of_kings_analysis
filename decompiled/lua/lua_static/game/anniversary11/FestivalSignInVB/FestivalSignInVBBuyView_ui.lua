----------------------------
-- Author: Elex
-- Date: 2026-01-14 Wednesday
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
local FestivalSignInVBBuyView_ui = class("FestivalSignInVBBuyView_ui")

--#ui propertys


--#function
function FestivalSignInVBBuyView_ui:create(owner, viewType, paramTable)
	local ret = FestivalSignInVBBuyView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("FestivalSignInVBBuyView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalSignInVBBuyView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF54, "102148")
end

function FestivalSignInVBBuyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalSignInVBBuyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalSignInVBBuyView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function FestivalSignInVBBuyView_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

return FestivalSignInVBBuyView_ui

