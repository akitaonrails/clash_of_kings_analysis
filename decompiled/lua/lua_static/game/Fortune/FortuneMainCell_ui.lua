----------------------------
-- Author: Elex
-- Date: 2020-02-25 Tuesday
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
local FortuneMainCell_ui = class("FortuneMainCell_ui")

--#ui propertys


--#function
function FortuneMainCell_ui:create(owner, viewType, paramTable)
	local ret = FortuneMainCell_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("FortuneMainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FortuneMainCell_ui:initLang()
	ButtonSmoker:setText(self.m_askHelpBtn, "5602035")
end

function FortuneMainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FortuneMainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FortuneMainCell_ui:onClickPray(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPray", pSender, event)
end

function FortuneMainCell_ui:onClickAskHep(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAskHep", pSender, event)
end

return FortuneMainCell_ui

