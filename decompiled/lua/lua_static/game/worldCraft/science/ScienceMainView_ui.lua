----------------------------
-- Author: Elex
-- Date: 2020-06-10 Wednesday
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
local ScienceMainView_ui = class("ScienceMainView_ui")

--#ui propertys


--#function
function ScienceMainView_ui:create(owner, viewType, paramTable)
	local ret = ScienceMainView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("WorldCraftScienceView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ScienceMainView_ui:initLang()
	LabelSmoker:setText(self.m_hintText, "45000227")
end

function ScienceMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ScienceMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ScienceMainView_ui:onBtn3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn3Click", pSender, event)
end

function ScienceMainView_ui:onBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn1Click", pSender, event)
end

function ScienceMainView_ui:onBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn2Click", pSender, event)
end

function ScienceMainView_ui:onBtn4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn4Click", pSender, event)
end

function ScienceMainView_ui:onBtn5Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn5Click", pSender, event)
end

return ScienceMainView_ui

