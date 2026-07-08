----------------------------
-- Author: Elex
-- Date: 2018-04-18 14:20:45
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
local PveStageClearView_ui = class("PveStageClearView_ui")

--#ui propertys


--#function
function PveStageClearView_ui:create(owner, viewType)
	local ret = PveStageClearView_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("PveStageClearView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveStageClearView_ui:initLang()
end

function PveStageClearView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveStageClearView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveStageClearView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

return PveStageClearView_ui

