----------------------------
-- Author: Elex
-- Date: 2026-03-17 Tuesday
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
local PaoKuEditLevelView_ui = class("PaoKuEditLevelView_ui")

--#ui propertys


--#function
function PaoKuEditLevelView_ui:create(owner, viewType, paramTable)
	local ret = PaoKuEditLevelView_ui.new()
	CustomUtility:LoadUi("PaoKuEditLevelView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PaoKuEditLevelView_ui:initLang()
end

function PaoKuEditLevelView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PaoKuEditLevelView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PaoKuEditLevelView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return PaoKuEditLevelView_ui

