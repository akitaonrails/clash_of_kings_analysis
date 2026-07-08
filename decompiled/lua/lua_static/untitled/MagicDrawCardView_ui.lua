----------------------------
-- Author: Elex
-- Date: 2025-04-07 Monday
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
local MagicDrawCardView_ui = class("MagicDrawCardView_ui")

--#ui propertys


--#function
function MagicDrawCardView_ui:create(owner, viewType, paramTable)
	local ret = MagicDrawCardView_ui.new()
	CustomUtility:LoadUi("integrateSkinActNewView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicDrawCardView_ui:initLang()
end

function MagicDrawCardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicDrawCardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicDrawCardView_ui:onClickHall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHall", pSender, event)
end

function MagicDrawCardView_ui:(pSender, event)
	ButtonSmoker:forwardFunction(self, "", pSender, event)
end

function MagicDrawCardView_ui:onRateHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRateHelp", pSender, event)
end

return MagicDrawCardView_ui

