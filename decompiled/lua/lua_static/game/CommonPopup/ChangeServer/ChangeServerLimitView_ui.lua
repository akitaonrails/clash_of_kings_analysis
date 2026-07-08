----------------------------
-- Author: Elex
-- Date: 2025-11-10 Monday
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
local ChangeServerLimitView_ui = class("ChangeServerLimitView_ui")

--#ui propertys


--#function
function ChangeServerLimitView_ui:create(owner, viewType, paramTable)
	local ret = ChangeServerLimitView_ui.new()
	CustomUtility:LoadUi("ChangeServerLimitView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChangeServerLimitView_ui:initLang()
end

function ChangeServerLimitView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChangeServerLimitView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChangeServerLimitView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return ChangeServerLimitView_ui

