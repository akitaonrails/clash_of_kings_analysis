----------------------------
-- Author: Elex
-- Date: 2019-09-02 Monday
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
local BattlePassBoxPreCell_ui = class("BattlePassBoxPreCell_ui")

--#ui propertys


--#function
function BattlePassBoxPreCell_ui:create(owner, viewType, paramTable)
	local ret = BattlePassBoxPreCell_ui.new()
	CustomUtility:LoadUi("BattlePassBoxPreCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattlePassBoxPreCell_ui:initLang()
end

function BattlePassBoxPreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlePassBoxPreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BattlePassBoxPreCell_ui

