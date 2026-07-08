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
local ScienceListView1_ui = class("ScienceListView1_ui")

--#ui propertys


--#function
function ScienceListView1_ui:create(owner, viewType, paramTable)
	local ret = ScienceListView1_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("ScienceListView1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ScienceListView1_ui:initLang()
end

function ScienceListView1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ScienceListView1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ScienceListView1_ui:onBtn3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn3Click", pSender, event)
end

function ScienceListView1_ui:onBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn1Click", pSender, event)
end

function ScienceListView1_ui:onBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn2Click", pSender, event)
end

function ScienceListView1_ui:onBtn4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn4Click", pSender, event)
end

function ScienceListView1_ui:onBtn6Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn6Click", pSender, event)
end

function ScienceListView1_ui:onBtn8Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn8Click", pSender, event)
end

function ScienceListView1_ui:onBtn7Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn7Click", pSender, event)
end

function ScienceListView1_ui:onBtn5Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn5Click", pSender, event)
end

function ScienceListView1_ui:onBtn9Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn9Click", pSender, event)
end

function ScienceListView1_ui:onBtn10Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn10Click", pSender, event)
end

function ScienceListView1_ui:onBtn11Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn11Click", pSender, event)
end

function ScienceListView1_ui:onBtn12Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn12Click", pSender, event)
end

function ScienceListView1_ui:onBtn13Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn13Click", pSender, event)
end

function ScienceListView1_ui:onBtn14Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn14Click", pSender, event)
end

function ScienceListView1_ui:onBtn15Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn15Click", pSender, event)
end

function ScienceListView1_ui:onBtn16Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn16Click", pSender, event)
end

function ScienceListView1_ui:onBtn13Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn13Click", pSender, event)
end

function ScienceListView1_ui:onClearCDClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClearCDClick", pSender, event)
end

function ScienceListView1_ui:onGotoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoBtnClick", pSender, event)
end

function ScienceListView1_ui:onGotoWelFareClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoWelFareClick", pSender, event)
end

function ScienceListView1_ui:onClearCD1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClearCD1Click", pSender, event)
end

function ScienceListView1_ui:onClickHero(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHero", pSender, event)
end

return ScienceListView1_ui

