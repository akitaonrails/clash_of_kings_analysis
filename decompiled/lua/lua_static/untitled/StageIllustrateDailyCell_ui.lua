----------------------------
-- Author: Elex
-- Date: 2026-04-09 Thursday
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
local StageIllustrateDailyCell_ui = class("StageIllustrateDailyCell_ui")

--#ui propertys


--#function
function StageIllustrateDailyCell_ui:create(owner, viewType, paramTable)
	local ret = StageIllustrateDailyCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("StageIllustrateDailyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StageIllustrateDailyCell_ui:initLang()
end

function StageIllustrateDailyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StageIllustrateDailyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StageIllustrateDailyCell_ui:onBattle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBattle", pSender, event)
end

return StageIllustrateDailyCell_ui

