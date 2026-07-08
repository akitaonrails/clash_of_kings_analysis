----------------------------
-- Author: Elex
-- Date: 2026-01-21 Wednesday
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
local AbyssWarPointRewardView_ui = class("AbyssWarPointRewardView_ui")

--#ui propertys


--#function
function AbyssWarPointRewardView_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarPointRewardView_ui.new()
	CustomUtility:LoadUi("AbyssWarPointRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarPointRewardView_ui:initLang()
end

function AbyssWarPointRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarPointRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AbyssWarPointRewardView_ui

