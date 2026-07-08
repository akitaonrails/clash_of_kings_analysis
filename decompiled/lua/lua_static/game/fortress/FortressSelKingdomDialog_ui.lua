----------------------------
-- Author: Elex
-- Date: 2021-12-07 Tuesday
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
local FortressSelKingdomDialog_ui = class("FortressSelKingdomDialog_ui")

--#ui propertys


--#function
function FortressSelKingdomDialog_ui:create(owner, viewType, paramTable)
	local ret = FortressSelKingdomDialog_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FortressSelKingdomDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FortressSelKingdomDialog_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52246702")
	ButtonSmoker:setText(self.m_btnGo, "52246703")
end

function FortressSelKingdomDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FortressSelKingdomDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FortressSelKingdomDialog_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function FortressSelKingdomDialog_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

return FortressSelKingdomDialog_ui

