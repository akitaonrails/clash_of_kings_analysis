----------------------------
-- Author: Elex
-- Date: 2020-07-20 Monday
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
local AncestorsBlessingRewardPreView_ui = class("AncestorsBlessingRewardPreView_ui")

--#ui propertys


--#function
function AncestorsBlessingRewardPreView_ui:create(owner, viewType, paramTable)
	local ret = AncestorsBlessingRewardPreView_ui.new()
	CustomUtility:LoadUi("AncestorsBlessingRewardPreView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestorsBlessingRewardPreView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "138572")
end

function AncestorsBlessingRewardPreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestorsBlessingRewardPreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestorsBlessingRewardPreView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return AncestorsBlessingRewardPreView_ui

