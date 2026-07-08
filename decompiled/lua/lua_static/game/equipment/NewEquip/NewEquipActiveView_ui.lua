----------------------------
-- Author: Elex
-- Date: 2018-08-11 Saturday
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
local NewEquipActiveView_ui = class("NewEquipActiveView_ui")

--#ui propertys


--#function
function NewEquipActiveView_ui:create(owner, viewType, paramTable)
	local ret = NewEquipActiveView_ui.new()
	CustomUtility:LoadUi("NewEquipActiveView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewEquipActiveView_ui:initLang()
end

function NewEquipActiveView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewEquipActiveView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewEquipActiveView_ui:onGetBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetBtnClick", pSender, event)
end

function NewEquipActiveView_ui:onActiveBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onActiveBtn1Click", pSender, event)
end

function NewEquipActiveView_ui:onActiveBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onActiveBtn2Click", pSender, event)
end

function NewEquipActiveView_ui:onActiveBtn3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onActiveBtn3Click", pSender, event)
end

function NewEquipActiveView_ui:onActiveBtn4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onActiveBtn4Click", pSender, event)
end

return NewEquipActiveView_ui

