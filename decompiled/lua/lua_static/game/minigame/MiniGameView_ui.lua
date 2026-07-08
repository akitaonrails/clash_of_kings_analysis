----------------------------
-- Author: Elex
-- Date: 2023-02-22 Wednesday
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
local MiniGameView_ui = class("MiniGameView_ui")

--#ui propertys


--#function
function MiniGameView_ui:create(owner, viewType, paramTable)
	local ret = MiniGameView_ui.new()
	CustomUtility:LoadUi("MiniGameView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MiniGameView_ui:initLang()
end

function MiniGameView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MiniGameView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MiniGameView_ui

