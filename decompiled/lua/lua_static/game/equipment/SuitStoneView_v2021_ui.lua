----------------------------
-- Author: Elex
-- Date: 2021-07-29 Thursday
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
local SuitStoneView_v2021_ui = class("SuitStoneView_v2021_ui")

--#ui propertys


--#function
function SuitStoneView_v2021_ui:create(owner, viewType, paramTable)
	local ret = SuitStoneView_v2021_ui.new()
	CustomUtility:LoadUi("SuitStoneView_v2021.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SuitStoneView_v2021_ui:initLang()
end

function SuitStoneView_v2021_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SuitStoneView_v2021_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SuitStoneView_v2021_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

return SuitStoneView_v2021_ui

