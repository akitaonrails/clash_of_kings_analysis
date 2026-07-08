----------------------------
-- Author: Elex
-- Date: 2025-10-31 Friday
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
local HeroListCell_ui = class("HeroListCell_ui")

--#ui propertys


--#function
function HeroListCell_ui:create(owner, viewType, paramTable)
	local ret = HeroListCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HeroListCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroListCell_ui:initLang()
end

function HeroListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroListCell_ui:onClickGet_1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_1", pSender, event)
end

function HeroListCell_ui:onClickGet_2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_2", pSender, event)
end

function HeroListCell_ui:onClickGet_3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_3", pSender, event)
end

function HeroListCell_ui:onClickGet_4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_4", pSender, event)
end

return HeroListCell_ui

