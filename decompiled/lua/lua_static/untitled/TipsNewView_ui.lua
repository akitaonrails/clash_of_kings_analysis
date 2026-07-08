----------------------------
-- Author: Elex
-- Date: 2025-05-15 Thursday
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
local TipsNewView_ui = class("TipsNewView_ui")

--#ui propertys


--#function
function TipsNewView_ui:create(owner, viewType, paramTable)
	local ret = TipsNewView_ui.new()
	CustomUtility:LoadUi("TipsNewView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TipsNewView_ui:initLang()
end

function TipsNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TipsNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TipsNewView_ui

