----------------------------
-- Author: Elex
-- Date: 2018-04-19 18:13:24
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
local PveBuffInfoView_ui = class("PveBuffInfoView_ui")

--#ui propertys


--#function
function PveBuffInfoView_ui:create(owner, viewType)
	local ret = PveBuffInfoView_ui.new()
	CustomUtility:LoadUi("PveBuffInfoView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveBuffInfoView_ui:initLang()
end

function PveBuffInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveBuffInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveBuffInfoView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

return PveBuffInfoView_ui

