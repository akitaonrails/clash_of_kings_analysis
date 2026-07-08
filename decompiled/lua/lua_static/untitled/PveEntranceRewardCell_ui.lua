----------------------------
-- Author: Elex
-- Date: 2023-08-01 Tuesday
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
local PveEntranceRewardCell_ui = class("PveEntranceRewardCell_ui")

--#ui propertys


--#function
function PveEntranceRewardCell_ui:create(owner, viewType, paramTable)
	local ret = PveEntranceRewardCell_ui.new()
	CustomUtility:LoadUi("PveEntranceRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveEntranceRewardCell_ui:initLang()
end

function PveEntranceRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveEntranceRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveEntranceRewardCell_ui:onBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGet", pSender, event)
end

return PveEntranceRewardCell_ui

