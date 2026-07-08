----------------------------
-- Author: Elex
-- Date: 2019-03-02 Saturday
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
local FesActInviteNewPlayerBuyCodeCell_ui = class("FesActInviteNewPlayerBuyCodeCell_ui")

--#ui propertys


--#function
function FesActInviteNewPlayerBuyCodeCell_ui:create(owner, viewType, paramTable)
	local ret = FesActInviteNewPlayerBuyCodeCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FesActInviteNewPlayerBuyCodeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FesActInviteNewPlayerBuyCodeCell_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9700323")
	LabelSmoker:setText(self.m_leftLabel, "9700318")
	ButtonSmoker:setText(self.m_pControlButton29, "153553")
	ButtonSmoker:setText(self.m_bindBtn, "105231")
end

function FesActInviteNewPlayerBuyCodeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FesActInviteNewPlayerBuyCodeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FesActInviteNewPlayerBuyCodeCell_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

function FesActInviteNewPlayerBuyCodeCell_ui:onClickBindBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBindBtn", pSender, event)
end

return FesActInviteNewPlayerBuyCodeCell_ui

