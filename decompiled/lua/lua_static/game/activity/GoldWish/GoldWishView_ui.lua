----------------------------
-- Author: Elex
-- Date: 2017-12-11 Monday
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
local GoldWishView_ui = class("GoldWishView_ui")

--#ui propertys


--#function
function GoldWishView_ui:create(owner, viewType)
	local ret = GoldWishView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("GoldWishView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GoldWishView_ui:initLang()
end

function GoldWishView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldWishView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GoldWishView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function GoldWishView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function GoldWishView_ui:onInvestButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInvestButtonClick", pSender, event)
end

return GoldWishView_ui

