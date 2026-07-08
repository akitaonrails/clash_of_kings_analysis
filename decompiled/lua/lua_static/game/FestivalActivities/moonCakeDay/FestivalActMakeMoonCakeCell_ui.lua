----------------------------
-- Author: Elex
-- Date: 2019-10-12 Saturday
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
local FestivalActMakeMoonCakeCell_ui = class("FestivalActMakeMoonCakeCell_ui")

--#ui propertys


--#function
function FestivalActMakeMoonCakeCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActMakeMoonCakeCell_ui.new()
	CustomUtility:LoadUi("FestivalActMakeMoonCakeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActMakeMoonCakeCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnMake, "670015")
end

function FestivalActMakeMoonCakeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActMakeMoonCakeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActMakeMoonCakeCell_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

function FestivalActMakeMoonCakeCell_ui:onClickMakeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMakeBtn", pSender, event)
end

return FestivalActMakeMoonCakeCell_ui

