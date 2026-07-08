----------------------------
-- Author: Elex
-- Date: 2018-05-03 Thursday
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
local HeroListCellBuff_ui = class("HeroListCellBuff_ui")

--#ui propertys


--#function
function HeroListCellBuff_ui:create(owner, viewType)
	local ret = HeroListCellBuff_ui.new()
	CustomUtility:LoadUi("HeroListCellScore_v2.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroListCellBuff_ui:initLang()
end

function HeroListCellBuff_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroListCellBuff_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroListCellBuff_ui:onClickGet_1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_1", pSender, event)
end

function HeroListCellBuff_ui:onClickGet_2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_2", pSender, event)
end

function HeroListCellBuff_ui:onClickGet_3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_3", pSender, event)
end

function HeroListCellBuff_ui:onClickGet_4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_4", pSender, event)
end

return HeroListCellBuff_ui

