----------------------------
-- Author: Elex
-- Date: 2022-04-11 Monday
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
local SeaWarAttactTimesGetCell_ui = class("SeaWarAttactTimesGetCell_ui")

--#ui propertys


--#function
function SeaWarAttactTimesGetCell_ui:create(owner, viewType, paramTable)
	local ret = SeaWarAttactTimesGetCell_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("SeaWarAttactTimesGetCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarAttactTimesGetCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnExchange, "150332")
end

function SeaWarAttactTimesGetCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarAttactTimesGetCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaWarAttactTimesGetCell_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

function SeaWarAttactTimesGetCell_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

return SeaWarAttactTimesGetCell_ui

