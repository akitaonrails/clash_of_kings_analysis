----------------------------
-- Author: Elex
-- Date: 2021-05-26 Wednesday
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
local HeroPveLevelSelectView_ui = class("HeroPveLevelSelectView_ui")

--#ui propertys


--#function
function HeroPveLevelSelectView_ui:create(owner, viewType, paramTable)
	local ret = HeroPveLevelSelectView_ui.new()
	CustomUtility:LoadUi("HeroPveLevelSelectView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroPveLevelSelectView_ui:initLang()
end

function HeroPveLevelSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroPveLevelSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroPveLevelSelectView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function HeroPveLevelSelectView_ui:onButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButton1Click", pSender, event)
end

function HeroPveLevelSelectView_ui:onButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButton2Click", pSender, event)
end

function HeroPveLevelSelectView_ui:onButton3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButton3Click", pSender, event)
end

function HeroPveLevelSelectView_ui:onButton4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButton4Click", pSender, event)
end

return HeroPveLevelSelectView_ui

