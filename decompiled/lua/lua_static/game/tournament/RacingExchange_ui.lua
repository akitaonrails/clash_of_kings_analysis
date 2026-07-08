----------------------------
-- Author: Elex
-- Date: 2023-08-25 Friday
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
local RacingExchange_ui = class("RacingExchange_ui")

--#ui propertys


--#function
function RacingExchange_ui:create(owner, viewType, paramTable)
	local ret = RacingExchange_ui.new()
	CustomUtility:LoadUi("RacingExchange.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RacingExchange_ui:initLang()
end

function RacingExchange_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RacingExchange_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RacingExchange_ui:onClickStore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStore", pSender, event)
end

function RacingExchange_ui:onClickSkill(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkill", pSender, event)
end

return RacingExchange_ui

