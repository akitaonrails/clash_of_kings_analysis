----------------------------
-- Author: Elex
-- Date: 2019-07-09 Tuesday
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
local FavorabilityGiftView_ui = class("FavorabilityGiftView_ui")

--#ui propertys


--#function
function FavorabilityGiftView_ui:create(owner, viewType, paramTable)
	local ret = FavorabilityGiftView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("FavorabilityGiftView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FavorabilityGiftView_ui:initLang()
end

function FavorabilityGiftView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FavorabilityGiftView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FavorabilityGiftView_ui:onClickNode1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNode1", pSender, event)
end

function FavorabilityGiftView_ui:onClickNode2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNode2", pSender, event)
end

function FavorabilityGiftView_ui:onClickNode3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNode3", pSender, event)
end

function FavorabilityGiftView_ui:onClickSend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSend", pSender, event)
end

return FavorabilityGiftView_ui

