----------------------------
-- Author: Elex
-- Date: 2023-07-31 Monday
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
local PveEntranceReward_ui = class("PveEntranceReward_ui")

--#ui propertys


--#function
function PveEntranceReward_ui:create(owner, viewType, paramTable)
	local ret = PveEntranceReward_ui.new()
	CustomUtility:LoadUi("PveEntranceReward.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveEntranceReward_ui:initLang()
end

function PveEntranceReward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveEntranceReward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveEntranceReward_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return PveEntranceReward_ui

