----------------------------
-- Author: Elex
-- Date: 2024-12-02 Monday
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
local RamadanLampView_ui = class("RamadanLampView_ui")

--#ui propertys


--#function
function RamadanLampView_ui:create(owner, viewType, paramTable)
	local ret = RamadanLampView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RamadanLampView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RamadanLampView_ui:initLang()
end

function RamadanLampView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanLampView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanLampView_ui:onClickSure(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSure", pSender, event)
end

function RamadanLampView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

return RamadanLampView_ui

