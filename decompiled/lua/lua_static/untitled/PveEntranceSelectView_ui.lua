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
local PveEntranceSelectView_ui = class("PveEntranceSelectView_ui")

--#ui propertys


--#function
function PveEntranceSelectView_ui:create(owner, viewType, paramTable)
	local ret = PveEntranceSelectView_ui.new()
	CustomUtility:LoadUi("PveEntranceSelectView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveEntranceSelectView_ui:initLang()
end

function PveEntranceSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveEntranceSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveEntranceSelectView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function PveEntranceSelectView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

return PveEntranceSelectView_ui

