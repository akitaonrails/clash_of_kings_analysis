----------------------------
-- Author: Elex
-- Date: 2026-05-08 Friday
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
local ScienceListView2_ui = class("ScienceListView2_ui")

--#ui propertys


--#function
function ScienceListView2_ui:create(owner, viewType, paramTable)
	local ret = ScienceListView2_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("ScienceListView2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ScienceListView2_ui:initLang()
end

function ScienceListView2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ScienceListView2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ScienceListView2_ui:onBtn3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn3Click", pSender, event)
end

function ScienceListView2_ui:onBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn1Click", pSender, event)
end

function ScienceListView2_ui:onBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn2Click", pSender, event)
end

function ScienceListView2_ui:onBtn4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn4Click", pSender, event)
end

function ScienceListView2_ui:onBtn6Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn6Click", pSender, event)
end

function ScienceListView2_ui:onBtn8Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn8Click", pSender, event)
end

function ScienceListView2_ui:onBtn7Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn7Click", pSender, event)
end

function ScienceListView2_ui:onBtn5Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn5Click", pSender, event)
end

function ScienceListView2_ui:onBtn9Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn9Click", pSender, event)
end

function ScienceListView2_ui:onBtn10Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn10Click", pSender, event)
end

function ScienceListView2_ui:onBtn16Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn16Click", pSender, event)
end

function ScienceListView2_ui:onClearCDClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClearCDClick", pSender, event)
end

function ScienceListView2_ui:onGotoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoBtnClick", pSender, event)
end

function ScienceListView2_ui:onGotoWelFareClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoWelFareClick", pSender, event)
end

function ScienceListView2_ui:onClearCD1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClearCD1Click", pSender, event)
end

function ScienceListView2_ui:onClickHero(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHero", pSender, event)
end

return ScienceListView2_ui

